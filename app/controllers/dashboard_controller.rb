class DashboardController < ApplicationController
  def index
    @quotes = BrapiService.fetch_all
    @history = BrapiService.history
  end
end
