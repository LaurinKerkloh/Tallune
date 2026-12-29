class Ui::LinkComponent < ViewComponent::Base
  # The template's final newline would show as a space after a link inside a sentence.
  strip_trailing_whitespace

  def initialize(href:, **attributes)
    @href = href
    @attributes = {**attributes, class: class_names("text-primary hover:underline", attributes[:class])}
  end
end
