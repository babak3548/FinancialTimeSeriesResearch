-- Coverage by instrument.
SELECT SymbolId, COUNT_BIG(*) AS CandleCount,
       MIN([datetime]) AS FirstCandle, MAX([datetime]) AS LastCandle
FROM dbo.Candle
GROUP BY SymbolId;

-- Outcomes of completed simulations by recurrence and direction.
SELECT SymbolId, LastBarsRepetion AS Recurrence, Direction,
       COUNT_BIG(*) AS ClosedPositions,
       COUNT_BIG(CASE WHEN ExitReason = 1 THEN 1 END) AS TargetHits,
       COUNT_BIG(CASE WHEN ExitReason = 2 THEN 1 END) AS StopHits,
       AVG(Revenue) AS MeanSimulatedResult
FROM dbo.SimulatedPosition
WHERE Status = 2
GROUP BY SymbolId, LastBarsRepetion, Direction
ORDER BY SymbolId, Recurrence, Direction;
