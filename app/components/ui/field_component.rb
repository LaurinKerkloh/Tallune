# Wraps an input of Ui::FormBuilder, which gives it as the content, with a floating label and the errors.
class Ui::FieldComponent < ViewComponent::Base
  # The focus outline is important because Herb's dev tools set outline: none inline on elements in debug mode.
  INPUT = "block w-full rounded-md border bg-surface px-3 pt-6 pb-2 text-text shadow-sm focus:outline-2! focus:outline-primary!"
  # Floated by default, so inputs without a placeholder (date, file, select) never cover their value with it.
  LABEL = "pointer-events-none absolute left-3 top-2 text-xs text-muted transition-all " \
    "group-has-placeholder-shown:top-1/2 group-has-placeholder-shown:-translate-y-1/2 group-has-placeholder-shown:text-base " \
    "group-has-focus:top-2 group-has-focus:translate-y-0 group-has-focus:text-xs group-has-focus:text-primary"

  def initialize(form:, name:, label:, **attributes)
    @form = form
    @name = name
    @label = label
    @attributes = attributes
    @id = attributes.fetch(:id) { form.field_id(name) }
  end

  def input_attributes
    classes = class_names(INPUT, errors.any? ? "border-danger" : "border-border", @attributes[:class])
    {**error_attributes, **@attributes, class: classes}
  end

  private

  def error_attributes
    errors.any? ? {"aria-invalid": true, "aria-describedby": errors_id} : {}
  end

  def errors
    @errors ||= @form.object&.errors&.full_messages_for(@name) || []
  end

  def errors_id = "#{@id}_errors"
end
