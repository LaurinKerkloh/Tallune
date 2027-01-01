# Sorts a record into the period its booking day falls into, to group a list under labels.
module Periodic
  extend ActiveSupport::Concern

  Period = Data.define(:key, :label)

  def period
    days_ago = (Date.current - booked_on).to_i

    if days_ago <= 0
      Period.new(key: "today", label: "Today")
    elsif days_ago == 1
      Period.new(key: "yesterday", label: "Yesterday")
    elsif days_ago < 7
      Period.new(key: "week", label: "Past 7 days")
    else
      Period.new(key: booked_on.strftime("%Y-%m"), label: booked_on.strftime("%B %Y"))
    end
  end
end
