class ButtonPreview < ViewComponent::Preview
  def primary
    render(Component::Button.new) { "Save" }
  end

  def secondary
    render(Component::Button.new(variant: :secondary)) { "Cancel" }
  end

  def danger
    render(Component::Button.new(variant: :danger)) { "Delete" }
  end

  def as_link
    render(Component::Button.new(variant: :secondary, href: "#")) { "New rule" }
  end

  def as_button_to
    render(Component::Button.new(variant: :secondary, href: "#", method: :delete)) { "Sign out" }
  end

  # @param variant select [primary, secondary, danger]
  # @param text text
  def playground(variant: :primary, text: "Button")
    render(Component::Button.new(variant: variant.to_sym)) { text }
  end
end
