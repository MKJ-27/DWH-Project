Create view Gold.dim_Customers As

SELECT

row_number() over (order by cst_id) as Customer_Key,
 
	ci.[cst_id]             AS Customer_ID,
	ci.[cst_key]            AS Customer_Number,
	ci.[cst_firstname]      AS First_Name,
	ci.[cst_lastname]       AS Last_Name,
	ci.[cst_marital_status] AS Marital_Status,

	CASE 
		WHEN ci.cst_gndr != 'n/a' 
		THEN ci.cst_gndr			-- CRM is the master for gender info
		ELSE COALESCE(ca.Gender, 'n/a')
	END AS Gender,

	ca.[BDate]              AS Birth_Date,
	la.[Cntry]              AS Country,
	ci.[cst_create_date]    AS Created_Date

  FROM [DataWarehouse].[Silver].[crm_cust_info] ci

    left join [Silver].[erp_cust_az12] ca
	on ci.cst_key = ca.CID

	left join [Silver].[erp_loc_a101] la
	on ci.cst_key = la.CID

	go


Create view Gold.dim_Products As

SELECT 
ROW_NUMBER() over (order by pi.prd_start_dt desc, pi.prd_key) as Product_Key,
pi.cat_id          AS Category_ID,
pc.CAT             AS Category_Name,
pc.SUBCAT          AS SubCategory_Name,
pc.maintenance     AS Maintenance_required,
pi.prd_id          AS Product_ID,
pi.prd_key         AS Product_Number,
pi.prd_nm          AS Product_Name,
pi.prd_line        AS Product_Line,
pi.prd_cost        AS Product_Cost,
pi.prd_start_dt    AS Start_Date
from silver.crm_prd_info pi
left join silver.erp_px_cat_g1v2 pc on pi.cat_id = pc.ID
where pi.prd_end_dt is null


	go



Create view Gold.fact_Sales As

SELECT 
sd.sls_ord_num as Order_Number,

prd.Product_Key,
cus.Customer_Key,

sd.sls_order_dt as Order_Date,
sd.sls_ship_dt  as Shipping_Date,
sd.sls_due_dt   as Due_Date,

sd.sls_sales	as Sales_Amount,
sd.sls_quantity as Quantity,
sd.sls_price	as Price

--sd.sls_prd_key,
--sd.sls_cust_id,
    

from silver.crm_sales_details sd
left join [Gold].[dim_Products] prd on sd.sls_prd_key = prd.product_number
left join Gold.dim_Customers cus on sd.sls_cust_id = cus.Customer_ID


	go