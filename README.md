# Financial Time-Series Research

**Computational Analysis of Price-Level Recurrence and Breakout Patterns**

Independent exploratory research and software engineering prototype · 2024

I conducted this research in 2024 and made the source code public in 2026.

## Overview

This project investigates historical price patterns and short-term dynamics in financial time series. Its central idea is to represent candle price ranges as discrete intervals, quantify how frequently historical candles overlap those intervals, and examine subsequent price movements beyond recurrent price zones.

The original implementation combines rule-based feature extraction, configurable analytical algorithms, historical data processing, simulation mechanisms, and relational data management. It is an exploratory foundation for quantitative research and subsequent machine learning experiments, not a validated forecasting model or a claim of profitable performance.

## Research Question

Can historical price-level recurrence and subsequent breakout patterns provide predictive information about short-term financial market movements?

The following hypotheses motivate further evaluation:

1. Historical price-range recurrence may be associated with subsequent price behavior near frequently observed levels.
2. Price movement beyond a recurrent interval, combined with a displacement threshold, may contain information about short-term directional continuation.
3. The predictive usefulness of these features may depend on the observation window, interval width, confirmation threshold, instrument, and market conditions.

These are research hypotheses, not established findings.

## Methodology

### 1. Price Range Discretization

The algorithm divides the low-to-high range of each OHLC candle into contiguous price intervals with a configurable width. The number of intervals therefore varies with the candle's price range. The final interval is truncated at the candle high if necessary.

Let $L_t$ and $H_t$ denote the low and high of candle $t$, and let $w>0$ be the configured interval width. Define:

$$
B_{t,j} =
\left[L_t+jw,\;\min(L_t+(j+1)w,H_t)\right]
$$

for each interval whose lower boundary is below $H_t$.

![Figure 1: A candle ranging from 100 to 120 is partitioned into ten price intervals of width 2.](docs/images/01-price-range-discretization.png)

*Figure 1. Conceptual illustration of fixed-width price-range discretization. The illustrated values are synthetic and do not represent experimental results.*

This operation provides a discrete representation of price space that can be compared across historical candles.

**Implementation:** [ProcessAndSaveCandleInfo.cs](CandleConsumerModule/ProcessAndSaveCandleInfo.cs), in particular the interval construction method and the configurable interval-width parameter.

### 2. Historical Price-Level Recurrence

For every candidate price interval, the algorithm examines a rolling window of preceding candles. Its intended feature is the number of distinct historical candles whose price ranges intersect the interval.

For a fixed candidate price interval $B_j=[a_j,b_j]$ and a lookback of $N$ candles, the recurrence feature can be expressed as:

$$
R_t(B_j)=\sum_{i=t-N}^{t-1}
\mathbf{1}\left([L_i,H_i]\cap B_j\ne\varnothing\right)
$$

where:

- $N$ is the number of preceding candles in the observation window.
- $B_j$ is the candidate price interval.
- $L_i$ and $H_i$ are the low and high of historical candle $i$.
- $\mathbf{1}(\cdot)$ is an indicator that equals 1 when the condition holds and 0 otherwise.
- $R_t(B_j)$ is the intended count of preceding candles intersecting that interval.

For closed intervals, a complete overlap condition is:

$$
L_i\le b_j \quad\land\quad H_i\ge a_j
$$

The existing prototype uses prior discretized interval endpoints to approximate overlap and counts distinct candle identifiers. Its overlap condition should be refined to cover all intersection cases, including containment. The equation above expresses the intended feature rather than asserting that the existing implementation handles every edge case correctly.

The original implementation has an initial lookback setting of 32 candles, which can be overridden through the instrument configuration.

![Figure 2: Nine historical candles and their price-interval recurrence counts, highlighting the interval intersected by all nine candles.](docs/images/02-historical-price-level-recurrence.png)

*Figure 2. Synthetic rolling-window example. The highlighted interval [106, 108] intersects all nine historical candles, giving it a recurrence count of 9 in this illustration.*

This representation relates to rolling-window analysis and price-range occupancy. Although the existing source code uses the name VolumeProfiler, the calculated feature measures **price-range recurrence**, not traded volume, transaction count, time spent at price, or the actual number of price reversals.

**Implementation:** [ProcessAndSaveCandleInfo.cs](CandleConsumerModule/ProcessAndSaveCandleInfo.cs) and [VolumeProfiler.cs](Models/VolumeProfiler.cs).

### 3. Identification and Ranking of Recurrent Price Zones

Candidate intervals are filtered using a configurable minimum recurrence count and ranked in descending order of historical recurrence.

The most recurrent intervals are potential regions of interest for analyzing subsequent market behavior. The current implementation evaluates qualifying candidates in recurrence order; it does not always restrict evaluation to only the single highest-ranked interval.

