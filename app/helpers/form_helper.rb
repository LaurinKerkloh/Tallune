module FormHelper
  def ui_form_with(**options, &)
    form_with(**options, builder: Component::FormBuilder, class: class_names("grid grid-cols-1 gap-5", options[:class]), &)
  end
end
