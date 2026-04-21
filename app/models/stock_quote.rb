class StockQuote < ApplicationRecord
  TICKERS = %w[ITUB4 BBAS3 VALE3].freeze

  scope :recent, -> { order(fetched_at: :desc) }
  scope :fresh, -> { where("fetched_at > ?", 15.minutes.ago) }

  def self.latest_for(ticker)
    where(ticker: ticker).recent.first
  end

  def positive?
    change_percent&.positive?
  end
end
