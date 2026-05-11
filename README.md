# TimeBreaks

| **Build Status** | **Coverage** | **Documentation** | **CodeStyle** |
|:-----------------:|:-----------------:|:-----------------:|:-----------------:|
| [![ci](https://github.com/LAMPSPUC/TimeBreaks.jl/actions/workflows/ci.yml/badge.svg)](https://github.com/LAMPSPUC/TimeBreaks.jl/actions/workflows/ci.yml) | [![codecov](https://codecov.io/gh/LAMPSPUC/TimeBreaks.jl/graph/badge.svg?token=VDpuXvPSI2)](https://codecov.io/gh/LAMPSPUC/TimeBreaks.jl) | [![](https://img.shields.io/badge/docs-latest-blue.svg)]( https://lampspuc.github.io/TimeBreaks.jl/) | [![Code Style: Blue](https://img.shields.io/badge/code%20style-blue-4495d1.svg)](https://github.com/invenia/BlueStyle)

TimeBreaks.jl is a Julia package designed for detecting structural breakpoints in time series data. The package specifically addresses high-frequency time series, operating under the assumption that structural changes occur at a lower frequency than the data’s granularity. A key application is in energy demand analysis, where measurements are typically recorded at hourly or quarter-hour intervals, yet change points often correspond to network topology TimeBreakss or distribution anomalies, which manifest over longer time horizons.

## Quickstart

```julia
using TimeBreaks, CSV, DataFrames, Plots, Dates

df = CSV.File(get_load_path(4)) |> DataFrame
dates = DateTime.(df[:, 1], "yyyy-mm-dd HH:MM:SS")
y     = df[:, 2]

high_frequency_breaks = detect_highfrequency_changepoints(y, dates)

plot_change_points(y, dates, high_frequency_breaks)
```

![quick_example](docs/assets/quick_example.png)


## More Examples

```julia
df1 = CSV.File(get_load_path(1)) |> DataFrame
df2 = CSV.File(get_load_path(2)) |> DataFrame
df3 = CSV.File(get_load_path(3)) |> DataFrame
df4 = CSV.File(get_load_path(5)) |> DataFrame

y1 = df1[:, 2]; y2 = df2[:, 2]; y3 = df3[:, 2]; y4 = df4[:, 2]

high_frequency_breaks1 = detect_highfrequency_changepoints(y1, dates)
high_frequency_breaks2 = detect_highfrequency_changepoints(y2, dates)
high_frequency_breaks3 = detect_highfrequency_changepoints(y3, dates)
high_frequency_breaks4 = detect_highfrequency_changepoints(y4, dates)

p1 = plot_change_points(y1, dates, high_frequency_breaks1)
p2 = plot_change_points(y2, dates, high_frequency_breaks2)
p3 = plot_change_points(y3, dates, high_frequency_breaks3)
p4 = plot_change_points(y4, dates, high_frequency_breaks4)

plot(p1, p2, p3, p4, layout = (2, 2), legend = false)
```

![more_examples](docs/assets/more_examples.png)

## Paper Results Reproducibility

This section describes how to reproduce the simulation results reported in the paper in a clean and fully traceable way.

## Simulation Study

### Step 1 — Generate Simulation Data

Run the simulation generator:

```bash
julia --project=. paper_tests/simulation/simulation_generator.jl
```

### Step 3 — Run Benchmark Experiments

Execute the TimeBreaks pipeline:

```bash
python paper_tests/simulation/timebreaks_simulation.py
```

This script evaluates the TimeBreaks package and stores the generated outputs and metrics.

> This step may take several minutes.

### Step 3 — Run Benchmark Experiments

Execute the benchmark pipeline:

```bash
python paper_tests/simulation/run_benchmarks.py
```

This script evaluates all methods included in the paper and stores the generated outputs and metrics.

### Step 3 — Visualize and Validate Results

To inspect the reproduced results, including boxplots and aggregated statistics, use:

```bash
python paper_tests/simulation/check_results.py
```

The script generates:

- Boxplots for method comparison
- Average performance tables
- Aggregate reproducibility metrics