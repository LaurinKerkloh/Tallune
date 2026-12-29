class PanelPreview < ViewComponent::Preview
  def default
    render(Component::Panel.new(title: "Sign in")) { "Content" }
  end
end
