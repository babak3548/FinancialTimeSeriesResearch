using PreprocessDataStocks.CandleConsumerModule.TickConsumerModule;
using System;
using System.ComponentModel.DataAnnotations.Schema;


namespace PreprocessDataStocks.Models
{
    [Table("SimulatedPosition")]
    public partial class SimulatedPosition
    {
        public int Id { get; set; }
        public int VolumeProfilerId { get; set; }
        [Column(TypeName = "decimal(14,6)")]
        public decimal OpenTickPrice { get; set; }
        public DateTime OpenTickDateTime { get; set; }
        public DateTime CloseTickDatetime { get; set; }
        public DateTime RecordedAtUtc { get; set; }
        public int? LastBarsRepetion { get; set; }
        public int CounterCandelDiff { get; set; }
        public OrderTypes Direction { get; set; }
        [Column(TypeName = "decimal(14,6)")]
        public decimal TakeProfit { get; set; }
        [Column(TypeName = "decimal(14,6)")]
        public decimal StopLoss { get; set; }
        public VolumeProfiler VolumeProfiler { get; set; } = null!;
        [Column(TypeName = "decimal(14,6)")]
        public decimal VPlow_high { get; set; }

        public decimal PeriodTickMin { get; set; }
        [Column(TypeName = "decimal(18,6)")]
        public decimal LotSize { get; set; }
        [Column(TypeName = "decimal(18,2)")]
        public decimal ReservedMargin { get; set; }
        [Column(TypeName = "decimal(18,2)")]
        public decimal AccountMargin { get; set; }
        public ReasonCloseOrders ExitReason { get; set; }
        public string History { get; set; } = string.Empty;
        public OrderStatus Status { get; set; }
        public int SymbolId { get; set; }
        [Column(TypeName = "decimal(14,6)")]
        public decimal CloseTickPrice { get; set; }
        [Column(TypeName = "decimal(18,3)")]
        public decimal Revenue { get; set; }
        [Column(TypeName = "decimal(18,2)")]
        public decimal LastTotalBalance { get; set; }
    }
}