This step is conceptually related to computational support and resistance detection. However, historical overlap alone does not establish that a price level will act as a support or resistance barrier. That relationship must be evaluated empirically using clearly defined entry, bounce, and breakout events.

**Implementation:** [TraderAgent.cs](CandleConsumerModule/TickConsumerModule/TraderAgent.cs), including the selection of recent candles and relevant recurrence profiles.

### 4. Threshold-Based Breakout Detection

The prototype evaluates directional price movements beyond selected recurrent intervals using two configurable conditions: displacement beyond the interval boundary and displacement from the current candle's opening price.

Let:

- $a_j$ and $b_j$ be the lower and upper interval boundaries.
- $\delta$ be the configured confirmation threshold.
- $w$ be the price-interval width.
- $O_t$ be the current candle's opening price.
- $P_{\mathrm{ask}}$ and $P_{\mathrm{bid}}$ be the observed ask and bid price updates.

In the existing rule, an upward candidate is identified when:

$$
P_{\mathrm{ask}}>b_j+\delta
\quad\land\quad
P_{\mathrm{ask}}-O_t>\frac{w}{3}
$$

A downward candidate is identified when:

$$
P_{\mathrm{bid}}<a_j-\delta
\quad\land\quad
O_t-P_{\mathrm{bid}}>\frac{w}{3}
$$

![Figure 3: An illustrative upward price movement exceeds a recurrent zone and meets the additional candle-open displacement condition.](docs/images/03-breakout-detection.png)

*Figure 3. Synthetic example of the upward rule. The zone spans [106, 108], the confirmation threshold is 0.7, the interval width is 2, and the first illustrated update satisfying both conditions is 109.0. This is a conceptual example, not a trading recommendation or an empirical finding.*

The rule is related to threshold-based pattern detection, momentum confirmation, and short-term price dynamics. The original prototype tracks candidate levels and price updates but does not explicitly enforce a complete breakout–retest–continuation sequence. A state-based implementation of that sequence is a future research direction.

**Implementation:** [TraderAgent.cs](CandleConsumerModule/TickConsumerModule/TraderAgent.cs).

### Configurable Parameters

| Parameter | Meaning |
| --- | --- |
| VpLowHigh | Price interval width |
| RangeCandlesFoCalcVolume | Historical lookback window used for calculating recurrence |
| RecentCandlesForVolumeSelector | Recent-candle window for selecting candidate zones |
| MinimumRecurrence | Minimum recurrence required to consider a candidate interval |
| ConfirmTrendNum | Price movement confirmation threshold beyond the zone boundary |
| AverageSpread | Configured spread used in relevant reconstructed price-update paths |

Parameter names in this table correspond to the original source code. They can be given more precise research-oriented names, such as PriceLevelRecurrenceProfile instead of VolumeProfiler, during a future refactor.

## Technical Architecture

The prototype uses a modular, multithreaded producer–consumer architecture for receiving, processing, and persisting financial time-series data.

| Component | Responsibility |
| --- | --- |
| Candle and tick producers | Retrieve and prepare market data from provider adapters or historical files |
| Queue managers | Coordinate data transfer between concurrent components using in-memory queues |
| Candle consumer | Process candle data and compute price-level recurrence features |
| Tick consumer and analytical agent | Evaluate price updates against the selected candidate zones |
| Persistence layer | Store candles, recurrence features, instrument settings, tick records, and decision/order records |
| Data adapters | Read market data from CSV files and provider APIs |

The architecture separates ingestion, preprocessing, signal evaluation, and persistence. The published source implements threads and in-memory queues; distributed, multi-container deployment is not claimed as a demonstrated capability.

### Data Sources and Historical Replay

The original prototype includes adapters for OANDA, Twelve Data, and CSV files. It supports historical candle processing and includes paths for reconstructed price updates based on OHLC candles and configured spread assumptions.

Such reconstructed updates are synthetic approximations of intraperiod behavior, not observations of the actual tick-by-tick market sequence. Their provenance should be distinguished from directly observed price updates in any future evaluation.

### Local Simulation

The prototype uses a simulated account to track hypothetical positions after a breakout condition is met. It evaluates exit thresholds against subsequent price updates and saves the outcomes in SQL Server. OANDA provides market data only. The simulation uses the configured initial balance for every data source.

### Relational Data Model

The implementation uses SQL Server and Entity Framework Core for persistence, schema creation, and data analysis.

| Entity | Description |
| --- | --- |
| Candle | OHLC candle data, timestamps, and instrument identifiers |
| VolumeProfiler | Price interval boundaries and historical recurrence features |
| Symbol | Instrument-specific configuration and analytical parameters |
| TickDB | Stored price-update records, including reconstructed data in relevant paths |
| SimulatedPosition | Hypothetical positions, evaluation parameters, and outcomes |

### Database setup

