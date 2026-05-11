"""
    function aggregate_data(y::Vector{Fl}, dates::Vector{DateTime}, aggregation_function::Function)::Tuple{Vector{Fl}, Vector{Int}} where {Fl}

    This function aggregates the input time series `y` given the dates `dates` using the `aggregation_function`.

    # Arguments
    - `y::Vector{Fl}`: The input time series.
    - `dates::Vector{DateTime}`: The dates of the input time series.
    - `aggregation_function::Function`: The aggregation function to be used.

    # Returns
    - `aggregate_y::Vector{Fl}`: The aggregated time series.
"""
function aggregate_data(
    y::Vector{Fl}, dates::Vector{DateTime}, aggregation_function::Function
)::Tuple{Vector{Fl},Vector{Int}} where {Fl}
    aggregate_y = Fl[]

    current_ag = nothing
    current_vec = Fl[]
    current_ag_idx = Int[]

    center_points = Int[]
    for t in eachindex(y)
        next_ag = aggregation_function(dates[t])

        if current_ag != next_ag
            if !isempty(current_vec)
                push!(aggregate_y, median(current_vec))
                push!(center_points, Int(floor(median(current_ag_idx))))
            end
            current_vec = [y[t]]
            current_ag_idx = [t]
            current_ag = next_ag
        else
            push!(current_vec, y[t])
            push!(current_ag_idx, t)
        end
    end

    return aggregate_y, center_points
end
