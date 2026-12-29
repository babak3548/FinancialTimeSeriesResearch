-- Run in SQLCMD mode in the empty research database with SourceDatabase set.
-- Only input data is copied. The target must use the same instrument IDs.
SET XACT_ABORT ON;
IF EXISTS (SELECT 1 FROM dbo.Candle) OR EXISTS (SELECT 1 FROM dbo.TickDB)
    THROW 50001, 'The target must have empty market data tables.', 1;

BEGIN TRANSACTION;

INSERT INTO dbo.Candle ([datetime], [open], [high], [low], [close], SymbolId)
SELECT [datetime], [open], [high], [low], [close], SymbolId
FROM [$(SourceDatabase)].dbo.Candle
ORDER BY SymbolId, [datetime], Id;

INSERT INTO dbo.TickDB (TickDBDatetime, CandleDatetime, Ask, Bid, Period, SymbolId, Tradeable)
SELECT TickDBDatetime, CandleDatetime, Ask, Bid, Period, SymbolId, Tradeable
FROM [$(SourceDatabase)].dbo.TickDB
ORDER BY SymbolId, TickDBDatetime, Id;

COMMIT TRANSACTION;
