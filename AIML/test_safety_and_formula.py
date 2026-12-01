import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT))

from mandi_intelligence.ml_arbitrage.arbitrage_engine import ArbitrageEngine


def test_arbitrage_formula_removes_transport_storage_and_perishability():
    engine = ArbitrageEngine()
    result = engine.calculate_net_profit(
        price_per_kg=20.0,
        quantity_kg=1000.0,
        distance_km=10.0,
        days_stored=2,
        crop_perishability_factor=0.03,
        traffic_congestion=0.5,
    )

    assert result["gross_revenue"] == 20000.0
    assert result["transport_cost"] == 50.0
    assert result["storage_cost"] == 100.0
    assert result["perishability_cost"] == 1200.0
    assert result["traffic_cost"] == 150.0
    assert result["net_profit"] == 18500.0


def test_cotton_is_supported_with_low_perishability():
    engine = ArbitrageEngine()
    assert engine.perishability_factors["Cotton"] == 0.006
