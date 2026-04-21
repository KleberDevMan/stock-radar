# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_21_141117) do
  create_table "stock_quotes", force: :cascade do |t|
    t.decimal "change", precision: 10, scale: 2
    t.decimal "change_percent", precision: 10, scale: 4
    t.datetime "created_at", null: false
    t.datetime "fetched_at"
    t.decimal "price", precision: 10, scale: 2
    t.string "ticker"
    t.datetime "updated_at", null: false
    t.bigint "volume"
    t.index ["ticker", "fetched_at"], name: "index_stock_quotes_on_ticker_and_fetched_at"
  end
end
