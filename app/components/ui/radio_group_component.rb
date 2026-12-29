# Segmented buttons: the radios stay focusable but invisible, their labels show the state.
class Ui::RadioGroupComponent < ViewComponent::Base
  def initialize(form:, name:, choices:, label:, **attributes)
    @form = form
    @name = name
    @choices = choices
    @label = label
    @attributes = {**attributes, class: class_names("sr-only", attributes[:class])}
  end
end
