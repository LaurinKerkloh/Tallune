"""Interactive FinTS spike against DKB, see README.md.

Prints only structure (field names, counts, dates, codes), never amounts,
names or reference texts, and writes nothing to disk.
"""

import os
import sys
import time
from collections import Counter
from datetime import date, timedelta
from getpass import getpass

from fints.client import FinTS3PinTanClient, NeedTANResponse
from fints.exceptions import FinTSError
from fints.utils import minimal_interactive_cli_bootstrap
from lxml import etree

BLZ = "12030000"
URL = "https://fints.dkb.de/fints"
POLL_SECONDS = 2


class SpikeClient(FinTS3PinTanClient):
    # Overridden instead of add_response_callback, which skips the responses
    # to dialog initialisation, where the TAN and PIN codes show up.
    def _process_response(self, dialog, segment, response):
        print(f"  bank: {response.code} {response.text}")
        super()._process_response(dialog, segment, response)


def section(title):
    print(f"\n=== {title} ===")


def ask_yes(question):
    return input(f"{question} [y/N] ").strip().lower() == "y"


def build_client(login, pin, data=None):
    return SpikeClient(
        BLZ, login, pin, URL,
        product_id=os.environ["FINTS_PRODUCT_ID"],
        from_data=data,
    )


def current_mechanism(client):
    return client.get_tan_mechanisms()[client.get_current_tan_mechanism()]


def choose_tan_mechanism(client):
    section("TAN mechanisms")
    client.fetch_tan_mechanisms()
    mechanisms = list(client.get_tan_mechanisms().values())
    for i, m in enumerate(mechanisms):
        decoupled = getattr(m, "decoupled_max_poll_number", None) is not None
        print(f"{i}: {m.security_function} {m.name} (zka {m.zka_id} {m.zka_version}, HKTAN{m.VERSION}, decoupled: {decoupled})")
        if decoupled:
            print(
                f"   max polls {m.decoupled_max_poll_number}, first wait {m.wait_before_first_poll}s, "
                f"next wait {m.wait_before_next_poll}s, automated polling {m.automated_polling_allowed}, "
                f"manual confirmation {m.manual_confirmation_allowed}"
            )
    print(f"preselected by the library: {client.get_current_tan_mechanism()}")
    choice = input("Mechanism number (Enter keeps the preselection): ").strip()
    if choice:
        client.set_tan_mechanism(mechanisms[int(choice)].security_function)
    # Only asks for the TAN medium now, since a mechanism is already set.
    minimal_interactive_cli_bootstrap(client)
    print(f"using {client.get_current_tan_mechanism()}, medium set: {client.selected_tan_medium is not None}")


def wait_for_tan(client, response, label):
    """Resolves TAN challenges until the real result arrives."""
    print(f"{label}: TAN requested: {isinstance(response, NeedTANResponse)}")
    while isinstance(response, NeedTANResponse):
        print(f"  decoupled: {response.decoupled}, challenge: {response.challenge}")
        if not response.decoupled:
            response = client.send_tan(response, input("TAN: ").strip())
            continue

        mechanism = current_mechanism(client)
        interval = max(POLL_SECONDS, getattr(mechanism, "wait_before_next_poll", None) or 0)
        manual = getattr(mechanism, "automated_polling_allowed", None) is False
        started = time.monotonic()
        polls = 0
        while isinstance(response, NeedTANResponse):
            if manual:
                input("  Automated polling not allowed: approve in the app, then press Enter.")
            else:
                time.sleep(interval)
            polls += 1
            response = client.send_tan(response, "")
            print(f"  poll {polls} after {time.monotonic() - started:.0f}s: approved: {not isinstance(response, NeedTANResponse)}")
    return response


def pick_account(client):
    section("Accounts")
    accounts = wait_for_tan(client, client.get_sepa_accounts(), "get_sepa_accounts")
    details = {a.get("iban"): a for a in client.get_information()["accounts"]}
    for i, a in enumerate(accounts):
        d = details.get(a.iban, {})
        print(
            f"{i}: {a.iban} bic: {bool(a.bic)}, account number: {bool(a.accountnumber)}, "
            f"subaccount: {bool(a.subaccount)}, type: {d.get('type')}, product: {d.get('product_name')}"
        )
    without_iban = [a for a in client.get_information()["accounts"] if not a.get("iban")]
    print(f"UPD accounts without IBAN (not in the list above): {len(without_iban)}")
    for a in without_iban:
        print(f"  type: {a.get('type')}, product: {a.get('product_name')}")
    return accounts[int(input("Account number: ").strip())]


def print_bpd(client):
    section("Bank parameters")
    for name in ("HIKAZS", "HICAZS", "HISALS", "HISPAS"):
        print(f"{name} versions: {[s.header.version for s in client.bpd.find_segments(name)]}")
    hicazs = client.bpd.find_segment_first("HICAZS")
    if hicazs:
        print(f"camt formats: {list(hicazs.parameter.supported_camt_formats)}")
        print(f"camt storage duration (days): {hicazs.parameter.storage_duration}")
    hipins = client.bpd.find_segment_first("HIPINS")
    if hipins:
        required = {r.transaction: r.tan_required for r in hipins.parameter.transaction_tans_required}
        for segment in ("HKIDN", "HKSPA", "HKSAL", "HKKAZ", "HKCAZ"):
            print(f"TAN required for {segment}: {required.get(segment)}")


def print_balance(client, account):
    section("Balance (HKSAL)")
    balance = wait_for_tan(client, client.get_balance(account), "get_balance")
    if balance is None:
        print("no balance returned")
        return
    print(f"date: {balance.date}, amount present: {balance.amount is not None}")


