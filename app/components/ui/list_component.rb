class Ui::ListComponent < ViewComponent::Base
  def initialize(**attributes)
    @attributes = {**attributes, class: class_names("divide-y divide-border overflow-hidden rounded-lg bg-surface", attributes[:class])}
  end
end
