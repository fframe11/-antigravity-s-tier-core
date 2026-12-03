---
name: asset-management-toolkit
description: Research-grade quantitative asset management, portfolio construction (Markowitz, Black-Litterman, HRP, ERC), covariance estimation & spectral denoising, CPPI/GOPI portfolio insurance, Merton jump diffusion & heavy-tail simulation, and backtesting.
---

# AssetManagementToolkit (AMT) Skill

Research-grade quantitative Python primitives for institutional portfolio management, systematic risk modeling, portfolio insurance, and scenario simulation.

## 🎯 Purpose & Scope

The `asset_management_toolkit` (AMT) package provides modular, rigorously tested, labelled Python APIs for quantitative finance. It replaces ad-hoc or unverified portfolio scripts with mathematical rigor:
- **Zero Mock / Unbiased Estimation**: Strict separation of estimation samples and out-of-sample evaluation periods to prevent look-ahead bias.
- **Labelled Preservation**: Enforces pandas `Index` and `MultiIndex` preservation across all matrix operations and portfolio weights.
- **Heavy-Tail Awareness**: Explicit modeling of jump hazards, non-Gaussian returns (Merton Jump Diffusion, Variance Gamma, $\alpha$-stable), and empirical CPPI gap risk.
- **Convex & Hierarchical Optimization**: Supports classical Markowitz Mean-Variance, Black-Litterman Bayesian blending, Equal Risk Contribution (ERC), and Hierarchical Risk Parity (HRP/HERC) using graph-theoretic tree clustering.

---

## 📦 Installed Package & Environment

- **Package Name**: `asset-management-toolkit` (`0.9.0`)
- **Import Root**: `import asset_management_toolkit as amt`
- **Source Code**: `c:\bot\tools\AssetManagementToolkit`
- **Dependencies**: `numpy>=1.24`, `pandas>=2.0`, `scipy>=1.10`, `dash>=2.17`, `plotly>=5.20`, `statsmodels>=0.14`, `scikit-learn>=1.3`
- **Test Suite**: 314 tests passing (`pytest tools/AssetManagementToolkit/tests`)

---

## 🏛️ Architecture & Module Map

| Module | Core Functional Scope | Key APIs / Entrypoints |
|---|---|---|
| `amt.analytics` | Risk & return metrics, drawdown tracking, style analysis | `risk_return_stats`, `drawdown_path`, `drawdown_episodes`, `value_at_risk`, `conditional_value_at_risk`, `factor_regression`, `returns_based_style_analysis` |
| `amt.estimation` | Robust covariance & spectral denoising | `sample_covariance`, `ewma_covariance`, `constant_correlation_covariance`, `shrink_covariance`, `spectral_denoised_covariance`, `apply_psd_policy` |
| `amt.portfolio` | Portfolio construction & risk budgeting | `global_minimum_variance`, `maximum_sharpe_ratio`, `efficient_frontier`, `black_litterman_posterior`, `equal_risk_contribution_weights`, `hrp_weights`, `herc_weights`, `risk_contributions` |
| `amt.allocation` | Dynamic asset allocation & portfolio insurance | `run_fixed_maturity_cppi`, `run_open_ended_cppi`, `run_tipp`, `run_growth_optimal_cppi`, `analyze_cppi_gap_risk`, `growth_optimal_multiplier` |
| `amt.simulation` | Heavy-tail paths & calibration | `simulate_gbm_returns`, `simulate_merton_jump_returns`, `simulate_variance_gamma_returns`, `simulate_stable_returns`, `calibrate_merton_jump`, `calibrate_variance_gamma` |
| `amt.stress` | Scenario & historical stress testing | `stress_test_portfolio`, `stress_test_portfolio_paths`, `historical_stress_scenarios` |
| `amt.backtesting` | Rebalancing engine with costs | `run_weight_backtest`, `BacktestResult` |
| `amt.time_series` | Leakage-free time series forecasting | `chronological_train_test_split`, `rolling_origin_splits`, `decompose_time_series`, `exponential_smoothing_forecast`, `sarima_forecast` |
| `amt.market_regime_classification` | Regime transitions & stats | `regime_episodes`, `regime_transition_matrix`, `regime_return_stats` |
| `amt.graphical_analysis` & `dashboard` | Sparse network clustering & UI | `graphical_analysis`, `create_graphical_analysis_dashboard` |

