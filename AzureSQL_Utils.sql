SELECT * FROM [23469_gld].fact_Payroll;

---------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS [23469_gld].Config
GO
CREATE TABLE [23469_gld].Config(
	layer VARCHAR(50) NOT NULL,
	fromSchema VARCHAR(50) NOT NULL,
	fromTable VARCHAR(50) NOT NULL,
	toSchema VARCHAR(50) NOT NULL,
	toTable VARCHAR(50) NOT NULL,
	storedProcedureFull VARCHAR(100) DEFAULT NULL,
	storedProcedureIncr VARCHAR(100) DEFAULT NULL,
	loadType VARCHAR(50) NOT NULL
);

INSERT INTO [23469_gld].Config(layer,fromSchema, fromTable, toSchema, toTable,loadType)
VALUES ('Bronze','dbo','Payroll','23469_brz','Payroll','Full'),
		 ('Bronze','dbo','Labour_Position','23469_brz','Labour_Position','Full')

INSERT INTO [23469_gld].Config(layer,fromSchema, fromTable, toSchema, toTable,storedProcedureIncr,loadType)
VALUES ('Silver','23469_brz','Payroll','23469_slv','Payroll','MergePayrollSlv','Full'),
		 ('Silver','23469_brz','Labour_Position','23469_slv','Labour_Position','MergeLabourPositionSlv','Full')

INSERT INTO [23469_gld].Config(layer,fromSchema, fromTable, toSchema, toTable,storedProcedureFull,storedProcedureIncr,loadType)
VALUES ('Gold','23469_slv','Payroll','23469_gld','dim_Facility','dim_Facility_Full','dim_Facility_Incremental','Full'),
		 ('Gold','23469_slv','Labour_Position','23469_gld','dim_Labour_Position','dim_LabourPos_Full','dim_LabourPos_Incremental','Full'),
		 ('Gold','23469_slv','Payroll','23469_gld','fact_Payroll','fact_Payroll_Full','fact_Payroll_Incremental','Full')


-------------------------------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS [23469_gld].UpdateConfigToIncremental
GO
CREATE PROCEDURE [23469_gld].UpdateConfigToIncremental
@layerName VARCHAR(50)
AS
BEGIN
	BEGIN TRY
		UPDATE [23469_gld].Config
		SET loadType = 'Incremental'
		WHERE layer=@layerName
	END TRY
	BEGIN CATCH
	END CATCH
END

----------------------------------------------------------------------------------------

SELECT * FROM [23469_gld].Config;
SELECT * FROM [23469_brz].Payroll;
SELECT * FROM [23469_brz].Labour_Position;

SELECT * FROM [23469_slv].Payroll;
SELECT * FROM [23469_slv].Labour_Position;

SELECT * FROM [23469_gld].fact_Payroll;
SELECT * FROM [23469_gld].dim_Facility;
SELECT * FROM [23469_gld].dim_Labour_Position;

-----------------------------------------------------------------

--- Test for the incremental Load After a full load
-- deactivate the bronze in the pl_Orchestration 
-- insert these in bronze table 
-- run the pipeline after a full load
-- The silver tables would contain all the data because of SCD
-- the gold shoul contain only the latest data

-- Completely new Hire
INSERT INTO [23469_brz].Payroll (EmployeeCode,Badge,EmployeeStatus,FirstName,LastName,FacilityCode,FacilityName,FacilityInCharge,LabourPositionCode,DOB,EmployeeAdded,HireDate,RehireDate,TerminationDate,Skey)
VALUES ('ABCDEFGH','12345667','ACTIVE','SAYAK','CHOWDHURY','23408','BAKSARA','ABCDEFGH','10000','2026-03-26','2026-03-26','2026-03-26',NULL,NULL,'ABCDEFGHI2026-03-26')

-- Already a Hire (edit)
INSERT INTO [23469_brz].Payroll (EmployeeCode,Badge,EmployeeStatus,FirstName,LastName,FacilityCode,FacilityName,FacilityInCharge,LabourPositionCode,DOB,EmployeeAdded,HireDate,RehireDate,TerminationDate,Skey)
VALUES ('AJMM','1513722','ACTIVE','JUSTINA','LAUGHREN','23408','BAKSARA','ABCDEFGH','5020','2026-03-26','2026-03-26','2026-03-26',NULL,NULL,'AJMM2026-03-26')

--------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS [23469_gld].ETLAudit
GO
CREATE TABLE [23469_gld].ETLAudit(
	id INT IDENTITY(1,1) PRIMARY KEY,
	PipelineName VARCHAR(50),
	PipelineRunID VARCHAR(200),
	TableName VARCHAR(50),
	SourceRowCnt INT,
	BronzeRowCnt INT,
	SilverRowCnt INT,
	RunDate DATE,
	StartDateTime DATETIME,
	EndDateTime DATETIME,
	Status VARCHAR(50)
)
----------------------------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS [23469_gld].UpdateETLAudit
GO
CREATE PROCEDURE [23469_gld].UpdateETLAudit
@PipelineName VARCHAR(50),
@PipelineRunID VARCHAR(200),
@TableName VARCHAR(50),
@SourceRowCnt INT,
@BronzeRowCnt INT,
@SilverRowCnt INT,
@RunDate DATE,
@StartDateTime DATETIME,
@EndDateTime DATETIME,
@Status VARCHAR(50)
AS
BEGIN
	BEGIN TRY
		INSERT INTO [23469_gld].ETLAudit(
			PipelineName,
			PipelineRunID,
			TableName,
			SourceRowCnt,
			BronzeRowCnt,
			SilverRowCnt,
			RunDate,
			StartDateTime,
			EndDateTime,
			Status
		)
		VALUES(
			@PipelineName,
			@PipelineRunID,
			@TableName,
			@SourceRowCnt,
			@BronzeRowCnt,
			@SilverRowCnt,
			@RunDate,
			@StartDateTime,
			@EndDateTime,
			@Status
		)
	END TRY
	BEGIN CATCH
	END CATCH
END

---------------------------------------------------------------------------------------------------
SELECT * FROM [23469_gld].ETLAudit;

SELECT COUNT(1) AS RowCnt FROM [23469_slv].Payroll


------------------------------------------------------------------------------------------

SELECT * FROM [23469_gld].fact_Payroll;

