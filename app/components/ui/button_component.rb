class Ui::ButtonComponent < ViewComponent::Base
  # The focus outline is important because Herb's dev tools set outline: none inline on elements in debug mode.
  BASE = "inline-flex cursor-pointer items-center text-sm focus-visible:outline-2! focus-visible:outline-offset-2! focus-visible:outline-primary!"
  PILL = "justify-center rounded-md px-3.5 py-2 font-medium"

  VARIANTS = {
    primary: "#{PILL} bg-primary text-background hover:bg-primary-hover",
    secondary: "#{PILL} bg-primary/15 text-primary hover:bg-primary/25",
    danger: "#{PILL} bg-danger text-background hover:bg-danger-hover",
    icon: "size-9 justify-center rounded-md text-muted hover:bg-surface hover:text-text",
    # Only a hover background; the caller gives the shape through class.
    ghost: "hover:bg-border/40"
  }.freeze

  def initialize(variant: :primary, icon: nil, href: nil, method: nil, type: "button", **attributes)
    @icon = icon
    @href = href
    @method = method
    @type = type
    @attributes = {**attributes, class: class_names(BASE, VARIANTS.fetch(variant), attributes[:class])}
  end

  private

  def get? = @method.nil? || @method.to_s.casecmp?("get")

  def icon_and_text = safe_join([(helpers.icon(@icon) if @icon), content])
end
