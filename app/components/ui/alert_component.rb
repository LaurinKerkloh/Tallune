class Ui::AlertComponent < ViewComponent::Base
  KINDS = {
    info: {role: "status", color: "bg-info/15 text-info", timeout: 5000},
    success: {role: "status", color: "bg-success/15 text-success", timeout: 5000},
    warning: {role: "alert", color: "bg-warning/15 text-warning"},
    error: {role: "alert", color: "bg-danger/15 text-danger"}
  }.freeze

  def initialize(kind: :info)
    @kind = KINDS.fetch(kind)
  end
end
