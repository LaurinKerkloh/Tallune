class LinkPreview < ViewComponent::Preview
  def default
    render(Ui::LinkComponent.new(href: "#")) { "Forgot password?" }
  end

  # @param text text
  # @param href text
  def playground(text: "Link", href: "#")
    render(Ui::LinkComponent.new(href:)) { text }
  end
end
