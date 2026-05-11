using Random, Dates, Distributions, CSV, DataFrames, JSON

using Pkg: Pkg
Pkg.activate(".")

using TimeBreaks

aggregate_y_df = CSV.read("paper_tests/simulation/aggregate_series.csv", DataFrame)

results = Dict()
for i in 1:50
    aggregate_y = aggregate_y_df[!, Symbol("y$i")]
    aggregate_y = aggregate_y[findall(j -> !isnan(j), aggregate_y)]
    @time breaks_points = TimeBreaks.detect_changepoints(
        aggregate_y, 12
    )
    results[Symbol("y$i")] = breaks_points
end

open("paper_tests/simulation/results/timebreaks.json", "w") do f
    JSON.print(f, results)
end