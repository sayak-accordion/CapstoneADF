

-- Query for full load dim Facility
DROP PROCEDURE IF EXISTS [23469_gld].dim_Facility_Full
GO
CREATE PROCEDURE [23469_gld].dim_Facility_Full
AS
BEGIN
	BEGIN TRY
		SELECT 
			DISTINCT FacilityCode,
			FacilityName,
			FacilityIncharge
		FROM [23469_slv].Payroll
	END TRY
	BEGIN CATCH
	END CATCH
END

-------------------------------------------------------------------------------------

-- dim Labour Position Query

DROP PROCEDURE IF EXISTS [23469_gld].dim_LabourPos_Full
GO
CREATE PROCEDURE [23469_gld].dim_LabourPos_Full
AS
BEGIN
	BEGIN TRY
		WITH LabourCodes AS (
			SELECT
				DISTINCT LabourPositionCode
			FROM
				[23469_slv].Payroll
			UNION
			SELECT 
				DISTINCT LabourPositionCode
			FROM
				[23469_slv].Labour_Position
		)
		SELECT 
			lc.LabourPositionCode,
			CASE 
				WHEN lp.LabourPositionDesc IS NULL THEN
					'No Description given'
				ELSE lp.LabourPositionDesc
			END AS LabourPositionDesc
		FROM
			LabourCodes lc LEFT JOIN [23469_slv].Labour_Position lp
			ON lc.LabourPositionCode = lp.LabourPositionCode
	END TRY
	BEGIN CATCH
	END CATCH
END
----------------------------------------------------------------------------------------------

