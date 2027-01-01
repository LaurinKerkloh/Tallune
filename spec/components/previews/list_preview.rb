class ListPreview < ViewComponent::Preview
  def default
    render_with_template
  end

  def linked
    render_with_template
  end

  def transactions
    render_with_template(locals: {transactions: Transaction.includes(:counterparty).order(booked_on: :desc).limit(5)})
  end
end
