using Random, Dates, Distributions, CSV, DataFrames, JSON

using Pkg: Pkg
Pkg.activate(".")

using TimeBreaks

Random.seed!(1234)

function hour_of_year(dt::DateTime)
    # Get the day of the year
    doy = dayofyear(dt)

    # Calculate the number of hours from the current time
    hour_in_day = hour(dt)

    # Total hour of the year
    hour_of_year = (doy - 1) * 24 + hour_in_day
    return hour_of_year
end

function generate_load_ts(dates)

    #coefs = [intercept slope sen1 cos1 sen2 cos2 sen3 cos3 sen4 cos4 sen5 cos5 sen6 cos6 sen1 cos1 sen2 cos2 sen3 cos3 sen4 cos4 sen5 cos5 sen6 cos6]

    N_harm1 = 1
    N_harm2 = 3

    coef1 = rand(Uniform(5, 50))

    coef2 = rand(Uniform(0.0, 0.0003))

    coefs3_14 = rand(Normal(0.0, 1.5), N_harm1 * 2)
    #coefs3_14 .*= rand([-1, 1], N_harm1*2)

    coefs_15_26 = rand(Normal(0.0, 0.5), N_harm2 * 2)

    X = zeros(length(dates), 2 + N_harm1 * 2 + N_harm2 * 2)

    X[:, 1] .= 1
    X[:, 2] .= collect(1:length(dates))
    for (t, date) in enumerate(dates)
        col = 1
        for h in 1:N_harm1
            X[t, 2 + col] = sin(
                2 * π * h * (24 * (dayofyear(date) - 1) + hour(date) + 1) /
                (daysinyear(date) * 24),
            )
            X[t, 3 + col] = cos(
                2 * π * h * (24 * (dayofyear(date) - 1) + hour(date) + 1) /
                (daysinyear(date) * 24),
            )
            col += 2
        end
    end
    for (t, date) in enumerate(dates)
        col = 1
        for h in 1:N_harm2
            # Calculate hour of the week: (24*(dayofweek(date) - 1) + hour(date))
            hour_of_week = 24 * (dayofweek(date) - 1) + hour(date)

            # Sin and cos transformations for the hour of the week, with period 168 (i.e., 1 week)
            X[t, 2 + N_harm1 * 2 + col] = sin(2 * π * h * hour_of_week / 168)
            X[t, 2 + N_harm1 * 2 + 1 + col] = cos(2 * π * h * hour_of_week / 168)

            col += 2
        end
    end

    y = X * [coef1; coef2; coefs3_14; coefs_15_26] + rand(Normal(0.0, 2.5), length(dates))

    return y
end

function get_ranges(dates)
    T = length(dates)
    number_of_breaks = rand(2:6)
    ranges = []
    actual_start = 1
    for n in 1:number_of_breaks
        if n != number_of_breaks
            duration = rand(
                collect(1440:max(1440, (T - 3 * 1440 * (number_of_breaks - n) - actual_start)))
            )
            push!(ranges, collect(actual_start:(actual_start + duration)))
            actual_start += duration
        else
            push!(ranges, collect(actual_start:length(dates)))
        end
    end
    return ranges
end

function get_levels_seq(ranges)
    levels = [1]
    for r in eachindex(ranges)[2:end]
        if length(unique(levels)) != 1
            add_new_level = rand([0, 1])
        else
            add_new_level = 1
        end

        if add_new_level == 1
            push!(levels, maximum(levels) + 1)
        else
            push!(levels, rand(levels[levels .!= levels[end]]))
        end
    end
    return levels
end

function get_complete_series(dates)
    ranges = get_ranges(dates)
    levels = get_levels_seq(ranges)
    complete_series = generate_load_ts(dates)

    for i in 2:length(levels)
        up_down = rand([1, -1])
        level_shift = rand(Normal(10, std(complete_series)))
        complete_series[ranges[i]] .+= (level_shift * up_down)
    end

    break_points = [ranges[i][end] for i in 1:(length(ranges) - 1)]
    return complete_series, break_points
end


function generate_data(n_samples::Int)
    y_df = DataFrame()
    aggregate_y_df = DataFrame()
    breaks_points_dict = Dict()
    aggregated_break_points = Dict()
    all_center_points = []
    dates_vec = []
    for i in 1:n_samples
        dates1 = collect(
            DateTime(2013, 1, 1, 0, 0, 0):Dates.Hour(1):DateTime(2023, 12, 31, 23, 0, 0)
        )

        dates_length = rand(20000:96408)
        dates = dates1[1:dates_length]

        push!(dates_vec, dates)
        y_raw, breaks_points_dict[Symbol("y$i")] = get_complete_series(dates)

        y_df[!, Symbol("y$i")] = vcat(fill(NaN, length(dates1) - length(y_raw)), y_raw)
        ag_y_raw, center_points = TimeBreaks.aggregate_data(y_raw, dates, TimeBreaks.AGGREGATION_DICT["month"]["function"])

        aggregate_y_df[!, Symbol("y$i")] = vcat(fill(NaN, 131 - length(ag_y_raw)), ag_y_raw)
        b_points_i = Int64[]
        #get closesest point in break_points relative to center_points
        for cp in breaks_points_dict[Symbol("y$i")]
            b_points_i = [b_points_i; argmin(abs.(center_points .- cp))]
        end
        aggregated_break_points[Symbol("y$i")] = b_points_i

        push!(all_center_points, center_points)
    end

    CSV.write("paper_tests/simulation/complete_series.csv", y_df)
    CSV.write("paper_tests/simulation/aggregate_series.csv", aggregate_y_df)
    open("paper_tests/simulation/breaks_points.json", "w") do f
        JSON.print(f, breaks_points_dict)
    end
    open("paper_tests/simulation/aggregated_break_points.json", "w") do f
        JSON.print(f, aggregated_break_points)
    end
end


generate_data(1000)