# Incorporating Bounded Rationality into Electric Vehicle Highway Charging Decisions: A Bayesian Game Analysis

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![MATLAB R2020+](https://img.shields.io/badge/MATLAB-R2020+-orange.svg)](https://www.mathworks.com/products/matlab.html)
[![IEEE IoT-J](https://img.shields.io/badge/IEEE-IoT--J-blue.svg)](https://ieeexplore.ieee.org/abstract/document/10843718/)
[![DOI](https://img.shields.io/badge/DOI-10.1109%2FJIOT.2025.3530449-blue)](https://doi.org/10.1109/JIOT.2025.3530449)

> **Paper**: Huanyu Yan and Xiaoying Tang, "Incorporating Bounded Rationality into Electric Vehicle Highway Charging Decisions: A Bayesian Game Analysis," *IEEE Internet of Things Journal*, 2025.
>
> **Paper Link**: <https://ieeexplore.ieee.org/abstract/document/10843718/>
>
> **DOI**: <https://doi.org/10.1109/JIOT.2025.3530449>
>
> **arXiv** (open-access version): <https://arxiv.org/abs/2608.16132>
>
> **Earlier Version**: Huanyu Yan and Xiaoying Tang, "Incorporating Range Anxiety into Electric Vehicle Highway Charging Decisions: A Bayesian Game Analysis," *Proc. 14th ACM International Conference on Future Energy Systems (e-Energy)*, 2023. DOI: [10.1145/3575813.3595195](https://doi.org/10.1145/3575813.3595195)
>
> **Authors**: Huanyu Yan (huanyuyan@link.cuhk.edu.cn), Xiaoying Tang (tangxiaoying@cuhk.edu.cn)
>
> **Affiliation**: School of Science and Engineering, The Chinese University of Hong Kong, Shenzhen

**TL;DR** — How do range-anxious EV drivers decide where to charge on a highway? We model the decision as a Bayesian game with private state of charge, prove a unique Bayesian Nash Equilibrium, and solve it by binary search. Calibrated on England A1/A2 traffic and Singapore electricity prices, high risk aversion raises the charging threshold from 33.3% to 45.7% SoC and can quadruple queue lengths.

---

## Background: The Highway Charging Dilemma

Imagine you are driving an electric vehicle on a highway. Your battery is
at 40% — enough to reach the next charging station, but with some anxiety.
Do you stop and charge now, risking a long queue? Or do you keep driving,
hoping you make it to the next station?

This is not just a single driver's problem. **Every EV on the highway faces
this decision simultaneously**, and their choices affect each other: if
everyone charges at the same station, the queue grows longer, which in turn
changes the optimal decision for others. This creates a **strategic
interaction** — a game.

### Our Approach: Prospect Theory + Bayesian Game

We model this using two key ideas:

1. **Prospect Theory (Bounded Rationality)**: Drivers don't behave
   perfectly rationally. Due to *range anxiety*, they tend to charge more
   conservatively than theoretically necessary. We capture this with a
   prospect-theory-based anxiety model.

2. **Bayesian Game**: Each driver knows their own state-of-charge (SoC)
   but not others'. This is *private information*. The Bayesian game
   framework naturally models this incomplete-information setting.

We prove the existence and uniqueness of the **Bayesian Nash Equilibrium
(BNE)** and design efficient algorithms to solve it.

### Real-World Data

Traffic arrival data is calibrated from **England A1 and A2 highways**
(January 2023, MIDAS dataset). Electricity prices use **Singapore USEP/VCRP**
data (July 2024). EVs are assumed to be 2% of total traffic.

<div align="center">

<img src="figures/system.jpg" width="850">

**Fig. 1** - System overview: EV owners make charging decisions at each CS based on road network information and behavior analysis of other vehicles.

</div>

---

## Table of Contents

- [Overview](#overview)
- [中文摘要](#中文摘要)
- [Key Contributions](#key-contributions)
- [Method Summary](#method-summary)
- [Repository Structure](#repository-structure)
- [Installation](#installation)
- [Quick Start](#quick-start)
- [File Index](#file-index)
- [Key Parameters](#key-parameters)
- [Mathematical Model](#mathematical-model)
- [Key Findings](#key-findings)
- [Citation](#citation)
- [License](#license)
- [Contact](#contact)
- [AI-Readable Metadata](#ai-readable-metadata)

---

## Overview

This repository contains the MATLAB source code for the paper *"Incorporating Bounded Rationality into Electric Vehicle Highway Charging Decisions: A Bayesian Game Analysis"*. The paper studies how EV drivers make charging decisions on highways when they exhibit **bounded rationality** (specifically, range anxiety), and how these individual decisions collectively impact the highway charging network.

The core problem:
- **Each EV driver** decides whether to charge at the current station or skip it, balancing **charging fees**, **queuing time**, and **range anxiety**.
- **Each driver's SoC is private information** — others don't know it, but they know its distribution.
- **Drivers' decisions are interdependent** — more charging EVs means longer queues, which affects everyone's cost.

We model this as a **Bayesian game** and solve for the **Bayesian Nash Equilibrium (BNE)**, proving its existence and uniqueness under two practical information scenarios.

## 中文摘要

本文《Incorporating Bounded Rationality into Electric Vehicle Highway Charging Decisions: A Bayesian Game Analysis》（IEEE IoT-J 2025，DOI: 10.1109/JIOT.2025.3530449）研究电动汽车驾驶员在高速公路上的充电决策问题。驾驶员具有有限理性（里程焦虑），且电池荷电状态（SoC）为私人信息。我们将该问题建模为贝叶斯博弈，证明贝叶斯纳什均衡（BNE）在两种信息情形下的存在性与唯一性，并基于唯一性设计二分搜索算法。使用英国 A1/A2 高速公路真实交通数据和新加坡电价数据的仿真表明：高风险厌恶使充电决策阈值从 33.3% 提高到 45.7%，排队长度最高可增至 4 倍；所提方法将电动汽车累计成本降至 NRA 方法的 56%、Residual 方法的 77%。

**关键词**：电动汽车、高速公路充电、有限理性、里程焦虑、贝叶斯博弈、贝叶斯纳什均衡、前景理论、充电站运营。

---

## Key Contributions

Main contributions of this paper on bounded-rationality highway charging (IEEE IoT-J 2025):

1. **Novel bounded rationality framework**: A prospect-theory-based range anxiety model that captures drivers' tendency to reserve more energy than theoretically necessary, with two thresholds (safe SoC and danger SoC) and a convex anxiety function.

2. **Bayesian game formulation**: Models the highway charging decision as a non-cooperative Bayesian game where SoC is private information. Drivers minimize expected costs including range anxiety, charging fees, and queuing time.

3. **Existence and uniqueness proofs**: Rigorously proves that the BNE exists and is unique under two scenarios — (a) without destination distribution knowledge (self-referencing) and (b) with destination distribution knowledge. Efficient binary-search algorithms are designed based on the uniqueness property.

4. **Comprehensive simulation with real data**: Validates the model using real highway traffic data (England A1/A2) and real electricity prices (Singapore USEP). Demonstrates significant impacts of risk aversion on charging demand, queuing, and network departure rates.

5. **Charging station cost optimization**: Shows that accurate charging behavior prediction using the proposed method reduces CS energy procurement costs compared to benchmark methods.

---

## Method Summary

Model setup used in this paper on bounded-rationality highway charging (IEEE IoT-J 2025):

### System Model

A highway network with multiple charging stations (CSs). The 24-hour day is divided into 15-minute intervals. At each interval, a segment of EVs arrives at a CS. Each EV driver decides whether to charge based on:
- **State of Charge (SoC)**: Private information, known only to the driver.
- **Distance to next CS**: Determines the range anxiety thresholds.
- **Queuing time**: Depends on how many other EVs decide to charge.
- **Charging price**: Set by the CS operator.

### Range Anxiety Model (Prospect Theory)

Two thresholds based on the framing effect of prospect theory:

| Threshold | Definition | Formula |
|-----------|-----------|---------|
| `SoC_s` (safe) | SoC above which the driver feels safe | `SoC_s = d / d_s` (capped at 1) |
| `SoC_d` (danger) | SoC below which arrival is impossible | `SoC_d = d / d_0` (capped at 1) |

Anxiety cost function:

```
A(SoC) = 0,                                    if SoC >= SoC_s
A(SoC) = lambda * (SoC_s - SoC)^alpha,         if SoC_d <= SoC <= SoC_s
A(SoC) = infinity,                              if SoC < SoC_d
```

where `lambda` (loss aversion) and `alpha` (convexity) are prospect theory parameters.

### EV Driver Utility

```
Pi(x=1) = -V * (SoC_t - SoC) * P - mu_q * t     (charge)
Pi(x=0) = -mu_a * A(SoC)                         (not charge)
```

### Two Information Scenarios

| Scenario | Setting | Key Assumption | Algorithm |
|----------|---------|---------------|-----------|
| Setting 1 | Without destination distribution | Self-referencing: drivers assume others have similar parameters | Algorithm 1 (binary search per EV) |
| Setting 2 | With destination distribution | Drivers know the proportion of EVs going to each destination | Algorithm 2 (coupled binary search) |

### Benchmark Methods

| Method | Description | `method` ID |
|--------|-------------|:-----------:|
| **g-CPT (proposed, no flow info)** | Proposed game-theoretic CPT model without destination distribution | 0 |
| **g-CPT (proposed, with flow info)** | Proposed model with destination distribution knowledge | -1 |
| **Residual** | Charge when SoC < theoretical_need + 5% residual | 1 |
| **o-CPT** | Original CPT model (single-EV, no game interaction) | 2 |
| **NRA** | No Range Anxiety — perfectly rational, charge only at SoC_d | 3 |

### Simulation Network

A 5-station highway network with 2 entrances and 2 exits:

```
Entrance 1 --> CS1 --> CS4 (200km) --> Exit 1
                     \-> CS5 (235km) --> Exit 2
Entrance 2 --> CS2 --> CS3 (95km)  --> CS4 (145km) --> Exit 1
                     \-> CS5 (160km)                --> Exit 2
```

---

## Repository Structure

Project layout of the MATLAB implementation for this paper:

```
codes/
├── README.md                              # This file
├── LICENSE                                # MIT License
│
├── global_init.m                          # Global parameter initialization
├── EV.m                                   # EV (Electric Vehicle) class
├── highway_charging_station.m             # Charging station class
│
├── cal_anxiety.m                          # Range anxiety cost calculation
├── cal_charging_cost.m                    # Charging fee calculation
├── cal_charging_price.m                   # Charging price (used by knowledgeable solver)
├── cal_queuing_cost.m                     # Queuing/congestion cost calculation
├── cal_EV_cost.m                          # Total EV cost aggregation
├── cal_prob_EV_charge.m                   # Probability that other EVs charge
├── cal_soc_hat.m                          # Decision point solver (Setting 1)
├── cal_soc_hat_traffic.m                  # Decision point solver (Setting 2)
├── cal_soc_hat_o_CPT.m                    # Decision point solver (o-CPT baseline)
│
├── solve_decision_points.m                # Generic BNE solver wrapper
├── solve_decision_points_normal.m         # BNE solver: proposed method (method=0)
├── solve_decision_points_traffic.m        # BNE solver: with traffic info (method=-1)
├── solve_decision_points_residual.m       # Solver: residual baseline (method=1)
├── solve_decision_points_o_CPT.m          # Solver: o-CPT baseline (method=2)
├── solve_decision_points_nra.m            # Solver: no range anxiety baseline (method=3)
├── solve_decision_points_knowledgeable.m  # Solver: knowledgeable driver extension
│
├── sim_one_station.m                      # Single-station simulation engine
├── sim_mul_stations.m                     # Multi-station network simulation engine
│
├── draw_decision_point.m                  # Fig: decision point vs. risk aversion lambda
├── draw_utility.m                         # Fig: cost vs. SoC curves (3 methods)
├── draw_one_station.m                     # Fig: single-station queuing/demand/time
├── draw_multi_stations.m                  # Fig: multi-station network results
├── draw_NE_effective.m                    # Fig: BNE effectiveness verification
├── draw_cum_EV_cost.m                     # Fig: cumulative EV cost (5 methods)
├── draw_cs_cost.m                         # Fig: CS energy procurement cost
├── draw_arrival.m                         # Fig: traffic arrival boxplot
├── draw_alpha.m                           # Fig: anxiety exponent illustration
├── draw_xian_chengdu.m                    # Fig: Xi'an-Chengdu highway case (exploratory)
│
├── get_non_zero_element.m                 # Utility: count active EVs in array
├── hatchfill2.m                           # Third-party: hatched bar charts
├── legendflex.m                           # Third-party: flexible legends
├── getpos.m                               # Third-party: graphics positioning (for legendflex)
└── test.m                                 # Scratch/test file
```

### Data Files

Data files are located in `../data/`:

| File | Description | Used By |
|------|-------------|---------|
| `MIDAS Site - 10285 at A1 northbound...` | England A1 highway traffic counts (Jan 2023) | `global_init.m` (hardcoded), `draw_arrival.m` |
| `MIDAS Site - 1043 at A2 westbound...` | England A2 highway traffic counts (Jan 2023) | `global_init.m` (hardcoded) |
| `USEP_15Jul2024.csv` | Singapore Uniform Energy Price (Jul 2024) | `global_init.m` (hardcoded as `Pe`) |
| `VCRP_08Jul2024.csv` | Singapore Vesting Contract Reserve Price | Reference |

> **Note**: Traffic arrival rates and electricity prices are **hardcoded** in `global_init.m` for reproducibility. The raw CSV/Excel data files are provided for reference and traceability.

---

## Installation

### Prerequisites

- **MATLAB R2020a** or later (tested on R2023b)
- **Optimization Toolbox** (for `linprog` in `draw_cs_cost.m`)
- No additional MATLAB packages required

### Setup

1. Clone or download this repository.
2. Open MATLAB and navigate to the `codes/` directory.
3. **Important**: Update the `path` variable in `global_init.m` to match your local project root:

```matlab
% In global_init.m, line 10:
path = 'C:\your\path\to\Journal_v1.3 IOTJ';
```

4. The `data/` folder should be one level up (i.e., `../data/` relative to `codes/`).

---

## Quick Start

### Run a single experiment

```matlab
% In MATLAB Command Window:
global_init;

% Example 1: Plot charging decision points vs. risk aversion (lambda)
draw_decision_point;

% Example 2: Simulate single station and plot queuing/demand/time
draw_one_station;

% Example 3: Simulate full 5-station network
draw_multi_stations;

% Example 4: Compare cumulative EV cost across 5 methods
draw_cum_EV_cost;

% Example 5: Compare CS energy procurement cost
draw_cs_cost;

% Example 6: Verify BNE effectiveness
draw_NE_effective;
```

### Minimal usage in code

```matlab
global_init;

% --- Single-station simulation with proposed method ---
EVs = [EV(80, 0.3, 1.5, 2.0, 600, 400, 3, 6)];  % Create an EV
CS = highway_charging_station(4, 80, 2.3);        % 4 piles, 80kW, 2.3 CNY/kWh

% Solve BNE decision points (Setting 1: without destination info)
[soc_hat, CS] = solve_decision_points_normal(EVs, CS);

% --- Simulate 24 hours with real traffic data ---
% draw_one_station.m shows the full setup with A1 traffic data
```

### Generate all figures

Each `draw_*.m` script is a standalone entry point. Run them individually:

```matlab
global_init;
draw_decision_point;    % Decision point vs. lambda
draw_utility;           % Cost curves
draw_one_station;       % Single station results
draw_multi_stations;    % Network results
draw_NE_effective;      % BNE verification
draw_cum_EV_cost;       % Cost comparison
draw_cs_cost;           % CS cost comparison
draw_arrival;           % Traffic data visualization
```

Set `save_flag = 1` in `global_init.m` to save figures as `.jpg` and `.fig` files to the `figures/` directory.

---

## File Index

### Configuration

| File | Description | Key Globals |
|------|-------------|-------------|
| `global_init.m` | Initializes all global parameters | `P` (price), `V_list` (battery options), `eta` (charging power), `mu_q` (queuing cost coef), `mu_a` (anxiety cost coef), `lambda` (loss aversion), `alpha` (anxiety exponent), `Ed_0`/`Ed_s` (driving ranges), `arrival_rate_A1`/`A2` (traffic), `Pe` (electricity price), `dis_matrix` (network distances) |

### Classes

| File | Class | Description |
|------|-------|-------------|
| `EV.m` | `EV` | Electric Vehicle with battery capacity, SoC, risk parameters, driving range, entrance/destination. Method: `get_charging_amount()`, `is_empty_EV()`. |
| `highway_charging_station.m` | `highway_charging_station` | Charging station with piles, queue, and energy storage. Methods: `get_queuing_time()`, `add_new_queuing_EVs()`, `past_time()` (advance simulation). |

### Core Calculation Modules

| File | Function Signature | Description |
|------|-------------------|-------------|
| `cal_anxiety.m` | `[anxiety] = cal_anxiety(soc_i, ev)` | Range anxiety cost based on prospect theory framing effect |
| `cal_charging_cost.m` | `[cost] = cal_charging_cost(soc_i, ev, cs)` | Charging fee = V * (SoC_t - SoC) * P |
| `cal_queuing_cost.m` | `[cost] = cal_queuing_cost(N, soc_hat, ev, cs, E_cx)` | Queuing cost based on expected number of charging EVs |
| `cal_EV_cost.m` | `cost = cal_EV_cost(EV, CS, chargeFlag, ...)` | Total EV cost (anxiety + charging + queuing) |
| `cal_prob_EV_charge.m` | `[prob] = cal_prob_EV_charge(soc_hat)` | Probability other EVs charge, via integrating f(SoC) |
| `cal_soc_hat.m` | `[soc_hat] = cal_soc_hat(N, ev, cs)` | **Core**: BNE decision point via binary search (Setting 1) |
| `cal_soc_hat_traffic.m` | `[h_value, ECN] = cal_soc_hat_traffic(N, EV, CS, ...)` | BNE decision point with destination distribution (Setting 2) |
| `cal_soc_hat_o_CPT.m` | `soc_hat = cal_soc_hat_o_CPT(N, target_EV, CS)` | Decision point for o-CPT baseline (with probability weighting) |

### Decision Point Solvers

| File | Method ID | Description |
|------|:---------:|-------------|
| `solve_decision_points_normal.m` | 0 | **Proposed g-CPT** (without flow info) — binary search per EV |
| `solve_decision_points_traffic.m` | -1 | **Proposed g-CPT** (with flow info) — coupled binary search |
| `solve_decision_points_residual.m` | 1 | **Residual** baseline — charge at SoC_d + 5% |
| `solve_decision_points_o_CPT.m` | 2 | **o-CPT** baseline — single-EV prospect theory |
| `solve_decision_points_nra.m` | 3 | **NRA** baseline — charge at SoC_d (perfectly rational) |
| `solve_decision_points_knowledgeable.m` | — | Extension: knowledgeable driver with perturbed estimates |

### Simulation Engines

| File | Signature | Description |
|------|-----------|-------------|
| `sim_one_station.m` | `[EV_out, soc_hat, ...] = sim_one_station(EVs, CS, method)` | Simulates one CS over 24h (96 time slots). Runs selected method, calculates true costs, advances queue. |
| `sim_mul_stations.m` | `[EV_out_up, EV_out_down, ...] = sim_mul_stations(EV_flow_up, EV_flow_down, CSs, method)` | Simulates 5-station highway network. Routes EVs through the network using `dis_matrix`. |

### Visualization Scripts

| File | Generates | Paper Figure |
|------|-----------|:------------:|
| `draw_decision_point.m` | Decision point vs. lambda (area plots) | Fig. 7 |
| `draw_utility.m` | Cost vs. SoC curves (3 methods) | Fig. 6 |
| `draw_one_station.m` | Single-station queuing/demand/time (3 lambda levels) | — |
| `draw_multi_stations.m` | Per-CS queuing/demand/time + departure rates | Figs. 8-11 |
| `draw_NE_effective.m` | BNE effectiveness (hatched bar charts) | Fig. 12 |
| `draw_cum_EV_cost.m` | Cumulative EV cost (5 methods, 24h) | Fig. 5 |
| `draw_cs_cost.m` | CS energy procurement cost (hatched bars) | Fig. 13 |
| `draw_arrival.m` | Traffic arrival boxplot (Jan 2023) | Fig. 4 |
| `draw_alpha.m` | Anxiety exponent illustration | Fig. 3(b) |

### Third-Party Utilities

| File | Author | Purpose |
|------|--------|---------|
| `hatchfill2.m` | Takeshi Ikuma (2015-2018) | Hatching/speckling patterns for bar/patch objects |
| `legendflex.m` | Kelly Kearney (2011-2014) | Flexible legend with grid layout and positioning |
| `getpos.m` | Jerome Briot (2007) | Graphics object position utility (used by `legendflex`) |

---

## Key Parameters

Calibrated parameters for the bounded-rationality highway charging model in this paper:

All monetary values are in **CNY** (Chinese Yuan). Distance in **km**. Time in **hours** (simulation steps in 15-minute intervals).

### Default Parameters (from `global_init.m` and paper Table 1)

| Parameter | Symbol | Value | Unit | Description |
|-----------|--------|-------|------|-------------|
| Charging price | `P` | 2.3 / 2.5 | CNY/kWh | CS 1-3 / CS 4-5 |
| Charging power | `eta` | 80 | kW | Per-pile charging power |
| Battery capacities | `V_list` | [40, 60, 80, 100] | kWh | Random selection |
| Loss aversion | `lambda` | 1.5 | - | Prospect theory parameter |
| Anxiety exponent | `alpha` | 2.0 | - | Convexity of anxiety function |
| Max driving range | `Ed_0` | N(600, 50) | km | Theoretical max range on full charge |
| Safe driving range | `Ed_s` | N(400, 50) | km | Safe range on full charge |
| Queuing cost coef | `mu_q` | 30 | CNY/hour | Value of queuing time |
| Anxiety cost coef | `mu_a` | 3000 | CNY | Cost of vehicle breakdown |
| Target SoC | `SoC_t` | 100% | - | Target charge level |
| SoC distribution | `f(SoC)` | U(20%, 100%) | - | Arrival SoC distribution |
| EV penetration | `EV_rate` | 2% | - | EVs as fraction of total traffic |
| Time step | - | 0.25 | hours | 15-minute intervals |
| Sim duration | - | 24 | hours | 96 time slots |
| Storage capacity | `E_max` | 7 | MWh | CS energy storage max |
| Max procurement | `X_max` | 4 | MW | Max grid procurement power |
| Electricity price | `Pe` | USEP data | CNY/kWh | Singapore electricity price (Jul 2024) |

### Network Distances (`dis_matrix`)

| From | To | Distance (km) |
|------|----|:---:|
| Entrance 1 | CS 1 | 45 |
| Entrance 2 | CS 2 | 53 |
| CS 1 | CS 4 | 200 |
| CS 1 | CS 5 | 235 |
| CS 2 | CS 3 | 95 |
| CS 2 | CS 5 | 160 |
| CS 3 | CS 4 | 145 |
| CS 4 | Exit 1 | 155 |
| CS 5 | Exit 2 | 150 |

---

## Mathematical Model

Equations behind the Bayesian Nash Equilibrium and range anxiety model in this paper:

### Range Anxiety (Prospect Theory)

Given distance `d` to the next CS, two SoC thresholds are defined:

```
SoC_s = d / d_s    (safe threshold, capped at 1)
SoC_d = d / d_0    (danger threshold, capped at 1)
```

Anxiety function:

```
A(SoC) = 0,                                    if SoC >= SoC_s
A(SoC) = lambda * (SoC_s - SoC)^alpha,         if SoC_d <= SoC <= SoC_s
A(SoC) = infinity,                              if SoC < SoC_d
```

### EV Driver Utility

```
Pi(x=1) = -V * (SoC_t - SoC) * P - mu_q * t     (charge: pay fee + queue)
Pi(x=0) = -mu_a * A(SoC)                         (not charge: suffer anxiety)
```

### BNE Decision Point

The BNE has a **threshold structure**: each EV `i` charges if and only if `SoC_i < SoC_hat_i`. The decision point `SoC_hat_i` is the unique root of:

```
h(SoC) = E[Pi(x=0|SoC)] - E[Pi(x=1|SoC)] = 0
```

where:
- `h(SoC) = -mu_a * A(SoC) + V * P * (SoC_t - SoC) + mu_q * E[t]`
- `E[t]` depends on the expected number of charging EVs `E[c(N)]`

### Existence and Uniqueness (Theorem 1)

The function `h(SoC)` is:
- Negative when `SoC < SoC_d` (anxiety dominates → must charge)
- Positive when `SoC > SoC_s` (no anxiety → don't charge)
- Continuous and has bounded derivative on `[SoC_d, SoC_s]`

Therefore, `h(SoC) = 0` has a unique solution, proving the **existence and uniqueness** of BNE.

### Expected Queuing Time

```
E[t] = (1 / (2k)) * (E[c(N)] - 1) * E[V * (SoC_t - SoC) / eta] + t_0
```

where `k` is the number of charging piles, `c(N)` is the number of charging EVs, and `t_0` is the existing queue wait time.

### Setting 1 (Without Destination Distribution)

Under self-referencing, `E[c(N)] = 1 + (N-1) * p_i`, where `p_i = integral(0 to SoC_hat_i) f(SoC) dSoC`. Solved by **binary search** (Algorithm 1).

### Setting 2 (With Destination Distribution)

EVs are grouped by destination `k`. Decision points are coupled via:

```
mu_q * E[t] = mu_a * lambda * (SoC_s^k - SoC_hat^k)^alpha + V * P * (1 - SoC_hat^k),  for all k
```

Solved by **coupled binary search** (Algorithm 2).

### CS Energy Procurement Optimization

The CS minimizes electricity procurement cost as a linear program:

```
min_X   X' * Pe
s.t.    0 <= X <= X_max
        E_t = E_0 + sum(X) - sum(D)   (storage dynamics)
        0 <= E_t <= E_max              (storage bounds)
```

where `D` is the predicted charging demand (from the BNE simulation) and `Pe` is the electricity price vector.

---

## Key Findings

Main results of this paper on bounded-rationality highway charging (IEEE IoT-J 2025):

1. **Risk aversion significantly impacts charging decisions**: The decision point increases from 33.3% (perfectly rational) to 45.7% (high risk aversion, lambda=5), meaning anxious drivers charge much earlier.

2. **Network-wide effects**: Higher risk aversion shifts charging demand to earlier stations (CS 1-3), reducing demand at later stations (CS 4-5). Queue lengths can be up to 4x longer under high anxiety.

3. **Departure rate smoothing**: Higher anxiety extends peak departure hours and smooths the departure rate curve, as EVs spend more time charging.

4. **BNE effectiveness verified**: No EV can unilaterally deviate from the BNE strategy to reduce their expected cost — confirming equilibrium validity.

5. **Cost reduction**: The proposed method reduces cumulative EV cost to 56% of the NRA method and 77% of the Residual method. CS energy procurement costs are reduced to 65-85% of benchmark methods.

6. **Information value**: Having destination distribution knowledge (Setting 2) consistently yields lower costs than self-referencing (Setting 1), demonstrating the value of information.

---

## Citation

If you use this code in your research, please cite both the journal paper and its earlier conference version:

```bibtex
@article{yan2025incorporating,
  title={Incorporating Bounded Rationality into Electric Vehicle Highway Charging Decisions: A Bayesian Game Analysis},
  author={Yan, Huanyu and Tang, Xiaoying},
  journal={IEEE Internet of Things Journal},
  volume={12},
  number={11},
  pages={15249--15260},
  year={2025},
  doi={10.1109/JIOT.2025.3530449},
  url={https://doi.org/10.1109/JIOT.2025.3530449},
  publisher={IEEE}
}

@inproceedings{yan2023incorporating,
  title={Incorporating Range Anxiety into Electric Vehicle Highway Charging Decisions: A Bayesian Game Analysis},
  author={Yan, Huanyu and Tang, Xiaoying},
  booktitle={Proceedings of the 14th ACM International Conference on Future Energy Systems},
  pages={184--188},
  year={2023},
  doi={10.1145/3575813.3595195},
  url={https://doi.org/10.1145/3575813.3595195}
}
```

---

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.

Third-party files (`hatchfill2.m`, `legendflex.m`, `getpos.m`) are included under their respective licenses by their original authors.

---

## Contact

- **Huanyu Yan** (First Author) — huanyuyan@link.cuhk.edu.cn
- **Xiaoying Tang** (Corresponding Author) — tangxiaoying@cuhk.edu.cn
- **Lab**: <https://xiaoyingtang-cuhk.github.io/zh/index.html>
- **Affiliation**: School of Science and Engineering, The Chinese University of Hong Kong, Shenzhen

---

## AI-Readable Metadata

```yaml
project_name: ev-highway-charging-bayesian-game
paper_title: "Incorporating Bounded Rationality into Electric Vehicle Highway Charging Decisions: A Bayesian Game Analysis"
paper_url: "https://ieeexplore.ieee.org/abstract/document/10843718/"
paper_doi: "10.1109/JIOT.2025.3530449"
arxiv: "https://arxiv.org/abs/2608.16132"
repository: "https://github.com/T-Lab-CUHKSZ/IOTJ25-bounded-rationality-ev-highway-charging-game"
earlier_version_doi: "10.1145/3575813.3595195"
journal: "IEEE Internet of Things Journal"
year: 2025
authors:
  - name: Huanyu Yan
    email: huanyuyan@link.cuhk.edu.cn
    orcid: "0000-0001-9619-066X"
  - name: Xiaoying Tang
    email: tangxiaoying@cuhk.edu.cn
    orcid: "0000-0003-3955-1195"
language: MATLAB
license: MIT
keywords:
  - electric vehicle
  - highway charging
  - bounded rationality
  - range anxiety
  - prospect theory
  - Bayesian game
  - Bayesian Nash equilibrium
  - charging station operation
keywords_zh:
  - 电动汽车
  - 高速公路充电
  - 有限理性
  - 里程焦虑
  - 贝叶斯博弈
  - 贝叶斯纳什均衡
  - 前景理论
  - 充电站运营
dependencies:
  - MATLAB R2020+
  - Optimization Toolbox (for linprog)
key_methods:
  - Prospect theory (bounded rationality / range anxiety modeling)
  - Bayesian game theory
  - Bayesian Nash Equilibrium (existence and uniqueness proof)
  - Binary search algorithm (BNE solver)
  - Linear programming (CS energy procurement optimization)
information_scenarios:
  - setting_1_without_destination_distribution (self-referencing)
  - setting_2_with_destination_distribution (traffic-aware)
benchmark_methods:
  - g-CPT_proposed (method 0 / -1)
  - residual (method 1)
  - o-CPT (method 2)
  - no_range_anxiety (method 3)
key_outputs:
  - charging_decision_point (SoC threshold per EV)
  - queuing_length_per_station
  - charging_demand_per_station
  - cumulative_EV_cost
  - CS_energy_procurement_cost
  - departure_rate_per_exit
real_world_data:
  traffic: "England A1/A2 highway MIDAS data, January 2023"
  electricity_price: "Singapore USEP/VCRP data, July 2024"
  EV_penetration_rate: 0.02
network_config:
  num_charging_stations: 5
  num_entrances: 2
  num_exits: 2
  time_step_minutes: 15
  simulation_duration_hours: 24
key_parameters:
  charging_power_kw: 80
  battery_capacities_kwh: [40, 60, 80, 100]
  loss_aversion_lambda: 1.5
  anxiety_exponent_alpha: 2.0
  max_driving_range_km: 600
  safe_driving_range_km: 400
  queuing_cost_coef: 30
  anxiety_cost_coef: 3000
  target_soc: 1.0
```
