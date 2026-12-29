class Ui::List::ItemComponent < ViewComponent::Base
  PADDING = "px-4 py-3"
  LINK = "block hover:bg-border/40 aria-[current=true]:bg-border/40"

  def initialize(href: nil, **attributes)
    @href = href
    @attributes = {**attributes, class: class_names(PADDING, {LINK => href}, attributes[:class])}
  end
end
