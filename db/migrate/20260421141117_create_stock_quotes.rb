class CreateStockQuotes < ActiveRecord::Migration[8.1]
  def change
    create_table :stock_quotes do |t|
      t.string :ticker
      t.decimal :price, precision: 10, scale: 2
      t.decimal :change, precision: 10, scale: 2
      t.decimal :change_percent, precision: 10, scale: 4
      t.bigint :volume
      t.datetime :fetched_at

      t.timestamps
    end
    add_index :stock_quotes, [:ticker, :fetched_at]
  end
end
