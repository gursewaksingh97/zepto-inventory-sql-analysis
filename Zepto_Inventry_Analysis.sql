 -- PROJECT: ZEPTO INVENTORY DATA ANALYSIS

  				 -- SECTION 1 : TABLE CREATION
				   
DROP TABLE IF EXISTS INVENTORY;

CREATE TABLE INVENTORY (
	SKU_ID SERIAL PRIMARY KEY,
	CATEGORY VARCHAR(70),
	NAME VARCHAR(150) NOT NULL,
	MRP NUMERIC(8, 2),
	DISCOUNT_PERCENT NUMERIC(5, 2),
	AVAILABLE_QUANTITY INTEGER,
	DISCOUNTED_SELLING_PRICE NUMERIC(8, 2),
	WEIGHT_IN_GMS INTEGER,
	OUT_OF_STOCK BOOLEAN,
	QUANTITY INTEGER
);


   			-- SECTION 2 : DATA OVERVIEW


-- Total number of rows in the dataset
	SELECT
	COUNT(*)
	FROM
	INVENTORY;

-- View sample records
	SELECT *
	FROM INVENTORY
	LIMIT 15;

	   		-- SECTION 3 : DATA QUALITY CHECKS

-- Check rows with NULL values
	SELECT *
	FROM INVENTORY
	WHERE CATEGORY IS NULL
	OR NAME IS NULL
	OR MRP IS NULL
	OR DISCOUNT_PERCENT IS NULL
	OR AVAILABLE_QUANTITY IS NULL
	OR WEIGHT_IN_GMS IS NULL
	OR AVAILABLE_QUANTITY IS NULL
	OR OUT_OF_STOCK IS NULL
	OR QUANTITY IS NULL;

-- List all unique categories
	SELECT DISTINCT CATEGORY
	FROM INVENTORY;

-- Count of products in each category
	SELECT CATEGORY,
		COUNT(SKU_ID) AS COUNT_OF_CATEGORY
	FROM INVENTORY
	GROUP BY CATEGORY 
	ORDER BY COUNT_OF_CATEGORY DESC;

-- Stock availability analysis
-- False = In Stock | True = Out of Stock
	SELECT OUT_OF_STOCK, COUNT(SKU_ID) AS TOTAL
	FROM INVENTORY GROUP BY
	OUT_OF_STOCK
ORDER BY
	TOTAL DESC;

-- Product names appearing multiple times
	Select name,count(sku_id) as "Number Of SKUs"
	from inventory
	group by name
	having count(sku_id)>1
	Order By "Number Of SKUs" desc;


   			-- SECTION 4 : DATA VALIDATION

-- Detect suspicious pricing data
	Select *
	from inventory
	where discounted_selling_price>mrp
	or discount_percent>100
	or discount_percent<0;


   			-- SECTION 5 : DATA CLEANING

-- Rows where mrp or selling price equals 0
	SElECT *
	FROM inventory
	where mrp =0 or discounted_selling_price =0;

-- Removing rows with invalid mrp
	Delete from inventory
	where mrp=0 ;

-- Correcting price scale
	update inventory
	set mrp=mrp/100.0,
	discounted_selling_price=discounted_selling_price/100.0;


   				-- SECTION 6 : PRODUCT ANALYSIS
 
-- Top 10 products with highest discount
	Select Distinct name,mrp,discount_percent,discounted_selling_price
	from inventory
	order by discount_percent desc
	limit 10;

-- High MRP products that are out of stock
	select distinct name ,mrp,discounted_selling_price,out_of_stock
	from inventory
	where out_of_stock is True and mrp>300
	order by mrp desc;

-- Estimated revenue per category
	select category, Sum(discounted_selling_price * available_quantity) as estimated_revenue
	from inventory
	group by category
	order by estimated_revenue desc;

-- Products with high MRP but low discount
	select distinct name ,mrp ,discount_percent
	from inventory
	where mrp>500 and discount_percent<10
	order by mrp ;

-- Top 5 categories with highest average discount
	select category ,Round(avg(discount_percent),2) as Average_Discount_percenatege
	from inventory
	group by category
	order by Average_Discount_percenatege desc
	limit 5;


   				-- SECTION 7 : PRICE & VALUE ANALYSIS

-- Price per gram for products above 100 grams
	select distinct name,weight_in_gms,discounted_selling_price,
	ROUND((discounted_selling_price/weight_in_gms),2) as Price_per_gm
	from inventory
	where weight_in_gms >=100
	order by discounted_selling_price ASC;

-- Weight segmentation of products
	select distinct name,weight_in_gms,
	case
	    when weight_in_gms<1000 THEN 'LOW'
	    when weight_in_gms<5000 THEN 'MEDIUM'
	    ELSE 'BULK'
	END AS "Weight Category"
	from inventory
	order by weight_in_gms desc ;

-- Total inventory weight per category
	select category,sum(weight_in_gms*available_quantity) as total_category_weight
	from inventory
	group by category
	order by total_category_weight desc;


			   -- SECTION 8 : INVENTORY ANALYSIS

-- Category-wise out-of-stock percentage
	select category,
	count(*) as total_products,
	sum(case when out_of_stock=True then 1 else 0 end ) as out_of_stock_products,
	Round(100.0*Sum(case when out_of_stock=True then 1 else 0 end )/count(*),2) as percentage_out_of_stock
	from inventory
	group by category
	order by percentage_out_of_stock desc;

-- Category with highest revenue loss due to out of stock
	select category,
	SUM(discounted_selling_price) as "Revenue Loss"
	from inventory
	Where out_of_stock is True
	Group by category;


   			-- SECTION 9 : DISCOUNT ANALYSIS

-- Top products by discount amount
	select name,mrp,
	 discount_percent,
	 discounted_selling_price,
	 mrp-discounted_selling_price as Discount_Amount
	from inventory
	order by Discount_Amount desc
	limit 10;

-- Categories with highest average selling price
	select category,
	round(Avg(discounted_selling_price),2) as "Average selling"
	from inventory
	group by category
	order by Avg(discounted_selling_price) desc;


   			-- SECTION 10 : ADVANCED SQL (WINDOW FUNCTIONS)  

-- Rank products by price within each category
	select name , category ,mrp,
	Dense_rank() over (Partition By category order by mrp desc) as price_rank
	from inventory;


   			-- SECTION 11 : STOCK MANAGEMENT
  
-- Products with very low stock
	select name ,category , available_quantity
	from inventory
	where available_quantity between 1 and 5
	order by available_quantity desc ;


   			-- SECTION 12 : PRICE SEGMENTATION
  
-- Segment products by price range
	select name , mrp , category,discounted_selling_price,
	case
	    when discounted_selling_price <=100 then 'Affordable'
	    when discounted_selling_price between 100 and 500 then 'Mid-Range'
	    else 'Premium'
	END AS "Price Segmentation"
	from inventory;

-- Total number of products in each price segment
	select
	case
	    when discounted_selling_price <=100 then 'Affordable'
	    when discounted_selling_price between 100 and 500 then 'Mid-Range'
	    else 'Premium'
	END  AS "Price Segmentation",
	Count(*)
	From inventory
	group by "Price Segmentation"
	order by Count(*) desc;