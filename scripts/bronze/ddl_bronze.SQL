/* 
========================================================
DDL Script: Create Bronze Tabels
========================================================
Script Purpose:  
  Tạo bảng và xoá các bảng đã tồn tại trước đấy
========================================================
*/

-- Create SQL DDL scripts for all CSV files in the CRM and ERP lists
-- Nhớ check xem có bảng tồn tại trước đấy không, nên tạo thêm lệnh cho chắc ăn
/* ===== Source CRM========== */

IF OBJECT_ID ('bronze.crm_prd_info', 'U') IS NOT NULL -- U là ký hiệu cho biết object là user created
DROP TABLE bronze.crm_prd_info;
CREATE TABLE bronze.crm_prd_info (
	prd_id			INT,
	prd_key			NVARCHAR(50),
	prd_nm			NVARCHAR(50),
	prd_cost		INT,
	prd_line		NVARCHAR(50),
	prd_start_dt	DATETIME,
	prd_end_dt		DATETIME
	);

IF OBJECT_ID ('bronze.crm_sales_details', 'U') IS NOT NULL -- U là ký hiệu cho biết object là user created
DROP TABLE bronze.crm_sales_details;
CREATE TABLE bronze.crm_sales_details (
	sls_ord_num		NVARCHAR(50),
	sls_prd_key		NVARCHAR(50),
	sls_cust_id		INT,
	sls_order_dt	INT,
	sls_ship_dt		INT,
	sls_due_dt		INT,
	sls_sales		INT,
	sls_quantity	INT,
	sls_price		INT
);

IF OBJECT_ID ('bronze.crm_cust_info', 'U') IS NOT NULL -- U là ký hiệu cho biết object là user created
DROP TABLE bronze.crm_cust_info;
CREATE TABLE bronze.crm_cust_info (
	cst_id				INT,
	cst_key				NVARCHAR(50),
	cst_firstname		NVARCHAR(50),
	cst_lastname		NVARCHAR(50),
	cst_marital_status	NVARCHAR(50),
	cst_gndr			NVARCHAR(50),
	cst_create_date		DATE
);

-- ============== SOURCE ERP ===============

IF OBJECT_ID ('bronze.erp_cust_az12', 'U') IS NOT NULL -- U là ký hiệu cho biết object là user created
DROP TABLE bronze.erp_cust_az12;
CREATE TABLE bronze.erp_cust_az12 (
	cid		NVARCHAR(50),
	bdate	DATE,
	gen		NVARCHAR(50)
	);

IF OBJECT_ID ('bronze.erp_loc_a101', 'U') IS NOT NULL -- U là ký hiệu cho biết object là user created
DROP TABLE bronze.erp_loc_a101;
CREATE TABLE bronze.erp_loc_a101 (
	cid		NVARCHAR(50),
	cntry	NVARCHAR(50)
	);

IF OBJECT_ID ('bronze.erp_px_cat_g1v2', 'U') IS NOT NULL -- U là ký hiệu cho biết object là user created
DROP TABLE bronze.erp_px_cat_g1v2;
CREATE TABLE bronze.erp_px_cat_g1v2 (
	id			NVARCHAR(50),
	cat			NVARCHAR(50),
	subcat		NVARCHAR(50),
	maintenance NVARCHAR (50)
	);

/* Phase Load data vào bảng đã tạo
Phương pháp lựa chọn: Bulk Insert: Chèn 1 đống */

CREATE OR ALTER PROCEDURE bronze.load_bronze AS  -- Lưu lại lệnh chạy ngon này để về sau tận dụng, nếu muốn chạy lần sau thì chỉ cần EXEC bronze.load_bronze
BEGIN

	TRUNCATE TABLE bronze.crm_cust_info -- Xoá data trước khi nhập, không là nó sẽ load nhiều hơn 1 lần --> Duplicate
	SET DATEFORMAT dmy -- Cập nhật lỗi ngày
	BULK INSERT bronze.crm_cust_info
	FROM 'C:\Users\ADMIN\Downloads\Data anal\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\cust_info.csv' -- Đây là địa chỉ link chính xác và cụ thể nơi file được lưu trữ
	WITH ( -- Các điều kiện đi kèm
		FIRSTROW = 2, -- Bỏ qua dòng đầu tiên, giữ liệu sẽ được nhập từ dòng thứ 2 trở đi
		FIELDTERMINATOR = ',', -- Phần này quyết định các cột được phân theo ký tự nào, tuỳ vào từng file, nhưng trong file csv này là dữ liệu các cột được phân bởi dấu ,
		TABLOCK -- Cái này optional, dùng để khoá cố định bảng để load vào nhanh hơn
	);


	TRUNCATE TABLE bronze.crm_prd_info
	BULK INSERT bronze.crm_prd_info
	FROM 'C:\Users\ADMIN\Downloads\Data anal\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		TABLOCK
	);

	TRUNCATE TABLE bronze.crm_sales_details
	SET DATEFORMAT dmy
	BULK INSERT bronze.crm_sales_details
	FROM 'C:\Users\ADMIN\Downloads\Data anal\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		TABLOCK
	);

	TRUNCATE TABLE bronze.erp_cust_az12
	BULK INSERT bronze.erp_cust_az12
	FROM 'C:\Users\ADMIN\Downloads\Data anal\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\CUST_AZ12.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		TABLOCK
	);

	TRUNCATE TABLE bronze.erp_loc_a101
	BULK INSERT bronze.erp_loc_a101
	FROM 'C:\Users\ADMIN\Downloads\Data anal\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\LOC_A101.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		TABLOCK
	);

	TRUNCATE TABLE bronze.erp_px_cat_g1v2
	BULK INSERT bronze.erp_px_cat_g1v2
	FROM 'C:\Users\ADMIN\Downloads\Data anal\SQL\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\PX_CAT_G1V2.csv'
	WITH (
		FIRSTROW = 2,
		FIELDTERMINATOR = ',',
		TABLOCK
	);

END
