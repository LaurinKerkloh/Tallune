# Every component on one page, to judge the theme as a whole.
class ThemePreview < ViewComponent::Preview
  SWATCHES = {
    "background" => "bg-background", "shell" => "bg-shell", "surface" => "bg-surface", "border" => "bg-border", "text" => "bg-text",
    "muted" => "bg-muted", "primary" => "bg-primary", "primary-hover" => "bg-primary-hover", "danger" => "bg-danger",
    "danger-hover" => "bg-danger-hover", "info" => "bg-info", "success" => "bg-success", "warning" => "bg-warning"
  }.freeze

  TRANSACTIONS = [
    ["REWE", "14.10.2026 · VISA Debitkartenumsatz", BigDecimal("-42.1")],
    ["Beispiel Software GmbH", "01.10.2026 · GEHALT 9/26", BigDecimal("1932.91")],
    ["Muster Versicherung AG", "30.09.2026 · Haftpflicht 10/2026 Vertrag 1234567", BigDecimal("-6.9")]
  ].freeze

  def overview
    user = User.new(email_address: "someone@example.com")
    user.errors.add(:email_address, :taken)

    render_with_template(locals: {
      swatches: SWATCHES,
      transactions: TRANSACTIONS,
      balance: Balance.new(amount: BigDecimal("1616.35"), recorded_on: Date.new(2026, 10, 14)),
      filter: Transaction::Filter.new(direction: "spending"),
      user:
    })
  end
end
