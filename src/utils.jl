"""
    function get_level_matrix(T::Int)::Matrix{AbstractFloat}

    Generates a matrix with the level coefficients.

    # Arguments
    - `T::Int`: Number of observations.

    # Returns
    - `Matrix{AbstractFloat}`: Matrix with the level coefficients.

"""
function get_level_matrix(T::Int)::Matrix{AbstractFloat}
    # Each row t contains ones for positions 1:t and zeros afterwards.
    level_matrix = Matrix{AbstractFloat}(undef, T, T)
    for t in 1:T
        level_matrix[t, :] = vcat(ones(t), zeros(T - t))
    end
    return level_matrix
end

"""
    get_components_matrix(T::Int, s::Int)::Matrix{AbstractFloat}

Generates a matrix containing level, slope, and seasonal components.

# Arguments
- `T::Int`: Number of observations.
- `s::Int`: Seasonal frequency.

# Returns
- `Matrix{AbstractFloat}`: Matrix with columns [level, slope, seasonal_1, ..., seasonal_s].
"""
function get_components_matrix(T::Int, s::Int)::Matrix{AbstractFloat}
    γ1_matrix = zeros(T, s)
    for t in 1:T
        γ1_matrix[t, t % s == 0 ? s : t % s] = 1.0
    end

    return hcat(ones(T), collect(1:T), γ1_matrix)
end

"""
    get_big_Ms(aggregate_y::Vector{Fl})::Tuple{Vector{Fl}, Vector{Fl}} where {Fl<:AbstractFloat}

Calculates big-M values for optimization constraints based on local differences in the time series.
Big-M values represent upper/lower bounds for innovations at each time step.

# Arguments
- `aggregate_y::Vector{Fl}`: Aggregated time series.

# Returns
- `Tuple{Vector{Fl}, Vector{Fl}}`: Tuple (M_up, M_down) with upper and lower big-M values,
  trimmed to length N_innovations = max(0, T-2).
"""
function get_big_Ms(aggregate_y::Vector{Fl}) where {Fl}
    T = length(aggregate_y)
    M_up = zeros(T)
    M_down = zeros(T)
    for t in 1:T
        forward_range = (t + 1):min(T, t + 3)
        backward_range = max(1, t - 3):(t - 1)

        forward_diff = aggregate_y[forward_range] .- aggregate_y[t]
        backward_diff = aggregate_y[backward_range] .- aggregate_y[t]

        forward_diff = forward_diff[.!isnan.(forward_diff)]
        backward_diff = backward_diff[.!isnan.(backward_diff)]

        if isempty(forward_diff)
            M_up[t] = isempty(backward_diff) ? 0.0 : maximum(backward_diff)
            M_down[t] = isempty(backward_diff) ? 0.0 : minimum(backward_diff)
        elseif isempty(backward_diff)
            M_up[t] = maximum(forward_diff)
            M_down[t] = minimum(forward_diff)
        else
            M_up[t] = max(maximum(forward_diff), maximum(backward_diff))
            M_down[t] = min(minimum(forward_diff), minimum(backward_diff))
        end
    end
    # The model expects big-M vectors corresponding to the innovations
    # (one per innovation). Define N_innovations = T - 2 and return
    # the first N_innovations entries.
    N_innovations = max(0, T - 2)
    return M_up[1:N_innovations], M_down[1:N_innovations]
end

"""
    get_Structural_Model_Utils(aggregate_y::Vector{Fl}, freq_seasonal::Int)::Tuple{Int, Vector{Int}, Matrix{Fl}} where {Fl<:AbstractFloat}

Extract structural model utilities: number of innovations, exogenous variable indexes, and design matrix.

# Arguments
- `aggregate_y::Vector{Fl}`: Aggregated time series.
- `freq_seasonal::Int`: Seasonal frequency (e.g., 12 for monthly seasonality).

# Returns
- `n_innovations::Int`: Number of innovations (T - 2).
- `exogenous_indexes::Vector{Int}`: Column indexes in X_matrix for initial states.
- `X_matrix::Matrix{Fl}`: Design matrix combining components and level coefficients.
"""
function get_Structural_Model_Utils(aggregate_y::Vector{Fl}, freq_seasonal::Int) where {Fl}

    T = length(aggregate_y)

    n_innovations = length(aggregate_y) - 2

    exogenous_indexes = collect(1:2 + freq_seasonal)

    X_matrix = hcat(get_components_matrix(T, freq_seasonal), get_level_matrix(T)[:, 2:end - 1])

    return n_innovations, exogenous_indexes, X_matrix
end