-- Loads the raw Olist CSVs as views. {data} is replaced with the data folder.
CREATE OR REPLACE VIEW orders AS SELECT * FROM read_csv('{data}/olist_orders_dataset.csv', header = true, quote = '"', escape = '"');
CREATE OR REPLACE VIEW items AS SELECT * FROM read_csv('{data}/olist_order_items_dataset.csv', header = true);
CREATE OR REPLACE VIEW reviews AS SELECT * FROM read_csv('{data}/olist_order_reviews_dataset.csv', header = true, quote = '"', escape = '"');
CREATE OR REPLACE VIEW customers AS SELECT * FROM read_csv('{data}/olist_customers_dataset.csv', header = true);
CREATE OR REPLACE VIEW sellers AS SELECT * FROM read_csv('{data}/olist_sellers_dataset.csv', header = true);
CREATE OR REPLACE VIEW products AS SELECT * FROM read_csv('{data}/olist_products_dataset.csv', header = true);
CREATE OR REPLACE VIEW category_names AS SELECT * FROM read_csv('{data}/product_category_name_translation.csv', header = true);