def print_presence(counts, total, indent="  "):
    for field, n in sorted(counts.items()):
        print(f"{indent}{field}: filled {n} of {total}")


def leaf_paths(element, prefix=""):
    for child in element:
        if not isinstance(child.tag, str):
            continue
        path = f"{prefix}/{etree.QName(child).localname}" if prefix else etree.QName(child).localname
        if len(child):
            yield from leaf_paths(child, path)
        elif (child.text or "").strip():
            yield path


def camt_entries(streams):
    versions = set()
    entries = []
    for xml in streams:
        if not xml:
            continue
        root = etree.fromstring(xml)
        versions.add(etree.QName(root).namespace)
        entries.extend(root.iter("{*}Ntry"))
    return versions, entries


def local_text(entry, path):
    found = entry.find("/".join(f"{{*}}{p}" for p in path.split("/")))
    return found.text.strip() if found is not None and found.text else None


def print_camt(client, account, days):
    section(f"CAMT (HKCAZ), last {days} days")
    start = date.today() - timedelta(days=days)
    result = wait_for_tan(client, client.get_transactions_xml(account, start, date.today()), "get_transactions_xml")
    booked_streams, pending_streams = result
    for kind, streams in (("booked", booked_streams), ("pending", pending_streams)):
        versions, entries = camt_entries(streams)
        print(f"{kind}: {len(entries)} entries in {len([s for s in streams if s])} documents, versions: {sorted(versions)}")
        if not entries:
            continue
        booking_dates = [d for e in entries if (d := local_text(e, "BookgDt/Dt") or local_text(e, "BookgDt/DtTm"))]
        if booking_dates:
            print(f"  earliest booking date: {min(booking_dates)}")
        print(f"  statuses: {dict(Counter(local_text(e, 'Sts/Cd') or local_text(e, 'Sts') for e in entries))}")
        codes = Counter(
            (
                "/".join(filter(None, (local_text(e, p) for p in ("BkTxCd/Domn/Cd", "BkTxCd/Domn/Fmly/Cd", "BkTxCd/Domn/Fmly/SubFmlyCd")))),
                local_text(e, "BkTxCd/Prtry/Cd"),
            )
            for e in entries
        )
        print("  bank transaction codes (ISO, proprietary):")
        for (iso, proprietary), n in codes.most_common():
            print(f"    {iso or '-'}, {proprietary or '-'}: {n}")
        print("  fields:")
        print_presence(Counter(p for e in entries for p in set(leaf_paths(e))), len(entries), indent="    ")


def print_mt940(client, account, days):
    section(f"MT940 (HKKAZ), last {days} days, including pending")
    start = date.today() - timedelta(days=days)
    transactions = wait_for_tan(
        client, client.get_transactions(account, start, date.today(), include_pending=True), "get_transactions"
    )
    print(f"transactions: {len(transactions)}")
    if not transactions:
        return
    dates = [t.data["date"] for t in transactions if t.data.get("date")]
    if dates:
        print(f"earliest date: {min(dates)}")
    print(f"transaction codes: {dict(Counter(t.data.get('transaction_code') for t in transactions))}")
    print("fields:")
    print_presence(
        Counter(k for t in transactions for k, v in t.data.items() if v not in (None, "")),
        len(transactions),
    )


def run_session(client, init_tan):
    section("Dialog start")
    wait_for_tan(client, init_tan, "dialog start")
    print_bpd(client)
    account = pick_account(client)
    print_balance(client, account)
    print_camt(client, account, 90)
    print_camt(client, account, 365)
    print_mt940(client, account, 90)


def second_dialog(login, pin, data):
    section("Second dialog with the same system ID")
    client = build_client(login, pin, data)
    with client:
        wait_for_tan(client, client.init_tan_response, "second dialog start")
        accounts = wait_for_tan(client, client.get_sepa_accounts(), "get_sepa_accounts")
        print(f"accounts in the second dialog: {len(accounts)}")


def main():
    if not os.environ.get("FINTS_PRODUCT_ID"):
        sys.exit("FINTS_PRODUCT_ID is not set.")
    login = input("DKB login: ").strip()
    pin = getpass("PIN: ")

    client = build_client(login, pin)
    choose_tan_mechanism(client)

    dialog_data = None
    with client:
        init_tan = client.init_tan_response
        if isinstance(init_tan, NeedTANResponse) and init_tan.decoupled and ask_yes(
            "Test pause/resume while the approval is pending?"
        ):
            dialog_data = client.pause_dialog()
        else:
            run_session(client, init_tan)

    if dialog_data:
        section("Paused")
        print("Dialog paused, client deconstructed. The approval can be given now or after resuming.")
        data = client.deconstruct(including_private=True)
        input("Press Enter to resume in a new client.")
        client = build_client(login, pin, data)
        with client.resume_dialog(dialog_data):
            run_session(client, init_tan)

    second_dialog(login, pin, client.deconstruct(including_private=True))
    section("Done")


if __name__ == "__main__":
    try:
        main()
    except Exception as error:
        # The login is never retried: repeated wrong attempts can lock the PIN.
        # Only exception types are printed, since some messages embed the raw
        # bank message, which can contain account data. Bank codes are above.
        chain = []
        while error:
            chain.append(type(error).__name__ + (f": {error}" if isinstance(error, FinTSError) else ""))
            error = error.__cause__ or error.__context__
        sys.exit("Stopped: " + " <- ".join(chain))
