"""
    detect_changepoints(aggregate_y::Vector{Fl}, freq_seasonal::Int, iteration_time_limit::Real; IQR_param::Real = 3.0, optimizer::DataType = HiGHS.Optimizer) where {Fl<:AbstractFloat}

    Detects the changepoints in the input time series `aggregate_y`. The function returns the changepoints detected in the input time series.

    # Arguments
    - `aggregate_y::Vector{Fl}`: The input time series.
    - `freq_seasonal::Int`: The frequency of the seasonal component.
    - `iteration_time_limit::Real`: The time limit in seconds for each optimization model.
    - `IQR_param::Real = 3.0`: The parameter to be used in the IQR calculation.
    - `optimizer::DataType = HiGHS.Optimizer`: The optimizer to be used in the optimization model.

    # Returns
    - `breaks_points::Vector{Int}`: The changepoints detected in the input time series.
"""
function detect_changepoints(
    aggregate_y::Vector{Fl},
    freq_seasonal::Int;
    iteration_time_limit::Real=10.0,
    IQR_param::Real=3.0,
    optimizer::DataType=HiGHS.Optimizer,
) where {Fl}

    valid_indices = findall(i -> !isnan(i), aggregate_y)

    n_innovations, exogenous_indexes, X_matrix = get_Structural_Model_Utils(aggregate_y, freq_seasonal)

    consecutive_loss = false
    add_new_break = true
    K = 0
    breaks_points = Int64[]

    model = build_model(
        aggregate_y,
        X_matrix,
        exogenous_indexes,
        K,
        optimizer,
        valid_indices,
        n_innovations
    )

    delta_vec = diff(aggregate_y[findall(i -> !isnan(i), aggregate_y)])
    q75 = quantile(delta_vec, 0.75)
    q25 = quantile(delta_vec, 0.25)
    IQR = q75 - q25

    while add_new_break
        invalid_indices = Int64[]

        update_model!(model, K, n_innovations, iteration_time_limit, invalid_indices)

        innovations_theta = [value(model[:innovations_theta][i]) for i in 1:n_innovations]

        N_relevant_breaks = count(i -> i > q75 + IQR_param * IQR || i < q25 - IQR_param * IQR, innovations_theta)

        if K < 2
            consecutive_loss = false
            K += 1
        end
            
        if N_relevant_breaks > length(breaks_points)
            breaks_points = findall(i -> i == 1.0, Int64.(round.(value.(model[:I])))) .+ 1
            if K >= 2
                consecutive_loss = false
                K += 1
            end
        elseif N_relevant_breaks > length(breaks_points) || K < 2
            breaks_points = findall(i -> i == 1.0, Int64.(round.(value.(model[:I])))) .+ 1
            consecutive_loss = false
            K += 1
        else
            if consecutive_loss
                add_new_break = false
            else
                consecutive_loss = true
                K += 1
            end
        end
    end

    return breaks_points
end

"""
    function get_exact_breaks(y::Vector{Fl}, breaks_points::Vector{Int}, center_points::Vector{Int})::Vector{Int} where {Fl<:AbstractFloat}

    This function returns the exact changepoints detected in the input time series `y` given the aggreated `breaks_points` and `center_points`.

    # Arguments
    - `y::Vector{Fl}`: The input time series.
    - `breaks_points::Vector{Int}`: The aggregated changepoints detected in the input time series.
    - `center_points::Vector{Int}`: The center points of each observation in the aggregated series.

    # Returns
    - `high_frequency_breaks::Vector{Int}`: The exact changepoints detected in the input time series.
"""
function get_exact_breaks(
    y::Vector{Fl}, breaks_points::Vector{Int}, center_points::Vector{Int}
)::Vector{Int} where {Fl}
    T = length(y)
    max_center_diff = maximum(abs.(diff(center_points)))

    high_frequency_breaks = Int64[]

    for break_i in breaks_points
        interval_zoom =
            max(1, center_points[break_i] - max_center_diff):min(
                T, center_points[break_i] + max_center_diff
            )
        y_zoom = y[interval_zoom]

        # make all NaN elements equal to the median of the non-NaN elements
        y_zoom[findall(i -> isnan(i), y_zoom)] .= median(
            y_zoom[findall(i -> !isnan(i), y_zoom)]
        )

        X = get_level_matrix(length(y_zoom))

        model = build_tree(y_zoom, X, 0, 1)
        push!(high_frequency_breaks, interval_zoom[model.node.featid])
    end

    return unique(high_frequency_breaks)
end

"""
    detect_highfrequency_changepoints(y::Vector{Fl}, dates::Union{Vector{Date}, Vector{DateTime}}; aggregation::String = "month", iteration_time_limit::Real = 10.0, IQR_param::Real = 3.0, optimizer::DataType = HiGHS.Optimizer) where {Fl<:AbstractFloat}

    This function detects the changepoints in the input time series `y` given the dates `dates`.

    # Arguments
    - `y::Vector{Fl}`: The input time series.
    - `dates::Union{Vector{Date}, Vector{DateTime}}`: The dates of the input time series.
    - `aggregation::String = "month"`: The aggregation to be used in the detection.
    - `iteration_time_limit::Real = 10.0`: The time limit in seconds for each optimization model.
    - `IQR_param::Real = 3.0`: The parameter to be used in the IQR calculation.
    - `optimizer::DataType = HiGHS.Optimizer`: The optimizer to be used in the optimization model.

    # Returns
    - `high_frequency_breaks::Vector{Int}`: The exact changepoints detected in the input time series.
"""
function detect_highfrequency_changepoints(
    y::Vector{Fl},
    dates::Union{Vector{Date},Vector{DateTime}};
    aggregation::String="month",
    iteration_time_limit::Real=10.0,
    IQR_param::Real=3.0,
    optimizer::DataType=HiGHS.Optimizer,
) where {Fl}
    @assert aggregation in keys(AGGREGATION_DICT) "This aggregation is not supported. Please use one of the following: $(keys(AGGREGATION_DICT))"

    aggregate_y, center_points = aggregate_data(
        y, dates, AGGREGATION_DICT[aggregation]["function"]
    )

    breaks_points = detect_changepoints(
        aggregate_y,
        AGGREGATION_DICT[aggregation]["freq_seasonal"];
        iteration_time_limit=iteration_time_limit,
        IQR_param=IQR_param,
        optimizer=optimizer,
    )
    return get_exact_breaks(y, breaks_points, center_points)
end
