# FinTS spike

An interactive script that tries out [python-fints](https://python-fints.readthedocs.io/) against DKB. The results feed the planning of the FinTS sync issues (sidecar, dedup, sync UI), see issue #46. It is also meant as the starting point for the sidecar.

## Run

It needs a registered FinTS product ID. Run it from the repository root:

```sh
export FINTS_PRODUCT_ID=...
docker run -it --rm -e FINTS_PRODUCT_ID -v "$PWD/fints:/app" -w /app python:3.13-slim sh -c "pip install -q -r requirements.txt && python spike.py"
```

It asks for the DKB login and the PIN (hidden), then for the TAN mechanism, the account, and whether to test pausing the dialog while an app approval is pending. Keep the DKB app at hand.

## What it does

1. Lists the TAN mechanisms (decoupled ones with their polling parameters) and the TAN media, and sets the chosen ones.
2. Opens a dialog. If a TAN is needed, polls every 2 s (or the bank's wait times, if longer) and prints how long the approval took. Optionally pauses the dialog, rebuilds the client from its deconstructed data and resumes it.
3. Prints the relevant bank parameters: supported statement versions, camt formats, storage duration, which business transactions need a TAN.
4. Lists the SEPA accounts to pick one, plus the accounts the bank lists without an IBAN.
5. Fetches the balance, CAMT transactions for 90 and 365 days and MT940 transactions for 90 days, each with a "field: filled n of m" table.
6. Opens a second dialog with the same system ID and prints whether a TAN is asked again.

Every bank response code is printed as `bank: <code> <text>`. On any error the script stops and never retries the login, so wrong attempts can't lock the PIN.

## Privacy

The script writes nothing to disk and never prints amounts, names, IBANs of counterparties or reference texts. It prints field names, counts, booking dates, bank transaction codes and statuses. IBANs of your own accounts and the names of your TAN media only appear in the lists to choose from. Don't paste them into issues.