---

## 🚀 Quantitative Recipes

### 1. Risk & Return Analytics
```python
import pandas as pd
from asset_management_toolkit.analytics import (
    annualized_return,
    annualized_volatility,
    drawdown_path,
    risk_return_stats,
    sortino_ratio,
    value_at_risk,
)

# Daily return series (decimal format: 0.01 = 1%)
returns = pd.Series([0.012, -0.018, 0.005, 0.021, -0.004], index=pd.date_range("2026-01-01", periods=5, freq="B"))

# Comprehensive risk/return report
report = risk_return_stats(
    returns,
    risk_free_rate=0.03,
    periods_per_year=252,
)
print(report)

# Tail Risk & Drawdown
var_95 = report["historical_var"].iloc[0]
cvar_95 = report["historical_cvar"].iloc[0]
sortino = report["sortino_ratio"].iloc[0]
dd_series = drawdown_path(returns)
```

### 2. Robust Covariance Estimation & Spectral Denoising
Sample covariance often suffers from high estimation noise in empirical finance (Marchenko-Pastur bulk). Use Ledoit-Wolf shrinkage or random matrix spectral clipping:
```python
import pandas as pd
from asset_management_toolkit.estimation import (
    shrink_covariance,
    spectral_denoised_covariance,
    ewma_covariance,
)

returns_df = pd.DataFrame(...) # (T observations x N assets)

# 1. Ledoit-Wolf constant-correlation shrinkage
cov_shrunk = shrink_covariance(returns_df, method="constant_correlation")

# 2. Spectral denoising (Marchenko-Pastur eigenvalue thresholding)
cov_denoised = spectral_denoised_covariance(
    returns_df,
    q=len(returns_df) / len(returns_df.columns), # T / N ratio
    detone=False,
)
```

### 3. Institutional Portfolio Construction
#### A. Hierarchical Risk Parity (HRP & HERC)
Eliminates matrix inversion instability ($O(N^3)$ condition number failures) via single/average linkage hierarchical tree decomposition:
```python
from asset_management_toolkit.portfolio import (
    herc_weights,
    hrp_weights,
    risk_contributions,
)

# Graph-theoretic clustering allocation
weights_hrp = hrp_weights(cov_denoised, linkage_method="single")
weights_herc = herc_weights(cov_denoised, linkage_method="average")

# Risk contribution per asset
rc = risk_contributions(weights_hrp, cov_denoised)
```

#### B. Equal Risk Contribution (ERC / Risk Parity)
Solves for weights $w$ such that every asset contributes equally to total portfolio risk:
$$w_i (\Sigma w)_i = \frac{1}{N} w^T \Sigma w$$
```python
from asset_management_toolkit.portfolio import equal_risk_contribution_weights

erc_weights = equal_risk_contribution_weights(cov_denoised)
```

#### C. Black-Litterman Posterior Distribution
Combines market equilibrium priors with investor subjective views:
```python
import pandas as pd
from asset_management_toolkit.portfolio import (
    black_litterman_posterior,
    implied_equilibrium_returns,
)

# Reverse-engineer implied returns from benchmark market-cap weights
market_caps = pd.Series({"AAPL": 0.4, "MSFT": 0.35, "NVDA": 0.25})
implied_pi = implied_equilibrium_returns(
    market_weights=market_caps,
    covariance=cov_denoised,
    risk_aversion=2.5,
)

# Investor View: NVDA will outperform AAPL by 3% (annualized)
P = pd.DataFrame([[ -1.0, 0.0, 1.0 ]], columns=["AAPL", "MSFT", "NVDA"])
Q = pd.Series([0.03])
omega = pd.DataFrame([[0.0005]]) # View uncertainty matrix

bl_res = black_litterman_posterior(
    prior_returns=implied_pi,
    prior_covariance=cov_denoised,
    pick_matrix=P,
    view_returns=Q,
    view_covariance=omega,
    tau=0.05,
)
bl_expected_returns = bl_res.expected_returns
bl_cov = bl_res.covariance
```

