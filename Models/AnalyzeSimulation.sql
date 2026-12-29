-- Price changes after a qualifying breakout, measured in the simulated direction.
SELECT p.Id, p.SymbolId, p.OpenTickDateTime, p.CloseTickDatetime,
       v.Low AS ZoneLow, v.High AS ZoneHigh, p.LastBarsRepetion AS Recurrence,
       p.Direction, p.OpenTickPrice, p.CloseTickPrice, p.ExitReason,
       CASE p.Direction
           WHEN 1 THEN p.CloseTickPrice - p.OpenTickPrice
           WHEN 2 THEN p.OpenTickPrice - p.CloseTickPrice
       END AS DirectionalPriceChange
FROM dbo.SimulatedPosition AS p
JOIN dbo.VolumeProfiler AS v ON v.Id = p.VolumeProfilerId
WHERE p.Status = 2
ORDER BY p.SymbolId, p.OpenTickDateTime, p.Id;
