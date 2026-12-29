class AlertPreview < ViewComponent::Preview
  def info
    render(Ui::AlertComponent.new(kind: :info)) { "Import started." }
  end

  def success
    render(Ui::AlertComponent.new(kind: :success)) { "Rule saved." }
  end

  def warning
    render(Ui::AlertComponent.new(kind: :warning)) { "12 transactions have no category." }
  end

  def error
    render(Ui::AlertComponent.new(kind: :error)) { "The file is not a DKB export." }
  end

  # @param kind select [info, success, warning, error]
  # @param message text
  def playground(kind: :info, message: "Something happened.")
    render(Ui::AlertComponent.new(kind: kind.to_sym)) { message }
  end
end
