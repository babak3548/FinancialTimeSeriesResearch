using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore;

namespace PreprocessDataStocks.Models;

public partial class PreprocessDataStockContext : DbContext
{
    public PreprocessDataStockContext()
    {
    }

    public PreprocessDataStockContext(DbContextOptions<PreprocessDataStockContext> options)
        : base(options)
    {
    }

    public virtual DbSet<Candle> Candle { get; set; }
    public virtual DbSet<VolumeProfiler> VolumeProfiler { get; set; }
    public virtual DbSet<SimulatedPosition> SimulatedPositions { get; set; }
    public virtual DbSet<Symbol> Symbols { get; set; }
    public virtual DbSet<TickDB> TickDBs { get; set; }


    protected override void OnConfiguring(DbContextOptionsBuilder optionsBuilder)
        => optionsBuilder.UseSqlServer(ConfigBot.ConnectionString);

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Candle>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK_Candle");

            entity.Property(e => e.Id).ValueGeneratedOnAdd();
            entity.Property(e => e.Close)
                .HasColumnType("decimal(18, 4)")
                .HasColumnName("close");
                entity.Property(e => e.Datetime)
                .HasColumnType("datetime")
                .HasColumnName("datetime");
            entity.Property(e => e.Low)
                .HasColumnType("decimal(18, 4)")
                .HasColumnName("low");
            entity.Property(e => e.High)
                .HasColumnType("decimal(18, 4)")
                .HasColumnName("high");

            entity.Property(e => e.Open)
                .HasColumnType("decimal(18, 4)")
                .HasColumnName("open");
        });
        modelBuilder.Entity<VolumeProfiler>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK_VolumeProfiler");
            entity.Property(e => e.Id).ValueGeneratedOnAdd();

            entity.ToTable("VolumeProfiler");
        });
        modelBuilder.Entity<SimulatedPosition>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK_SimulatedPosition");
            entity.Property(e => e.Id).ValueGeneratedOnAdd();
            entity.ToTable("SimulatedPosition");
        });
        modelBuilder.Entity<Symbol>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK_Symbol");
            entity.Property(e => e.Id).ValueGeneratedOnAdd();
            entity.ToTable("Symbol");
        });
        modelBuilder.Entity<TickDB>(entity =>
        {
            entity.HasKey(e => e.Id).HasName("PK_TickDB");
            entity.Property(e => e.Id).ValueGeneratedOnAdd();
            entity.ToTable("TickDB");
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
