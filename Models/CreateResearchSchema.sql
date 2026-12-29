CREATE TABLE [Candle] (
    [Id] int NOT NULL IDENTITY,
    [datetime] datetime NULL,
    [open] decimal(18,4) NOT NULL,
    [high] decimal(18,4) NOT NULL,
    [low] decimal(18,4) NOT NULL,
    [close] decimal(18,4) NOT NULL,
    [SymbolId] int NOT NULL,
    CONSTRAINT [PK_Candle] PRIMARY KEY ([Id])
);
GO


CREATE TABLE [Symbol] (
    [Id] int NOT NULL IDENTITY,
    [Name] nvarchar(8) NOT NULL,
    [Exchange] nvarchar(8) NOT NULL,
    [Period] nvarchar(8) NOT NULL,
    [LastCandleProccessed] datetime2 NOT NULL,
    [RecentCandlesForVolumeSelector] tinyint NOT NULL,
    [MinimumRecurrence] tinyint NOT NULL,
    [RangeCandlesFoCalcVolume] tinyint NOT NULL,
    [ConfirmTrendNum] decimal(12,6) NOT NULL,
    [VpLowHigh] decimal(12,6) NOT NULL,
    [TakeProfitMultiple] decimal(3,1) NOT NULL,
    [StopLossMultiple] decimal(3,1) NOT NULL,
    [SimulationDirection] int NOT NULL,
    [Active] bit NOT NULL,
    [ApproximateHomeConversion] decimal(12,6) NOT NULL,
    [AverageSpread] decimal(14,6) NOT NULL,
    [StartCandle] datetime2 NOT NULL,
    CONSTRAINT [PK_Symbol] PRIMARY KEY ([Id])
);
GO


CREATE TABLE [TickDB] (
    [Id] int NOT NULL IDENTITY,
    [TickDBDatetime] datetime2 NOT NULL,
    [CandleDatetime] datetime2 NOT NULL,
    [Ask] decimal(12,6) NOT NULL,
    [Bid] decimal(12,6) NOT NULL,
    [Period] decimal(12,6) NOT NULL,
    [SymbolId] int NOT NULL,
    [Tradeable] bit NOT NULL,
    CONSTRAINT [PK_TickDB] PRIMARY KEY ([Id])
);
GO


CREATE TABLE [VolumeProfiler] (
    [Id] int NOT NULL IDENTITY,
    [Datetime] datetime2 NOT NULL,
    [High] decimal(12,6) NOT NULL,
    [Low] decimal(12,6) NOT NULL,
    [LastBarRepetationVolume] int NULL,
    [SymbolId] int NOT NULL,
    [CandleId] int NOT NULL,
    CONSTRAINT [PK_VolumeProfiler] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_VolumeProfiler_Candle_CandleId] FOREIGN KEY ([CandleId]) REFERENCES [Candle] ([Id]) ON DELETE CASCADE
);
GO


CREATE TABLE [SimulatedPosition] (
    [Id] int NOT NULL IDENTITY,
    [VolumeProfilerId] int NOT NULL,
    [OpenTickPrice] decimal(14,6) NOT NULL,
    [OpenTickDateTime] datetime2 NOT NULL,
    [CloseTickDatetime] datetime2 NOT NULL,
    [RecordedAtUtc] datetime2 NOT NULL,
    [LastBarsRepetion] int NULL,
    [CounterCandelDiff] int NOT NULL,
    [Direction] int NOT NULL,
    [TakeProfit] decimal(14,6) NOT NULL,
    [StopLoss] decimal(14,6) NOT NULL,
    [VPlow_high] decimal(14,6) NOT NULL,
    [PeriodTickMin] decimal(18,2) NOT NULL,
    [LotSize] decimal(18,6) NOT NULL,
    [ReservedMargin] decimal(18,2) NOT NULL,
    [AccountMargin] decimal(18,2) NOT NULL,
    [ExitReason] int NOT NULL,
    [History] nvarchar(max) NOT NULL,
    [Status] int NOT NULL,
    [SymbolId] int NOT NULL,
    [CloseTickPrice] decimal(14,6) NOT NULL,
    [Revenue] decimal(18,3) NOT NULL,
    [LastTotalBalance] decimal(18,2) NOT NULL,
    CONSTRAINT [PK_SimulatedPosition] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_SimulatedPosition_VolumeProfiler_VolumeProfilerId] FOREIGN KEY ([VolumeProfilerId]) REFERENCES [VolumeProfiler] ([Id]) ON DELETE CASCADE
);
GO


CREATE INDEX [IX_SimulatedPosition_VolumeProfilerId] ON [SimulatedPosition] ([VolumeProfilerId]);
GO


CREATE INDEX [IX_VolumeProfiler_CandleId] ON [VolumeProfiler] ([CandleId]);
GO
