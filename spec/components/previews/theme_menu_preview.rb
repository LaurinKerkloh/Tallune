class ThemeMenuPreview < ViewComponent::Preview
  # Click the palette to open the menu.
  # @param flavour select [system, latte, frappe, macchiato, mocha]
  # @param accent select [mauve, pink, flamingo, lavender, blue, sky, teal]
  def default(flavour: "system", accent: "mauve")
    render_with_template(locals: {theme: Theme.new(flavour:, accent:)})
  end
end
