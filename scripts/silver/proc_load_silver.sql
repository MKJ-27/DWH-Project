USE [DataWarehouse]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--EXEC Silver.load_Silver
CREATE   procedure [Silver].[load_Silver] as
Begin

	declare @start_time datetime, @end_time datetime

	print ('================================')
	print ('Loading Silver layer')
	print ('================================')
	print('')
	print('')
	print('')
	print ('````````````````````````````````')
	print ('Loading CRM tables')
	print ('````````````````````````````````')
	print('')
	print('')


	Print('Truncating Table: Silver.crm_cust_info')
	Truncate Table Silver.crm_cust_info
	Print ('Inserting Data Into: Silver.crm_cust_info')

	set @start_time = getdate()
	insert into [Silver].[crm_cust_info] (
	[cst_id],
	[cst_key],
	[cst_firstname],
	[cst_lastname],
	[cst_marital_status],
	[cst_gndr],
	[cst_create_date])

	SELECT
		cst_id,
		cst_key,
		TRIM(cst_firstname) AS cst_firstname,
		TRIM(cst_lastname) AS cst_lastname,
		CASE 
			WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
			WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
			ELSE 'n/a'
		END AS cst_marital_status,
		CASE 
			WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
			WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
			ELSE 'n/a'
		END AS cst_gndr,
		cst_create_date
	FROM (
		SELECT
			*,
			ROW_NUMBER() OVER (
				PARTITION BY cst_id 
				ORDER BY cst_create_date DESC
			) AS flag_last
		FROM bronze.crm_cust_info
		WHERE cst_id IS NOT NULL
	) t
	WHERE flag_last = 1


	print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'
	print('')
	print('')

	--------------------------

	Print('Truncating Table: Silver.crm_prd_info')
	Truncate Table Silver.crm_prd_info
	Print ('Inserting Data Into: Silver.crm_prd_info')

	/*
	IF OBJECT_ID('silver.crm_prd_info', 'U') IS NOT NULL
		DROP TABLE silver.crm_prd_info;

	CREATE TABLE silver.crm_prd_info (
		prd_id          INT,
		cat_id          NVARCHAR(50),
		prd_key         NVARCHAR(50),
		prd_nm          NVARCHAR(50),
		prd_cost        INT,
		prd_line        NVARCHAR(50),
		prd_start_dt    DATE,
		prd_end_dt      DATE,
		dwh_create_date DATETIME2 DEFAULT GETDATE()
	)
	*/
	set @start_time = getdate()

	INSERT INTO silver.crm_prd_info (
		prd_id,
		cat_id,
		prd_key,
		prd_nm,
		prd_cost,
		prd_line,
		prd_start_dt,
		prd_end_dt
	)

	SELECT
		prd_id,
		REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') AS cat_id,
		SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
		prd_nm,
		ISNULL(prd_cost, 0) AS prd_cost,
		CASE UPPER(TRIM(prd_line))
			WHEN 'M' THEN 'Mountain'
			WHEN 'R' THEN 'Road'
			WHEN 'S' THEN 'Other Sales'
			WHEN 'T' THEN 'Touring'
			ELSE 'n/a'
		END AS prd_line,
		CAST(prd_start_dt AS DATE) AS prd_start_dt,
		CAST(LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt) - 1 AS DATE) AS prd_end_dt
	FROM bronze.crm_prd_info


