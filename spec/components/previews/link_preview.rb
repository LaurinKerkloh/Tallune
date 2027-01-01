class LinkPreview < ViewComponent::Preview
  def default
    render(Component::Link.new(href: "#")) { "Forgot password?" }
  end

  # @param text text
  # @param href text
  def playground(text: "Link", href: "#")
    render(Component::Link.new(href:)) { text }
  end
end