1. Create an empty SQL Server database for the experiment. Run [CreateResearchSchema.sql](Models/CreateResearchSchema.sql) in that database. The script is generated from the EF Core model.
2. Copy [appsettings.example.json](appsettings.example.json) to `appsettings.json` in the working directory. Set the SQL Server connection string and the settings for your data source in the local copy. Populate the Symbol table with active instruments and their research parameters. Set a positive interval width, a lookback period, and the minimum recurrence. SimulationDirection uses 1 for upward, 2 for downward, and 3 for both directions.
3. To reuse market data, run [MoveDataDBsWithSql.sql](Models/MoveDataDBsWithSql.sql) in SQLCMD mode in the empty target database. Set the SourceDatabase variable to the source database on the same server. The script copies candles and stored price updates. Match the target symbol IDs to the source IDs before running the simulation.
4. Use [AnalyzeSimulation.sql](Models/AnalyzeSimulation.sql) for closed positions and [SqlCommands.sql](Models/SqlCommands.sql) for summary counts. The simulation reads open positions from SimulatedPosition, so use a dedicated database for each experiment.

## Technologies

- C#
- .NET 7
- Entity Framework Core
- SQL Server
- LINQ and relational querying
- Multithreaded programming and synchronized in-memory queues
- REST API integration
- CSV data processing

## Research Context

The project is conceptually related to financial time-series analysis, computational support and resistance detection, price-space discretization, rule-based feature engineering, and price-pattern recognition.

It can serve as an exploratory rule-based baseline for future comparative research. The related literature below provides academic context; it is not presented as the original implementation's documented design basis.

## Research Status and Limitations

The current implementation is an exploratory prototype. Reproducible evidence of predictive effectiveness has not yet been established in the published repository. The illustrations in this README use synthetic values solely to explain the methodology.

Important areas for improvement include:

- Correcting the recurrence computation to handle all interval intersection cases.
- Defining time-ordered rolling windows and preventing look-ahead bias, including leakage from unresolved candle ranges.
- Separating observed price updates from synthetic price updates reconstructed from OHLC data.
- Explicitly defining breakout, rejection, retest, and continuation events.
- Adding deterministic experiments, unit tests, documented datasets, and reproducible evaluation metrics.
- Comparing with appropriate naive and statistical baselines using out-of-sample data.

No claim of validated forecasting accuracy, profitability, or empirical superiority is made.

## Future Research Directions

A subsequent research version could expand the prototype into a reproducible experimental framework through:

1. **Offline experimental workflow:** Run feature extraction, label construction, and evaluation on a fixed historical dataset.
2. **Statistical validation:** Evaluate recurrence and breakout hypotheses against appropriate null models, baselines, and confidence intervals.
3. **Temporal validation:** Use chronological train/test splits and walk-forward evaluation, excluding data that would not have been available at prediction time.
4. **Event-based analysis:** Measure bounce, rejection, retest, and directional continuation over predefined horizons.
5. **Sensitivity analysis:** Examine the effects of interval width, lookback length, recurrence thresholds, instruments, and volatility regimes.
6. **Machine learning extensions:** Compare the rule-based approach with feature-based statistical and machine learning models, and explore sequence models such as LSTM and Transformer architectures where justified by the experimental design.

These extensions are proposed future work; machine learning models are not part of the original implementation.

## Exploring the Repository

- Review [Program.cs](Program.cs) for the application entry point and producer–consumer pipeline.
- Review [ProcessAndSaveCandleInfo.cs](CandleConsumerModule/ProcessAndSaveCandleInfo.cs) for discretization and historical recurrence calculations.
- Review [TraderAgent.cs](CandleConsumerModule/TickConsumerModule/TraderAgent.cs) for breakout rules and local simulation.
- Review [PreprocessDataStockContext.cs](Models/PreprocessDataStockContext.cs) and [CreateResearchSchema.sql](Models/CreateResearchSchema.sql) for relational persistence.
- Review [PartnerApi](PartnerApi/) for market data adapters.
- Review [PreprocessDataStocks.csproj](PreprocessDataStocks.csproj) for the software dependencies.

Keep provider credentials and database connection strings private.

## Related Literature

- Lo, A. W., Mamaysky, H., & Wang, J. (2000). Foundations of Technical Analysis: Computational Algorithms, Statistical Inference, and Empirical Implementation. *The Journal of Finance*, 55(4), 1705–1765. [NBER working paper](https://www.nber.org/papers/w7613).
- Osler, C. L. (2000). Support for Resistance: Technical Analysis and Intraday Exchange Rates. *Federal Reserve Bank of New York Economic Policy Review*, 6(2). [Article](https://www.newyorkfed.org/research/epr/00v06n2/0007osle.html).
- Chung, K., & Bellotti, A. (2021). Evidence and Behaviour of Support and Resistance Levels in Financial Time Series. [arXiv:2101.07410](https://arxiv.org/abs/2101.07410).

## Author

**Babak MehrangMarani**

Independent research and software engineering project — original prototype published in 2024.

