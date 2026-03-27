
-- DROP TABLE [23469_slv].[Payroll_stg]

CREATE SCHEMA [23469_slv];
GO

-------------------------------------------------------------------------
DROP FUNCTION IF EXISTS [23469_slv].MaxOf3Dates
GO
CREATE FUNCTION [23469_slv].MaxOf3Dates(
	@HireDate DATE,
	@RehireDate DATE,
	@TerminationDate DATE
)
RETURNS DATE 
AS
BEGIN
	DECLARE @min DATE
	DECLARE @minDate DATE
	SELECT @minDate = CAST('0001-01-01' AS DATE)
	
	SELECT @min =
		CASE
			WHEN COALESCE(@HireDate,@minDate) >= COALESCE(@RehireDate,@minDate) THEN
				CASE
					WHEN  COALESCE(@HireDate,@minDate) >  COALESCE(@TerminationDate,@minDate) THEN  COALESCE(@HireDate,@minDate)
					ELSE  COALESCE(@TerminationDate,@minDate)
				END
			WHEN  COALESCE(@RehireDate,@minDate) >  COALESCE(@HireDate,@minDate) THEN
				CASE 
					WHEN  COALESCE(@RehireDate,@minDate) >  COALESCE(@TerminationDate,@minDate) THEN  COALESCE(@RehireDate,@minDate)
					ELSE  COALESCE(@TerminationDate,@minDate)
				END
		END
	RETURN @min
END
GO

-------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS [23569_slv].AddConstraints
GO
CREATE PROCEDURE [23469_slv].AddConstraints
AS
BEGIN
	-- Works Done
	-- 1. Add Skey AS the primary key of the table
	-- 2. Add LabourPositionCode aS the primary key of the LabourPosition Table
	BEGIN TRY
		--
		CREATE CLUSTERED INDEX CX_Payroll_Skey
		ON [23469_slv].Payroll (Skey ASC)
		--
		CREATE CLUSTERED INDEX CX_LabourPosition_Code
		ON [23469_slv].Labour_Position (LabourPositionCode)
		--
	END TRY
	BEGIN CATCH
	END CATCH
END;

-------------------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS [23469_slv].MergePayrollSlv
GO
CREATE PROCEDURE [23469_slv].MergePayrollSlv
AS
BEGIN
	-- Works Done
	--	1. Check on the surrogate key and insert records which are only new
	BEGIN TRY
		MERGE [23469_slv].Payroll AS TARGET
		USING [23469_brz].Payroll AS SOURCE
		ON TARGET.Skey = SOURCE.Skey
		WHEN MATCHED THEN
			UPDATE SET TARGET.LastName=TARGET.LastName
		WHEN NOT MATCHED BY TARGET THEN
			INSERT (EmployeeCode, Badge, EmployeeStatus, FirstName, LastName, 
					FacilityCode, FacilityName, FacilityInCharge, LabourPositionCode, 
					DOB, EmployeeAdded, HireDate, RehireDate, TerminationDate, Skey)
			VALUES (SOURCE.EmployeeCode, SOURCE.Badge, SOURCE.EmployeeStatus, SOURCE.FirstName, 
			SOURCE.LastName, SOURCE.FacilityCode, SOURCE.FacilityName, SOURCE.FacilityInCharge, 
			SOURCE.LabourPositionCode, SOURCE.DOB, SOURCE.EmployeeAdded, SOURCE.HireDate, 
			SOURCE.RehireDate, SOURCE.TerminationDate, SOURCE.Skey)
		WHEN NOT MATCHED BY SOURCE THEN
			DELETE;
	END TRY
	BEGIN CATCH
	END CATCH
END

DROP PROCEDURE IF EXISTS [23469_slv].MergeLabourPositionSlv
GO
CREATE PROCEDURE [23469_slv].MergeLabourPositionSlv
AS
BEGIN
	-- Works Done
	--	1. Check on the LoabourPositionCode and insert records which are only new
	BEGIN TRY
		MERGE [23469_slv].Labour_Position AS TARGET
		USING [23469_brz].Labour_Position AS SOURCE
		ON TARGET.LabourPositionCode = SOURCE.LabourPositionCode
		WHEN MATCHED THEN
			UPDATE SET TARGET.LabourPositionCode=TARGET.LabourPositionCode
		WHEN NOT MATCHED BY TARGET THEN
			INSERT (LabourPositionCode, LabourPositionDesc)
			VALUES (SOURCE.LabourPositionCode, SOURCE.LabourPositionDesc)
		WHEN NOT MATCHED BY SOURCE THEN
			DELETE;
	END TRY
	BEGIN CATCH
	END CATCH
END
------------------------------------------------------------------------------------------	

-- Checking the incremental Load

SELECT * FROM [23469_slv].Payroll
WHERE EmployeeCode = 'SAYAK';

SELECT COUNT(1) AS ROW_COUNT FROM [23469_slv].Payroll

INSERT INTO [23469_brz].Payroll VALUES
('SAYAK', '23469', 'sdvvdv','fvsfvsv','csdvsfv','7130','svsv','ecwec','sdcsdc','2002-01-01','2002-01-01','2002-01-01',NULL,NULL,'SAYAK')

EXEC [23469_slv].SlvIncremental

SELECT * FROM [23469_slv].Payroll
WHERE EmployeeCode = 'SAYAK';

SELECT COUNT(1) AS ROW_COUNT FROM [23469_slv].Payroll
-------------------------------------------------------------------------------------------------

	