DROP FUNCTION IF EXISTS [23469_gld].MaxOf3Dates
GO
CREATE FUNCTION [23469_gld].MaxOf3Dates(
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
------------------------------------------------------------------------------------------------------
-- fact payroll full load

DROP PROCEDURE IF EXISTS [23469_gld].fact_Payroll_Full
GO
CREATE PROCEDURE [23469_gld].fact_Payroll_Full
AS
BEGIN
	BEGIN TRY
		WITH DataWithNewestDate AS(
			SELECT
				EmployeeCode,
				Skey,
				[23469_slv].MaxOf3Dates(HireDate,RehireDate,TerminationDate) AS ptr
			FROM [23469_slv].Payroll
		),
		LatestData AS (
			SELECT 
				Skey,
				ROW_NUMBER() OVER (
					PARTITION BY EmployeeCode
					ORDER BY ptr DESC
				) AS rn
			FROM
				DataWithNewestDate
		)
		SELECT 
			p.Skey,
			EmployeeCode,
			Badge,
			EmployeeStatus,
			FirstName,
			LastName,
			FacilityCode,
			LabourPositionCode,
			DOB,
			EmployeeAdded,
			HireDate,
			RehireDate,
			TerminationDate
		FROM 
			[23469_slv].Payroll p JOIN LatestData l
			ON p.Skey = l.Skey
		WHERE
			rn=1;
	END TRY
	BEGIN CATCH
	END CATCH
END

------------------------------------------------------------------------
-- 
SELECT * FROM [23469_gld].dim_Facility;
SELECT * FROM [23469_gld].dim_Labour_Position;
SELECT * FROM [23469_gld].fact_Payroll;

-------------------------------------------------------------------

DROP PROCEDURE IF EXISTS [23469_gld].AddGoldConstraints
GO
CREATE PROCEDURE [23469_gld].AddGoldConstraints
AS
BEGIN
	-- Works Done
	-- 1. Adding PK contraint to dim_Facility(FacilityCode)
	-- 2. Adding PK Constraint to dim_LabourPosition(LabourPositionCode)
	-- 3. Making FK relations with the fact_Payroll 
	BEGIN TRY
		ALTER TABLE [23469_gld].dim_Facility
		ALTER COLUMN FacilityCode VARCHAR(50) NOT NULL;
		EXEC ('
			ALTER TABLE [23469_gld].dim_Facility
			ADD CONSTRAINT PK_dim_facility
			PRIMARY KEY (FacilityCode)
		')

		ALTER TABLE [23469_gld].dim_Labour_Position
		ALTER COLUMN LabourPositionCode VARCHAR(50) NOT NULL
		EXEC('
			ALTER TABLE [23469_gld].dim_Labour_Position
			ADD CONSTRAINT PK_dim_LabourPosition
			PRIMARY KEY (LabourPositionCode)
		')

		ALTER TABLE [23469_gld].fact_Payroll
		ADD CONSTRAINT FK_Faciliy
		FOREIGN KEY (FacilityCode) REFERENCES [23469_gld].dim_Facility(FacilityCode)

		ALTER TABLE [23469_gld].fact_Payroll
		ADD CONSTRAINT FK_LabourPosition
		FOREIGN KEY (LabourPositionCode) REFERENCES [23469_gld].dim_Labour_Position(LabourPositionCode)
	END TRY
	BEGIN CATCH
	END CATCH
END

-----------------------------------------------------------------------------------------------------------
SELECT 
	* 
FROM 
	[23469_gld].dim_Facility df JOIN (
		SELECT 
			DISTINCT FacilityCode,
			FacilityName,
			FacilityIncharge
		FROM [23469_slv].Payroll
	) t
	ON df.FacilityCode = t.FacilityCode
ORDER BY df.FacilityCode;

-- dim_Facility Incremental Load
DROP PROCEDURE IF EXISTS [23469_gld].dim_Facility_Incremental
GO
CREATE PROCEDURE [23469_gld].dim_Facility_Incremental
AS
BEGIN
	BEGIN TRY
		MERGE [23469_gld].dim_Facility AS TARGET
		USING (
			SELECT 
				DISTINCT FacilityCode,
				FacilityName,
				FacilityIncharge
			FROM [23469_slv].Payroll
		) AS SOURCE
		ON TARGET.FacilityCode = SOURCE.FacilityCode
		WHEN MATCHED THEN
			UPDATE SET TARGET.FacilityName = SOURCE.FacilityName,
						TARGET.FacilityIncharge = SOURCE.FacilityIncharge
		WHEN NOT MATCHED BY TARGET THEN
			INSERT (FacilityCode, FacilityName,FacilityIncharge)
			VALUES (
				SOURCE.FacilityCode,
				SOURCE.FacilityName,
				SOURCE.FacilityIncharge
			)
		WHEN NOT MATCHED BY SOURCE THEN
			DELETE;
	END TRY
	BEGIN CATCH
	END CATCH
END

SELECT * FROM [23469_gld].dim_Facility;
-----------------------------------------------------------------------------------------------------
-- dim_LabourPosition Incremental LOad

DROP PROCEDURE IF EXISTS [23469_gld].dim_LabourPos_Incremental
GO
CREATE PROCEDURE [23469_gld].dim_LabourPos_Incremental
AS
BEGIN
	BEGIN TRY
		MERGE [23469_gld].dim_Labour_Position AS TARGET
		USING (
			SELECT 
				 DISTINCT lc.LabourPositionCode,
				CASE 
					WHEN lp.LabourPositionDesc IS NULL THEN
						'No Description given'
					ELSE lp.LabourPositionDesc
				END AS LabourPositionDesc
			FROM
				[23469_slv].Payroll lc LEFT JOIN [23469_slv].Labour_Position lp
				ON lc.LabourPositionCode = lp.LabourPositionCode
			UNION
			SELECT 
				 DISTINCT LabourPositionCode,
				CASE 
					WHEN LabourPositionDesc IS NULL THEN
						'No Description given'
					ELSE LabourPositionDesc
				END AS LabourPositionDesc
			FROM
				[23469_slv].Labour_Position
		) AS SOURCE
		ON TARGET.LabourPositionCode = SOURCE.LabourPositionCode
		WHEN MATCHED THEN
			UPDATE SET TARGET.LabourPositionDesc = SOURCE.LabourPositionDesc
		WHEN NOT MATCHED BY TARGET THEN
			INSERT (LabourPositionCode, LabourPositionDesc)
			VALUES (
				SOURCE.LabourPositionCode,
				SOURCE.LabourPositionDesc
			)
		WHEN NOT MATCHED BY SOURCE THEN
			DELETE;
	END TRY
	BEGIN CATCH
	END CATCH
END

SELECT * FROM [23469_gld].dim_LabourPosition;

--------------------------------------------------------------------------------------------------------

-- fact_Payroll Incremental
DROP PROCEDURE IF EXISTS [23469_gld].fact_Payroll_Incremental
GO
CREATE PROCEDURE [23469_gld].fact_Payroll_Incremental
AS
BEGIN
	BEGIN TRY
		MERGE [23469_gld].fact_Payroll AS TARGET
		USING (
			SELECT * FROM (
				SELECT 
					Skey,
					EmployeeCode,
					Badge,
					EmployeeStatus,
					FirstName,
					LastName,
					FacilityCode,
					LabourPositionCode,
					DOB,
					EmployeeAdded,
					HireDate,
					RehireDate,
					TerminationDate,
					ROW_NUMBER() OVER (
							PARTITION BY EmployeeCode
							ORDER BY [23469_slv].MaxOf3Dates(HireDate,RehireDate,TerminationDate) DESC
						) AS rn
					FROM 
						[23469_slv].Payroll
			) t
			WHERE rn=1
		) AS SOURCE
		ON SOURCE.Skey = TARGET.Skey
		WHEN MATCHED THEN
			UPDATE SET TARGET.Badge = TARGET.Badge
		WHEN NOT MATCHED BY TARGET THEN
			INSERT(Skey,EmployeeCode,Badge,EmployeeStatus,FirstName,
					LastName,FacilityCode,LabourPositionCode,DOB,
					EmployeeAdded,HireDate,RehireDate,TerminationDate)
			VALUES (SOURCE.Skey,SOURCE.EmployeeCode,SOURCE.Badge,SOURCE.EmployeeStatus,SOURCE.FirstName,
					SOURCE.LastName,SOURCE.FacilityCode,SOURCE.LabourPositionCode,SOURCE.DOB,
					SOURCE.EmployeeAdded,SOURCE.HireDate,SOURCE.RehireDate,SOURCE.TerminationDate)
		WHEN NOT MATCHED BY SOURCE THEN
			DELETE;
	END TRY
	BEGIN CATCH
	END CATCH
END

SELECT * FROM [23469_gld].fact_Payroll

--------------------------------------------------------------------------------------------------------------