# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This App Does

Stock Radar is a Rails 8 dashboard that monitors Brazilian B3 stock quotes (ITUB4, BBAS3, VALE3) in real-time. It fetches data from the [BRAPI API](https://brapi.dev), caches it for 15 minutes, persists quotes to SQLite, and renders a live-updating dashboard with price history charts.

## Commands

```bash
bin/dev                   # Start dev server (Rails + Tailwind watcher via foreman)
bin/setup                 # First-time setup: deps, DB, server
bin/ci                    # Full local CI pipeline

bin/rails test                                        # All tests
bin/rails test:system                                 # System tests (Capybara/Selenium)
bin/rails test test/models/stock_quote_test.rb        # Single test file

bin/rubocop               # Lint (Omakase Rails style)
bin/brakeman --no-pager   # Security analysis
bin/bundler-audit         # Gem vulnerability scan
```

## Architecture

**Request flow:**
1. `GET /` → `DashboardController#index` — fetches all quotes + price history, renders dashboard
2. `GET /quotes.json` → `QuotesController#index` — JSON endpoint polled by the dashboard every 5 seconds for live updates

**External data:**
- `BrapiService` (`app/services/brapi_service.rb`) handles all calls to `https://brapi.dev/api`
- Implements a 15-minute Rails cache TTL to stay within API rate limits
- Falls back to cached data on API failure

**Data model:**
- `StockQuote` stores `ticker`, `price`, `change`, `change_percent`, `volume`, `fetched_at`
- Indexed on `(ticker, fetched_at)` for performance
- Dashboard charts use the last 20 quotes per ticker

**Frontend:**
- Hotwire (Turbo + Stimulus) for interactivity — no separate JS framework
- Tailwind CSS (built via `bin/dev` Tailwind watcher)
- Chartkick renders price history line charts

## Testing

Uses Rails built-in Minitest. System tests use Capybara + Selenium and capture screenshots on failure (uploaded as CI artifacts). The test database is wiped and re-prepared before each run.

## Deployment

Deployed via **Kamal** to a Docker container. Production runs SQLite with a persistent volume. See `config/deploy.yml` for server and registry config. The `RAILS_MASTER_KEY` environment variable is required at runtime.
