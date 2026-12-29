module ApplicationHelper
  FLASH_KINDS = {
    "notice" => :success,
    "alert" => :error,
    "info" => :info,
    "warning" => :warning
  }.freeze

  def amount(value)
    tag.span(number_to_currency(value, unit: "€", separator: ",", delimiter: ".", format: "%n %u"), class: "whitespace-nowrap tabular-nums")
  end

  # Lucide icons, see https://lucide.dev/icons
  def icon(name, **attributes)
    lucide_icon(name, **attributes, class: class_names("size-5 shrink-0", attributes[:class]))
  end

  def current_theme = Theme.from(cookies)

  # The flash messages by the kind of alert that shows them.
  def flash_alerts
    flash.to_hash.slice(*FLASH_KINDS.keys).transform_keys(FLASH_KINDS)
  end
end
