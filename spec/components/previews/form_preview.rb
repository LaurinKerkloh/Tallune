class FormPreview < ViewComponent::Preview
  def fields
    render_with_template
  end

  def with_errors
    user = User.new(email_address: "someone@example.com").tap(&:validate)
    user.errors.add(:email_address, :taken)

    render_with_template(locals: {user:})
  end

  # @param input select [text_field, email_field, password_field, number_field, search_field, date_field, file_field]
  # @param label text
  # @param error text
  # @param submit_variant select [primary, secondary, danger]
  def playground(input: :text_field, label: "Email address", error: "", submit_variant: :primary)
    input = Component::FormBuilder::INPUTS.find { it.to_s == input.to_s } || :text_field
    user = User.new
    user.errors.add(:email_address, error) if error.present?

    render_with_template(locals: {user:, input:, label_text: label, submit_variant: submit_variant.to_sym})
  end
end
