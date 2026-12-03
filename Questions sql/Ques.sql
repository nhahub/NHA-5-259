
-- 1- What is the overall sales performance during the analysis period ?

SELECT
    COUNT(*) AS TotalTransactions,
    SUM(Price) AS TotalRevenue,
    AVG(Price) AS AverageTicketPrice,
    MAX(Price) AS HighestTicketPrice,
    MIN(Price) AS LowestTicketPrice,
    COUNT(DISTINCT PurchaseDateKey) AS ActiveSalesDays,

    DATEDIFF(
        DAY,
        MIN(PurchaseDate.FullDate),
        MAX(PurchaseDate.FullDate)
    ) + 1 AS TotalCalendarDays,

    CAST(
        SUM(Price) * 1.0 /
        NULLIF(COUNT(DISTINCT PurchaseDateKey), 0)
        AS DECIMAL(12,2)
    ) AS AverageRevenuePerActiveDay,

    CAST(
        SUM(Price) * 1.0 /
        NULLIF(
            DATEDIFF(
                DAY,
                MIN(PurchaseDate.FullDate),
                MAX(PurchaseDate.FullDate)
            ) + 1,
            0
        )
        AS DECIMAL(12,2)
    ) AS AverageRevenuePerCalendarDay

FROM dbo.FactRailwayTransactions AS f
 JOIN dbo.DimDate AS PurchaseDate
    ON f.PurchaseDateKey = PurchaseDate.DateKey;



-- 2- How does revenue change over time ?

SELECT
    PurchaseDate.[Year],
    PurchaseDate.[Month],
    PurchaseDate.MonthName,
    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,
    CAST(AVG(f.Price) AS DECIMAL(10,2)) AS AverageTicketPrice

FROM dbo.FactRailwayTransactions AS f
 JOIN dbo.DimDate AS PurchaseDate
    ON f.PurchaseDateKey = PurchaseDate.DateKey

GROUP BY
    PurchaseDate.[Year],
    PurchaseDate.[Month],
    PurchaseDate.MonthName

ORDER BY
    PurchaseDate.[Year],
    PurchaseDate.[Month];



-- 3- Which sales channel generates more revenue ?

SELECT
    pt.PurchaseType,
    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,
    CAST(AVG(f.Price) AS DECIMAL(10,2)) AS AverageTicketPrice,

    CAST(
        SUM(f.Price) * 100.0 /
        SUM(SUM(f.Price)) OVER ()
        AS DECIMAL(5,2)
    ) AS RevenuePercentage

FROM dbo.FactRailwayTransactions AS f
 JOIN dbo.DimPurchaseType AS pt
    ON f.PurchaseTypeKey = pt.PurchaseTypeKey

GROUP BY
    pt.PurchaseType

ORDER BY
    TotalRevenue DESC;



-- 4- Which payment method generates the highest revenue ?

SELECT
    p.PaymentMethod,
    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,
    CAST(AVG(f.Price) AS DECIMAL(10,2)) AS AverageTicketPrice,

    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS TransactionPercentage,

    CAST(
        SUM(f.Price) * 100.0 /
        SUM(SUM(f.Price)) OVER ()
        AS DECIMAL(5,2)
    ) AS RevenuePercentage

FROM dbo.FactRailwayTransactions AS f
    JOIN dbo.DimPayment AS p
    ON f.PaymentKey = p.PaymentKey

GROUP BY
    p.PaymentMethod

ORDER BY
    TotalRevenue DESC;



-- 5- Which ticket classes and types generate the most revenue ?

SELECT
    t.TicketClass,
    t.TicketType,
    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,
    CAST(AVG(f.Price) AS DECIMAL(10,2)) AS AverageTicketPrice,

    CAST(
        SUM(f.Price) * 100.0 /
        SUM(SUM(f.Price)) OVER ()
        AS DECIMAL(5,2)
    ) AS RevenuePercentage

FROM dbo.FactRailwayTransactions AS f
 JOIN dbo.DimTicket AS t
    ON f.TicketKey = t.TicketKey

GROUP BY
    t.TicketClass,
    t.TicketType

ORDER BY
    TotalRevenue DESC;



-- 6- Which railway routes generate the most revenue?

SELECT TOP 10
    DepartureStation.StationName AS DepartureStation,
    ArrivalStation.StationName AS ArrivalStation,
    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,
    CAST(AVG(f.Price) AS DECIMAL(10,2)) AS AverageTicketPrice

