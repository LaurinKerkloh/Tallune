class Component::FormBuilder < ActionView::Helpers::FormBuilder
  INPUTS = %i[text_field email_field password_field number_field search_field date_field file_field].freeze
  # base-select lets the native picker be styled; browsers without it keep their own dropdown.
  # Chrome opens the picker on the side with more room; position-try-order normal opens it below unless it doesn't fit.
  SELECT = "flex items-center [appearance:base-select] [&::picker-icon]:text-muted " \
    "[&::picker(select)]:[appearance:base-select] [&::picker(select)]:mt-1 [&::picker(select)]:rounded-md " \
    "[&::picker(select)]:border [&::picker(select)]:border-border [&::picker(select)]:bg-surface " \
    "[&::picker(select)]:p-1 [&::picker(select)]:shadow-lg [&::picker(select)]:[position-try-order:normal] " \
    "[&_option]:rounded [&_option]:px-3 [&_option]:py-2 [&_option]:outline-none " \
    "[&_option]:hover:bg-border/40 [&_option]:focus-visible:bg-border/40 " \
    "[&_option]:checked:text-primary [&_option::checkmark]:text-primary"

  INPUTS.each do |input|
    define_method(input) do |name, label:, **attributes|
      # The label floats up once the blank placeholder is gone, i.e. as soon as there is a value.
      field(name, label, placeholder: " ", **attributes) { |input_attributes| super(name, input_attributes) }
    end
  end

  def select(name, choices = nil, options = {}, html_options = {}, label:, &block)
    html_options = {**html_options, class: @template.class_names(SELECT, html_options[:class])}
    field(name, label, **html_options) { |input_attributes| super(name, choices, options, input_attributes, &block) }
  end

  def radio_group(name, choices, label:, **attributes)
    @template.render(Component::RadioGroup.new(form: self, name:, choices:, label:, **attributes))
  end

  def submit(text, variant: :primary, **attributes)
    classes = @template.class_names("justify-self-start", attributes[:class])
    @template.render(Component::Button.new(variant:, type: :submit, **attributes, class: classes)) { text }
  end

  private

  def field(name, label, **attributes)
    @template.render(Component::Field.new(form: self, name:, label:, **attributes)) { |field| yield field.input_attributes }
  end
end
