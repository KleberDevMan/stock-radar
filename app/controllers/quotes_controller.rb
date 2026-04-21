class QuotesController < ApplicationController
  def index
    render json: BrapiService.fetch_all
  end
end
