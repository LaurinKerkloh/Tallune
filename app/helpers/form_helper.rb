module FormHelper
  def ui_form_with(**options, &)
    form_with(**options, builder: Ui::FormBuilder, class: class_names("grid grid-cols-1 gap-5", options[:class]), &)
  end
end
