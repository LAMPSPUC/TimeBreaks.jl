"""
    aggregate_data(y::Vector{Fl}, dates::Vector{DateTime}, aggregation_function::Function)::Tuple{Vector{Fl}, Vector{Int}} where {Fl<:AbstractFloat}

Aggregates a time series by grouping observations using an aggregation function and computing medians.

# Arguments
- `y::Vector{Fl}`: Input time series.
- `dates::Vector{DateTime}`: Dates corresponding to each observation in y.
- `aggregation_function::Function`: Function mapping each DateTime to a group key (e.g., Year/Month).

# Returns
- `aggregate_y::Vector{Fl}`: Aggregated time series (one value per group, computed as median).
- `center_indices::Vector{Int}`: Indices of center points of each group in the original time series.
"""
function aggregate_data(
    y::Vector{Fl}, dates::Vector{DateTime}, aggregation_function::Function
)::Tuple{Vector{Fl},Vector{Int}} where {Fl}
    aggregate_y = Fl[]

    current_group = nothing
    window_values = Fl[]
    window_indices = Int[]

    center_indices = Int[]
    for t in eachindex(y)
        grp = aggregation_function(dates[t])

        if current_group != grp
            if !isempty(window_values)
                push!(aggregate_y, median(window_values))
                push!(center_indices, Int(floor(median(window_indices))))
            end
            window_values = [y[t]]
            window_indices = [t]
            current_group = grp
        else
            push!(window_values, y[t])
            push!(window_indices, t)
        end
    end

    return aggregate_y, center_indices
end