print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'
	print('')
	print('')
	--------------------------


	Print('Truncating Table: Silver.crm_sales_details')
	Truncate Table Silver.crm_sales_details
	Print ('Inserting Data Into: Silver.crm_sales_details')

	/*
	IF OBJECT_ID('silver.crm_sales_details', 'U') IS NOT NULL
		DROP TABLE silver.crm_sales_details;

	CREATE TABLE silver.crm_sales_details (
		sls_ord_num      NVARCHAR(50),
		sls_prd_key      NVARCHAR(50),
		sls_cust_id      INT,
		sls_order_dt     DATE,
		sls_ship_dt      DATE,
		sls_due_dt       DATE,
		sls_sales        INT,
		sls_quantity     INT,
		sls_price        INT,
		dwh_create_date  DATETIME2 DEFAULT GETDATE()
	)
	*/
	set @start_time = getdate()

	insert into silver.crm_sales_details (
	sls_ord_num
	,sls_prd_key      -- done
	,sls_cust_id      -- done
	,sls_order_dt
	,sls_ship_dt
	,sls_due_dt
	,sls_sales
	,sls_quantity
	,sls_price
	)

	SELECT [sls_ord_num]      -- done
		  ,[sls_prd_key]      -- done
		  ,[sls_cust_id]      -- done
		  ,CASE 
			   WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL
			   ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)
		   END AS sls_order_dt

		  ,CASE 
			   WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) != 8 THEN NULL
			   ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)
		   END AS sls_ship_dt

		   ,CASE 
			   WHEN sls_due_dt = 0 OR LEN(sls_due_dt) != 8 THEN NULL
			   ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)
		   END AS sls_due_dt

		   ,case
				when sls_sales <= 0 or sls_sales is null or sls_sales != sls_quantity * ABS(sls_price)
				then sls_quantity * abs(sls_price)
		   else sls_sales
		   end as sls_sales

		  ,[sls_quantity]

		   ,case
				when sls_price <= 0 or sls_price is null
				then sls_sales / nullif (sls_quantity,0)
		   else sls_price
		   end as sls_price

	FROM [DataWarehouse].[Bronze].[crm_sales_details]


print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'
	print('')
	print('')
	--------------------------

	print ('````````````````````````````````')
	print ('Loading ERP tables')
	print ('````````````````````````````````')
	print('')
	print('')


	Print('Truncating Table: Silver.erp_cust_az12')
	Truncate Table Silver.erp_cust_az12
	Print ('Inserting Data Into: Silver.erp_cust_az12')

	/*
	IF OBJECT_ID('silver.erp_cust_az12', 'U') IS NOT NULL
		DROP TABLE silver.erp_cust_az12;
	create table silver.erp_cust_az12 (
	CID varchar(50),
	BDate date,
	Gender varchar(50),
	dwh_create_date  DATETIME2 DEFAULT GETDATE()
	)
	*/
	set @start_time = getdate()

	insert into silver.erp_cust_az12 (CID, BDate, Gender)

	SELECT 
		 case 
			when cid like 'NAS%'
			then substring(cid,4, len(cid))
			else cid
		 end CID

		,case
			when bdate >= GETDATE()
			then null
			else bdate
		 end as BDate

		,case
			when upper( trim(gen) ) in ( 'F' , 'FEMALE' ) then 'Female'	
			when upper( trim(gen) ) in ( 'M' , 'MALE' ) then 'Male'
			else 'n/a'
		 end as Gender

	  FROM [DataWarehouse].[Bronze].[erp_cust_az12]

  

  print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'
	print('')
	print('')
	--------------------------


	Print('Truncating Table: Silver.erp_loc_a101')
	Truncate Table Silver.erp_loc_a101
	Print ('Inserting Data Into: Silver.erp_loc_a101')

	set @start_time = getdate()

	insert into [Silver].[erp_loc_a101] (CID, Cntry)

	SELECT
	replace (CID, '-', '') As CID
	,
	case 
		when trim(cntry) = Upper('DE')
		Then 'Germany'
		When trim(cntry) In (Upper('US'), Upper('USA'), Upper('UNITED STATES'))
		Then 'United States'
		When trim(cntry) = '' Or trim(cntry) is null
		Then 'n\a'
		Else trim(cntry)
	End as Cntry
	FROM [DataWarehouse].[Bronze].[erp_loc_a101]

	print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'
	print('')
	print('')

END
GO


