
-- DIM DATE
CREATE TABLE dbo.DimDate
(
    DateKey       INT PRIMARY KEY,
    FullDate      DATE NOT NULL,
    DayNumber     INT,
    MonthNumber   INT,
    MonthName     NVARCHAR(20),
    Quarter       INT,
    Year          INT
);
GO

-- DIM STATION
CREATE TABLE dbo.DimStation
(
    StationKey    INT IDENTITY(1,1) PRIMARY KEY,
    StationName   NVARCHAR(150) NOT NULL UNIQUE
);
GO

-- DIM TICKET
CREATE TABLE dbo.DimTicket
(
    TicketKey     INT IDENTITY(1,1) PRIMARY KEY,
    TicketClass   NVARCHAR(50) NOT NULL,
    TicketType    NVARCHAR(100) NOT NULL,

    CONSTRAINT UQ_DimTicket
    UNIQUE (TicketClass, TicketType)
);
GO

-- DIM PAYMENT
CREATE TABLE dbo.DimPayment
(
    PaymentKey      INT IDENTITY(1,1) PRIMARY KEY,
    PaymentMethod   NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- DIM PURCHASE TYPE
CREATE TABLE dbo.DimPurchaseType
(
    PurchaseTypeKey   INT IDENTITY(1,1) PRIMARY KEY,
    PurchaseType      NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- DIM JOURNEY STATUS
CREATE TABLE dbo.DimJourneyStatus
(
    JourneyStatusKey   INT IDENTITY(1,1) PRIMARY KEY,
    JourneyStatus      NVARCHAR(50) NOT NULL UNIQUE
);
GO

-- DIM DELAY REASON
CREATE TABLE dbo.DimDelayReason
(
    DelayReasonKey   INT IDENTITY(1,1) PRIMARY KEY,
    DelayReason      NVARCHAR(100) NOT NULL UNIQUE
);
GO

 -- FACT TABLE

CREATE TABLE dbo.FactRailwayTransactions
(
    TransactionID       INT PRIMARY KEY,

    PurchaseDateKey     INT,
    JourneyDateKey      INT,

    DepartureStationKey INT,
    ArrivalStationKey   INT,

    TicketKey           INT,
    PaymentKey          INT,
    PurchaseTypeKey     INT,
    JourneyStatusKey    INT,
    DelayReasonKey      INT,

    PurchaseTime        TIME(0),
    DepartureTime       TIME(0),
    ArrivalTime         TIME(0),
    ActualArrivalTime   TIME(0),

    Railcard            NVARCHAR(100),
    Price               DECIMAL(10,2),
    RefundFlag          BIT,

    CONSTRAINT FK_Fact_PurchaseDate
        FOREIGN KEY (PurchaseDateKey)
        REFERENCES dbo.DimDate(DateKey),

    CONSTRAINT FK_Fact_JourneyDate
        FOREIGN KEY (JourneyDateKey)
        REFERENCES dbo.DimDate(DateKey),

    CONSTRAINT FK_Fact_DepartureStation
        FOREIGN KEY (DepartureStationKey)
        REFERENCES dbo.DimStation(StationKey),

    CONSTRAINT FK_Fact_ArrivalStation
        FOREIGN KEY (ArrivalStationKey)
        REFERENCES dbo.DimStation(StationKey),

    CONSTRAINT FK_Fact_Ticket
        FOREIGN KEY (TicketKey)
        REFERENCES dbo.DimTicket(TicketKey),

    CONSTRAINT FK_Fact_Payment
        FOREIGN KEY (PaymentKey)
        REFERENCES dbo.DimPayment(PaymentKey),

    CONSTRAINT FK_Fact_PurchaseType
        FOREIGN KEY (PurchaseTypeKey)
        REFERENCES dbo.DimPurchaseType(PurchaseTypeKey),

    CONSTRAINT FK_Fact_JourneyStatus
        FOREIGN KEY (JourneyStatusKey)
        REFERENCES dbo.DimJourneyStatus(JourneyStatusKey),

    CONSTRAINT FK_Fact_DelayReason
        FOREIGN KEY (DelayReasonKey)
        REFERENCES dbo.DimDelayReason(DelayReasonKey)
);
