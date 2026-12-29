class PanelPreview < ViewComponent::Preview
  def default
    render(Ui::PanelComponent.new(title: "Sign in")) { "Content" }
  end
end
