class TransactionsController < ApplicationController
  PER_PAGE = 50

  def index
    @filter = Transaction::Filter.from(params)
    @transactions_page = Transaction.includes(:counterparty).filtered(@filter).paginate(params[:page], per: PER_PAGE)

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end

  def show
    @transaction = Transaction.find(params[:id])
  end
end
