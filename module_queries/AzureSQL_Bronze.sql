-- DROP TABLE [23469_brz].payroll
-- DROP TABLE [23469_brz].LabourPosition;

-----------------------------------------------------------------------------------------------------

CREATE SCHEMA [23469_brz];
GO
----------------------------------------------------------------------------------------------------
DROP PROCEDURE IF EXISTS [23469_brz].CleanBronze
GO
CREATE PROCEDURE [23469_brz].CleanBronze
AS
BEGIN
	-- Works Done
	-- 1. Erase the Bronze tables before Copying
	--		to prevent exponential increase in table size with every Load
	BEGIN TRY
		DROP TABLE IF EXISTS [23469_brz].Payroll;
		DROP TABLE IF EXISTS [23469_brz].Labour_Position;
	END TRY
	BEGIN CATCH
	END CATCH
END;

--------------------------------------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS [23469_brz].StandardiseColumns;
GO
CREATE PROCEDURE [23469_brz].StandardiseColumns 
AS
BEGIN
	-- Works done 
	--		1. Standardised column name to Pascal Case
	--		2. Changed the datatypes to appropriate ones
	BEGIN TRY
		EXEC sp_rename '[23469_brz].Payroll.Employee_Code', 'EmployeeCode'
		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN EmployeeCode VARCHAR(50) NOT NULL;

		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN Badge VARCHAR(50);

		EXEC sp_rename '[23469_brz].Payroll.Employee_Status', 'EmployeeStatus'
		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN EmployeeStatus VARCHAR(50) NOT NULL;

		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN FirstName VARCHAR(50) NOT NULL;

		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN LastName VARCHAR(50) NOT NULL;

		EXEC sp_rename '[23469_brz].Payroll.Facility_Code', 'FacilityCode'
		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN FacilityCode VARCHAR(50) NOT NULL;

		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN FacilityName VARCHAR(50) NOT NULL;

		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN FacilityInCharge VARCHAR(50) NOT NULL;

		EXEC sp_rename '[23469_brz].Payroll.Labor_Position_Code', 'LabourPositionCode'
		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN LabourPositionCode VARCHAR(50) NOT NULL;

		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN DOB DATE NOT NULL;

		EXEC sp_rename '[23469_brz].Payroll.Employee_Added', 'EmployeeAdded'
		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN EmployeeAdded DATE NOT NULL;

		EXEC sp_rename '[23469_brz].Payroll.Hire_Date', 'HireDate'
		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN HireDate DATE NOT NULL;

		EXEC sp_rename '[23469_brz].Payroll.Rehire_Date', 'RehireDate'
		

		EXEC sp_rename '[23469_brz].Payroll.Termination_Date', 'TerminationDate'
		

		EXEC sp_rename '[23469_brz].Labour_Position.Labor_Position_Code', 'LabourPositionCode'
		ALTER TABLE [23469_brz].Labour_Position
		ALTER COLUMN LabourPositionCode VARCHAR(50) NOT NULL;

		EXEC sp_rename '[23469_brz].Labour_Position.Labor_Position_Desc', 'LabourPositionDesc'
		ALTER TABLE [23469_brz].Labour_Position
		ALTER COLUMN LabourPositionDesc VARCHAR(100);
	END TRY
	BEGIN CATCH
		-- Error Details to be entered to audit table.
		-- ERROR_NUMBER()
		-- ERROR_SEVERITY()
		-- ERROR_STATE()
		-- ERROR_PROCEDURE()
		-- ERROR_LINE()
		-- ERROR_MESSAGE()
	END CATCH
END;

---------------------------------------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS [23469_brz].StandardiseContents;
GO
CREATE PROCEDURE [23469_brz].StandardiseContents
AS
BEGIN
	-- Works done
	--		1. Change the varchar contents to upperCase(Excluding the codes/IDs)
	BEGIN TRY
		UPDATE [23469_brz].Payroll
		SET EmployeeStatus = UPPER(EmployeeStatus);

		UPDATE [23469_brz].Payroll
		SET FirstName = UPPER(FirstName);

		UPDATE [23469_brz].Payroll
		SET LastName = UPPER(LastName);

		UPDATE [23469_brz].Payroll
		SET FacilityName = UPPER(FacilityName);

		UPDATE [23469_brz].Payroll
		SET RehireDate = NULL
		WHERE RehireDate = 'NULL'
		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN RehireDate DATE NULL;

		UPDATE [23469_brz].Payroll
		SET TerminationDate = NULL
		WHERE TerminationDate = 'NULL'
		ALTER TABLE [23469_brz].Payroll
		ALTER COLUMN TerminationDate DATE NULL;

		UPDATE [23469_brz].Labour_Position
		SET LabourPositionDesc = UPPER(LabourPositionDesc);
	END TRY
	BEGIN CATCH
		-- Error Details to be entered to audit table.
		-- ERROR_NUMBER()
		-- ERROR_SEVERITY()
		-- ERROR_STATE()
		-- ERROR_PROCEDURE()
		-- ERROR_LINE()
		-- ERROR_MESSAGE()
	END CATCH
END;

----------------------------------------------------------------------------------------------------------------

DROP PROCEDURE IF EXISTS [23469_brz].CreateSkey
GO
CREATE PROCEDURE [23469_brz].CreateSkey
AS
BEGIN
	--- Work DOne
	--- 1. Adding a Surrgate Key into the table to handle the Merge operations on Later Stages
	BEGIN TRY
		ALTER TABLE [23469_brz].Payroll
		ADD Skey VARCHAR(200) DEFAULT 2 NOT NULL;
		
		EXEC('UPDATE [23469_brz].Payroll
		SET Skey =  CONCAT(
							EmployeeCode, 
							HireDate, 
							RehireDate, 
							TerminationDate
					)'
		)
	END TRY
	BEGIN CATCH
		-- 
	END CATCH
END;

-------------------------------------------------------------------------------------------

SELECT * FROM [23469_brz].Payroll;
SELECT * FROM [23469_brz].Labour_Position;
GO