FROM dbo.FactRailwayTransactions AS f

 JOIN dbo.DimStation AS DepartureStation
    ON f.DepartureStationKey = DepartureStation.StationKey

 JOIN dbo.DimStation AS ArrivalStation
    ON f.ArrivalStationKey = ArrivalStation.StationKey

GROUP BY
    DepartureStation.StationName,
    ArrivalStation.StationName

ORDER BY
    TotalRevenue DESC;


-- 7- What is the distribution of journey statuses ?

SELECT
    js.JourneyStatus,
    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,

    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS TransactionPercentage,

    CAST(
        SUM(f.Price) * 100.0 /
        SUM(SUM(f.Price)) OVER ()
        AS DECIMAL(5,2)
    ) AS RevenuePercentage

FROM dbo.FactRailwayTransactions AS f
 JOIN dbo.DimJourneyStatus AS js
    ON f.JourneyStatusKey = js.JourneyStatusKey

GROUP BY
    js.JourneyStatus

ORDER BY
    TotalTransactions DESC;



-- 8- How do refund requests vary by journey status ?

SELECT
    js.JourneyStatus,
    f.RefundFlag,
    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TicketRevenue,

    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY js.JourneyStatus)
        AS DECIMAL(5,2)
    ) AS PercentageWithinStatus

FROM dbo.FactRailwayTransactions AS f
 JOIN dbo.DimJourneyStatus AS js
    ON f.JourneyStatusKey = js.JourneyStatusKey

GROUP BY
    js.JourneyStatus,
    f.RefundFlag

ORDER BY
    js.JourneyStatus,
    f.RefundFlag;

-- 9- What are the most common reasons for delays and cancellations ?

SELECT
    js.JourneyStatus,
    dr.DelayReason,
    COUNT(*) AS TotalTransactions,

    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (PARTITION BY js.JourneyStatus)
        AS DECIMAL(5,2)
    ) AS PercentageWithinStatus

FROM dbo.FactRailwayTransactions AS f

JOIN dbo.DimJourneyStatus AS js
    ON f.JourneyStatusKey = js.JourneyStatusKey

 JOIN dbo.DimDelayReason AS dr
    ON f.DelayReasonKey = dr.DelayReasonKey

WHERE
    js.JourneyStatus IN ('Delayed', 'Cancelled')

GROUP BY
    js.JourneyStatus,
    dr.DelayReason

ORDER BY
    js.JourneyStatus,
    TotalTransactions DESC;



-- 10- Which departure stations generate the most revenue ?

SELECT TOP 10
    s.StationName AS DepartureStation,
    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,
    CAST(AVG(f.Price) AS DECIMAL(10,2)) AS AverageTicketPrice

FROM dbo.FactRailwayTransactions AS f

 JOIN dbo.DimStation AS s
    ON f.DepartureStationKey = s.StationKey

GROUP BY
    s.StationName

ORDER BY
    TotalRevenue DESC;



-- 11- Which arrival destinations are most popular ?

SELECT TOP 10
    s.StationName AS ArrivalDestination,
    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,
    CAST(AVG(f.Price) AS DECIMAL(10,2)) AS AverageTicketPrice

FROM dbo.FactRailwayTransactions AS f

JOIN dbo.DimStation AS s
    ON f.ArrivalStationKey = s.StationKey

GROUP BY
    s.StationName

ORDER BY
    TotalTransactions DESC;



-- 12- How does Railcard usage affect sales and revenue ?

SELECT
    t.Railcard,
    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,
    CAST(AVG(f.Price) AS DECIMAL(10,2)) AS AverageTicketPrice,

    CAST(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER ()
        AS DECIMAL(5,2)
    ) AS TransactionPercentage,

    CAST(
        SUM(f.Price) * 100.0 /
        SUM(SUM(f.Price)) OVER ()
        AS DECIMAL(5,2)
    ) AS RevenuePercentage

FROM dbo.FactRailwayTransactions AS f

 JOIN dbo.DimTicket AS t
    ON f.TicketKey = t.TicketKey

GROUP BY
    t.Railcard

ORDER BY
    TotalRevenue DESC;
GO


-- 13- How far in advance do customers purchase tickets ?

