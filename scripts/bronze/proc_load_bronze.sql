USE [DataWarehouse]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--EXEC Bronze.load_bronze
	CREATE   procedure [Bronze].[load_bronze] as
	begin

	declare @start_time datetime, @end_time datetime

	print ('================================')
	print ('Loading BRONZE layer')
	print ('================================')
	print('')
	print('')
	print('')
	print ('````````````````````````````````')
	print ('Loading CRM tables')
	print ('````````````````````````````````')
	print('')
	print('')

	truncate table [Bronze].[crm_cust_info]
	print ('Truncating table: crm_cust_info')

	set @start_time = getdate()
	bulk insert [Bronze].[crm_cust_info]
	from 'C:\sql-data warehouse project\sql-data-warehouse-project-main\sql-data-warehouse-project-main\datasets\source_crm\cust_info.csv'
	with (
	firstrow = 2,
	fieldterminator = ',')
	set @end_time = getdate()

	print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'
	print('')
	print('')

	------

	truncate table [Bronze].[crm_prd_info]
	print ('Truncating table: crm_prd_info')

	set @start_time = getdate()
	bulk insert [Bronze].[crm_prd_info]
	from 'C:\sql-data warehouse project\sql-data-warehouse-project-main\sql-data-warehouse-project-main\datasets\source_crm\prd_info.csv'
	with (
	firstrow = 2,
	fieldterminator = ',')
	set @end_time = getdate()
	print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'
	print('')
	print('')
	------

	truncate table [Bronze].[crm_sales_details]
	print ('Truncating table: crm_sales_details')

	set @start_time = getdate()
	bulk insert [Bronze].[crm_sales_details]
	from 'C:\sql-data warehouse project\sql-data-warehouse-project-main\sql-data-warehouse-project-main\datasets\source_crm\sales_details.csv'
	with (
	firstrow = 2,
	fieldterminator = ',')
	set @end_time = getdate()
	print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'
	print('')
	print('')
	------

	print ('````````````````````````````````')
	print ('Loading ERP tables')
	print ('````````````````````````````````')
	print('')
	print('')

	truncate table [Bronze].[erp_cust_az12]
	print ('Truncating table: erp_cust_az12')

	set @start_time = getdate()
	bulk insert [Bronze].[erp_cust_az12]
	from 'C:\sql-data warehouse project\sql-data-warehouse-project-main\sql-data-warehouse-project-main\datasets\source_erp\cust_az12.csv'
	with (
	firstrow = 2,
	fieldterminator = ',')
	set @end_time = getdate()
	print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'

	print('')
	print('')
	------
	truncate table [Bronze].[erp_loc_a101]
	print ('Truncating table: erp_loc_a101')

	set @start_time = getdate()
	bulk insert [Bronze].[erp_loc_a101]
	from 'C:\sql-data warehouse project\sql-data-warehouse-project-main\sql-data-warehouse-project-main\datasets\source_erp\loc_a101.csv'
	with (
	firstrow = 2,
	fieldterminator = ',')
	set @end_time = getdate()
	print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'

	print('')
	print('')
	------

	truncate table [Bronze].[erp_px_cat_g1v2]
	print ('Truncating table: erp_px_cat_g1v2')

	set @start_time = getdate()
	bulk insert [Bronze].[erp_px_cat_g1v2]
	from 'C:\sql-data warehouse project\sql-data-warehouse-project-main\sql-data-warehouse-project-main\datasets\source_erp\px_cat_g1v2.csv'
	with (
	firstrow = 2,
	fieldterminator = ',')
	set @end_time = getdate()
	print'time load is: ' + cast(datediff(second, @start_time, @end_time) as nvarchar) + 'seconds'

	print('')
	print('')

	end
GO


