class BrapiService
  include HTTParty
  base_uri "https://brapi.dev/api"

  COMPANY_NAMES = {
    "ITUB4" => "Itaú Unibanco",
    "BBAS3" => "Banco do Brasil",
    "VALE3" => "Vale"
  }.freeze

  def self.fetch_all
    StockQuote::TICKERS.map { |ticker| fetch(ticker) }.compact
  end

  def self.history
    StockQuote::TICKERS.each_with_object({}) do |ticker, hash|
      hash[ticker] = StockQuote.where(ticker: ticker)
                               .order(:fetched_at)
                               .last(20)
                               .map { |q| [q.fetched_at.strftime("%H:%M"), q.price.to_f] }
    end
  end

  def self.fetch(ticker)
    cached = StockQuote.where(ticker: ticker).fresh.recent.first
    return build_response(cached) if cached

    response = get("/quote/#{ticker}", timeout: 5)
    return nil unless response.success?

    result = response.parsed_response.dig("results", 0)
    return nil unless result

    quote = StockQuote.create!(
      ticker: ticker,
      price: result["regularMarketPrice"],
      change: result["regularMarketChange"],
      change_percent: result["regularMarketChangePercent"],
      volume: result["regularMarketVolume"],
      fetched_at: Time.current
    )
    build_response(quote)
  rescue StandardError
    cached = StockQuote.latest_for(ticker)
    cached ? build_response(cached) : nil
  end

  def self.build_response(quote)
    {
      ticker: quote.ticker,
      company: COMPANY_NAMES[quote.ticker],
      price: quote.price.to_f,
      change: quote.change.to_f,
      change_percent: quote.change_percent.to_f,
      volume: quote.volume,
      fetched_at: quote.fetched_at,
      positive: quote.positive?
    }
  end
end