SELECT
    CASE
        WHEN DATEDIFF(DAY, PurchaseDate.FullDate, JourneyDate.FullDate) < 0
            THEN 'Invalid Date Sequence'
        WHEN DATEDIFF(DAY, PurchaseDate.FullDate, JourneyDate.FullDate) = 0
            THEN 'Same Day'
        WHEN DATEDIFF(DAY, PurchaseDate.FullDate, JourneyDate.FullDate) BETWEEN 1 AND 7
            THEN '1-7 Days'
        WHEN DATEDIFF(DAY, PurchaseDate.FullDate, JourneyDate.FullDate) BETWEEN 8 AND 30
            THEN '8-30 Days'
        WHEN DATEDIFF(DAY, PurchaseDate.FullDate, JourneyDate.FullDate) BETWEEN 31 AND 90
            THEN '31-90 Days'
        ELSE '90+ Days'
    END AS PurchaseLeadTime,

    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,
    CAST(AVG(f.Price) AS DECIMAL(10,2)) AS AverageTicketPrice

FROM dbo.FactRailwayTransactions AS f

 JOIN dbo.DimDate AS PurchaseDate
    ON f.PurchaseDateKey = PurchaseDate.DateKey

JOIN dbo.DimDate AS JourneyDate
    ON f.JourneyDateKey = JourneyDate.DateKey

GROUP BY
    CASE
        WHEN DATEDIFF(DAY, PurchaseDate.FullDate, JourneyDate.FullDate) < 0
            THEN 'Invalid Date Sequence'
        WHEN DATEDIFF(DAY, PurchaseDate.FullDate, JourneyDate.FullDate) = 0
            THEN 'Same Day'
        WHEN DATEDIFF(DAY, PurchaseDate.FullDate, JourneyDate.FullDate) BETWEEN 1 AND 7
            THEN '1-7 Days'
        WHEN DATEDIFF(DAY, PurchaseDate.FullDate, JourneyDate.FullDate) BETWEEN 8 AND 30
            THEN '8-30 Days'
        WHEN DATEDIFF(DAY, PurchaseDate.FullDate, JourneyDate.FullDate) BETWEEN 31 AND 90
            THEN '31-90 Days'
        ELSE '90+ Days'
    END

ORDER BY
    TotalTransactions DESC;

-- 14- During which hours do customers make purchases ?

SELECT
    CASE
        WHEN f.PurchaseTime IS NULL
            THEN 'Unknown'
        WHEN DATEPART(HOUR, f.PurchaseTime) BETWEEN 5 AND 11
            THEN 'Morning (05:00-11:59)'
        WHEN DATEPART(HOUR, f.PurchaseTime) BETWEEN 12 AND 17
            THEN 'Afternoon (12:00-17:59)'
        WHEN DATEPART(HOUR, f.PurchaseTime) BETWEEN 18 AND 22
            THEN 'Evening (18:00-22:59)'
        ELSE 'Night (23:00-04:59)'
    END AS PurchaseTimePeriod,

    COUNT(*) AS TotalTransactions,
    SUM(f.Price) AS TotalRevenue,
    CAST(AVG(f.Price) AS DECIMAL(10,2)) AS AverageTicketPrice

FROM dbo.FactRailwayTransactions AS f

GROUP BY
    CASE
        WHEN f.PurchaseTime IS NULL
            THEN 'Unknown'
        WHEN DATEPART(HOUR, f.PurchaseTime) BETWEEN 5 AND 11
            THEN 'Morning (05:00-11:59)'
        WHEN DATEPART(HOUR, f.PurchaseTime) BETWEEN 12 AND 17
            THEN 'Afternoon (12:00-17:59)'
        WHEN DATEPART(HOUR, f.PurchaseTime) BETWEEN 18 AND 22
            THEN 'Evening (18:00-22:59)'
        ELSE 'Night (23:00-04:59)'
    END

ORDER BY
    TotalTransactions DESC;


-- 15- Which purchase channels have the highest refund request rates ?

SELECT
    pt.PurchaseType,
    COUNT(*) AS TotalTransactions,
    SUM(CAST(f.RefundFlag AS INT)) AS TotalRefundRequests,

    CAST(
        SUM(CAST(f.RefundFlag AS INT)) * 100.0 /
        NULLIF(COUNT(*), 0)
        AS DECIMAL(5,2)
    ) AS RefundRequestRate,

    SUM(f.Price) AS TotalRevenue

FROM dbo.FactRailwayTransactions AS f

 JOIN dbo.DimPurchaseType AS pt
    ON f.PurchaseTypeKey = pt.PurchaseTypeKey

GROUP BY
    pt.PurchaseType

ORDER BY
    RefundRequestRate DESC;
