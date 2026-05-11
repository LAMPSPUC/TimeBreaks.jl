"""
    function get_level_matrix(T::Int)::Matrix{AbstractFloat}

    Generates a matrix with the level coefficients.

    # Arguments
    - `T::Int`: Number of observations.

    # Returns
    - `Matrix{AbstractFloat}`: Matrix with the level coefficients.

"""
function get_level_matrix(T::Int)::Matrix{AbstractFloat}
    ξ_matrix = Matrix{AbstractFloat}(undef, T, T)
    for t in 1:T
        ξ_matrix[t, :] = vcat(ones(t), zeros(T - t))
    end
    return ξ_matrix
end

"""
    function get_big_Ms(N_innovations::Int, X::Matrix{Tl}, aggregate_y::Vector{Fl}, innovations_indexes::Vector{Int}, valid_indexes::Vector{Int}, T::Int) where {Fl<:AbstractFloat, Tl<:AbstractFloat}

    Calculates the big M values for the optimization model.

    # Arguments
    - `N_innovations::Int`: Number of innovations.
    - `X::Matrix{Tl}`: Input matrix.
    - `aggregate_y::Vector{Fl}`: Aggregated time series.
    - `innovations_indexes::Vector{Int}`: Innovations indexes.
    - `valid_indexes::Vector{Int}`: Valid indexes.
    - `T::Int`: Number of observations.

    # Returns
    - `Tuple{Vector{Fl}, Vector{Fl}}`: Tuple with the upper and lower big M values.
"""
function get_big_Ms(
    aggregate_y::Vector{Fl},
) where {Fl}
    T = length(aggregate_y)
    M_up = zeros(T)
    M_down = zeros(T)
    for t in 1:T

        forward_diff =
            aggregate_y[(t + 1):min(T, t + 3)] .- aggregate_y[t]
        backward_diff =
            aggregate_y[max(1, t - 3):(t - 1)] .- aggregate_y[t]

        forward_diff = forward_diff[findall(j -> !isnan(j), forward_diff)]
        backward_diff = backward_diff[findall(j -> !isnan(j), backward_diff)]

        if isempty(forward_diff)
            M_up[t] = maximum(backward_diff)
            M_down[t] = minimum(backward_diff)
        elseif isempty(backward_diff)
            M_up[t] = maximum(forward_diff)
            M_down[t] = minimum(forward_diff)
        else
            M_up[t] = max(maximum(forward_diff), maximum(backward_diff))
            M_down[t] = min(minimum(forward_diff), minimum(backward_diff))
        end

    end
    return M_up, M_down
end

function get_Structural_Model_Utils(aggregate_y::Vector{Fl}, freq_seasonal::Int)::StateSpaceLearning.StructuralModelUtils where {Fl}
    ssl_model = StateSpaceLearning.StructuralModel(
        aggregate_y;
        level="stochastic",
        slope="deterministic",
        seasonal="deterministic",
        freq_seasonal=freq_seasonal,
        outlier=false,
        ω_threshold=0,
        ζ_threshold=0,
    )

    N_innovations = length(aggregate_y) - 2

    exogenous_indexes = collect(1:2 + freq_seasonal)

    X_matrix = ssl_model.X

    return N_innovations, exogenous_indexes, X_matrix

end