class AccountsController < ApplicationController
  def index
    @accounts = Account.order(:name).load
  end

  def show
    @account = Account.find(params[:id])
    @filter = Transaction::Filter.from(params, account_ids: [@account.id])
  end
end
