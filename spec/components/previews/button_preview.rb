class ButtonPreview < ViewComponent::Preview
  def primary
    render(Ui::ButtonComponent.new) { "Save" }
  end

  def secondary
    render(Ui::ButtonComponent.new(variant: :secondary)) { "Cancel" }
  end

  def danger
    render(Ui::ButtonComponent.new(variant: :danger)) { "Delete" }
  end

  def as_link
    render(Ui::ButtonComponent.new(variant: :secondary, href: "#")) { "New rule" }
  end

  def as_button_to
    render(Ui::ButtonComponent.new(variant: :secondary, href: "#", method: :delete)) { "Sign out" }
  end

  # @param variant select [primary, secondary, danger]
  # @param text text
  def playground(variant: :primary, text: "Button")
    render(Ui::ButtonComponent.new(variant: variant.to_sym)) { text }
  end
end
