

DROP TABLE [23469_brz].Labour_Position;
DROP TABLE [23469_brz].Payroll;

DROP TABLE [23469_slv].Payroll;
DROP TABLE [23469_slv].Labour_Position;

DROP TABLE [23469_gld].fact_Payroll;
DROP TABLE [23469_gld].dim_Facility;
DROP TABLE [23469_gld].dim_Labour_Position;

-----------------------------------------------------------------------------------------------------------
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

SELECT * FROM [23469_gld].Config;
