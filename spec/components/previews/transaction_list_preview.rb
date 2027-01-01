class TransactionListPreview < ViewComponent::Preview
  def default
    render_with_template(locals: {
      transactions: Transaction.includes(:counterparty).order(booked_on: :desc, id: :desc).limit(30)
    })
  end
end