### 4. Merton Jump Diffusion & Tail Risk Simulation
Simulates assets subject to discontinuous price drops (e.g. flash crashes, geopolitics, Gold gap risk):
$$dS_t = (\mu - \lambda \kappa) S_t dt + \sigma S_t dW_t + (e^J - 1) S_t dN_t$$
```python
from asset_management_toolkit.simulation import (
    calibrate_merton_jump,
    simulate_merton_jump_returns,
    terminal_wealth_stats,
)

# Simulate 2,000 scenario paths across 3 years with 1.2 jumps/year
jump_scenarios = simulate_merton_jump_returns(
    n_years=3,
    n_scenarios=2000,
    expected_return=0.08,
    volatility=0.16,
    jump_intensity=1.2,
    jump_mean=-0.10,     # Average -10% drop on jump event
    jump_volatility=0.18,
    periods_per_year=252,
    seed=42,
)

# Evaluate wealth terminal preservation
stats = terminal_wealth_stats(jump_scenarios, initial_wealth=100.0, floor_wealth=80.0)
print(stats)
```

### 5. Portfolio Insurance: CPPI, TIPP & Growth-Optimal (GOPI)
Dynamic allocation protecting capital against market drawdown while participating in upside:
```python
from asset_management_toolkit.allocation import (
    analyze_cppi_gap_risk,
    run_fixed_maturity_cppi,
    run_tipp,
)

# CPPI with Floor = 85% of initial wealth, Multiplier = 4
cppi_sim = run_fixed_maturity_cppi(
    jump_scenarios,
    multiplier=4.0,
    guarantee_fraction=0.85,
    initial_wealth=100.0,
    risk_free_rate=0.03,
    periods_per_year=252,
)

# Diagnose discrete jump gap-risk (floor breach probability)
gap_report = analyze_cppi_gap_risk(cppi_sim, confidence_level=0.99)
print("Floor Hit Fraction:", gap_report.statistics["floor_hit_fraction"])
print("Max Floor Shortfall:", gap_report.statistics["max_floor_shortfall"])
```

### 6. Out-of-Sample Weight Rebalancing Backtest
Simulates real execution drift, turnover, and basis point friction:
```python
import pandas as pd
from asset_management_toolkit.backtesting import run_weight_backtest

# Historical asset returns (T x N) and rebalance target weights (T x N)
asset_returns = ...
target_weights = ...

backtest = run_weight_backtest(
    returns=asset_returns,
    target_weights=target_weights,
    initial_wealth=1_000_000.0,
    rebalance_frequency="ME", # Monthly rebalancing
    transaction_cost_bps=10.0, # 10 bps linear friction
)

print(backtest.summary_statistics)
print("Net NAV curve:", backtest.net_wealth_path)
```

---

## 🛡️ Quantitative Guardrails & Contracts

1. **Decimal Returns Invariant**: All returns passed to AMT must be simple decimal returns (`0.015` = 1.5%). Any values $< -1.0$ or $> 100.0$ are flagged as invalid inputs.
2. **Explicit Annualization**: Never hardcode 252 or 12. Always explicitly specify `periods_per_year` (`252` for daily, `52` for weekly, `12` for monthly).
3. **No In-Sample Look-Ahead Bias**: Parameter calibration (`calibrate_merton_jump`, `shrink_covariance`) must strictly execute on historical rolling windows ($t \le T_0$) prior to calculating out-of-sample allocations.
4. **Reproducibility Contract**: Always supply explicit random seeds (`seed=42`) for Monte Carlo simulations to ensure repeatable risk audit trails.
5. **Zero Mock Invariant**: In live trading systems or signal engines, feed authentic price feeds and covariance matrices, never fabricated dummy series.
