-- List top 3 facilities based on employee tenure (consider only terminated employee)
WITH terminatedEmployeeTenure AS (
	SELECT
		FacilityCode,
		EmployeeCode,
		DATEDIFF(Day,HireDate,TerminationDate) AS TenureDays
	FROM
		[23469_gld].fact_Payroll
	WHERE TerminationDate IS NOT NULL
),
-- we will calculate the average tenure for each facility
FacilityTenure AS (
	SELECT
		FacilityCode,
		CAST(SUM(TenureDays)/COUNT(1) AS DECIMAL(10,2)) AS AvgTenure
	FROM
		terminatedEmployeeTenure
	WHERE
		TenureDays >= 1
	GROUP BY
		FacilityCode
)
SELECT TOP 3
	ft.FacilityCode,
	FacilityName AS TopFacilityByTenure,
	FacilityIncharge
FROM 
	FacilityTenure ft JOIN [23469_gld].dim_Facility df
	ON ft.FacilityCode=df.FacilityCode
ORDER BY
	AvgTenure DESC
;


-----------------------------------------------------------------------------------------------------
-- Identify the employees who worked in multiple facilities
SELECT
	EmployeeCode,
	COUNT(DISTINCT FacilityCode) AS FacilityCnt
FROM
	[23469_slv].Payroll
GROUP BY
	EmployeeCode
HAVING
	COUNT(DISTINCT FacilityCode) > 1
;

--------------------------------------------------------------------------------------------------------
-- Identify Employees with gaps in employement
SELECT
	EmployeeCode,
	SUM(DATEDIFF(DAY, RehireDate,TerminationDate)) AS Gap
FROM
	[23469_slv].Payroll
WHERE
	RehireDate IS NOT NULL AND
	TerminationDate IS NOT NULL
GROUP BY 
	EmployeeCode
HAVING
	SUM(DATEDIFF(DAY, RehireDate,TerminationDate)) > 0