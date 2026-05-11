"""
    build_model(aggregate_y::Vector{Fl}, X::Matrix{Tl}, exogenous_indexes::Vector{Int}, K::Int, optimizer::DataType, valid_indexes::Vector{Int}, N_innovations::Int)::JuMP.Model where {Fl<:AbstractFloat, Tl<:AbstractFloat}

Builds a JuMP optimization model to detect K changepoints in aggregate_y using a big-M formulation.

# Arguments
- `aggregate_y::Vector{Fl}`: Aggregated time series.
- `X::Matrix{Tl}`: Design matrix with components and level coefficients.
- `exogenous_indexes::Vector{Int}`: Column indexes in X for initial states.
- `K::Int`: Number of changepoints to detect.
- `optimizer::DataType`: Optimizer class (e.g., HiGHS.Optimizer).
- `valid_indexes::Vector{Int}`: Indices of valid (non-NaN) observations in aggregate_y.
- `N_innovations::Int`: Number of innovation terms (usually length(aggregate_y) - 2).

# Returns
- `model::JuMP.Model`: Optimization model with binary variables I (changepoint indicators),
  continuous variables innovations_theta, initial_states_theta, and epsilon (residuals).
"""
function build_model(
    aggregate_y::Vector{Fl},
    X::Matrix{Tl},
    exogenous_indexes::Vector{Int},
    K::Int,
    optimizer::DataType,
    valid_indexes::Vector{Int},
    N_innovations::Int
) where {Fl,Tl<:AbstractFloat}
    # JuMP expects a zero-argument optimizer constructor (callable).
    # Accept a type (e.g., HiGHS.Optimizer), a zero-arg function, or a function that returns an optimizer.
    optimizer_constructor = isa(optimizer, Function) ? optimizer : () -> optimizer()
    model = Model(optimizer_constructor)
    set_silent(model)

    innovations_indexes = collect(maximum(exogenous_indexes) + 1 : size(X, 2))

    @variables(
        model,
        begin
            initial_states_theta[1:length(exogenous_indexes)]
            innovations_theta[1:N_innovations]
            epsilon[valid_indexes]
            I[1:N_innovations], Bin
        end
    )

    # fix.(I, 0.0)

    @expression(
        model,
        y_hat[t in valid_indexes],
        X[t, exogenous_indexes]' * initial_states_theta +
            X[t, innovations_indexes]' * innovations_theta
    )

    M_up, M_down = get_big_Ms(
        aggregate_y
    )

    @constraints(
        model,
        begin
            aux1[i=1:N_innovations], innovations_theta[i] ≤ I[i] * M_up[i]
            aux2[i=1:N_innovations], innovations_theta[i] ≥ I[i] * M_down[i]
            break_constraint, sum(I[i] for i in 1:N_innovations) == K
            [t in valid_indexes], epsilon[t] >= (aggregate_y[t] - y_hat[t])
            [t in valid_indexes], epsilon[t] >= -(aggregate_y[t] - y_hat[t])
        end
    )

    @objective(model, Min, sum(epsilon))

    return model
end

"""
    update_model!(model::Model, K::Int, n_ξ::Int, time_limit::Real, invalid_indexes::Vector{Int}=Int[])::OptimizationResult

Updates the optimization model's changepoint constraint and solves it.

# Arguments
- `model::JuMP.Model`: Existing optimization model from build_model().
- `K::Int`: New number of changepoints to enforce.
- `n_ξ::Int`: Number of innovations (matches N_innovations from build_model).
- `time_limit::Real`: Time limit for solver in seconds (use -1 for no limit).
- `invalid_indexes::Vector{Int}`: Indices to fix I[i] = 0 (no changepoint at these positions).

# Returns
- `OptimizationResult`: Result from optimize!(model); access solution via model[:variable_name].
"""
function update_model!(
    model::Model, K::Int, n_ξ::Int, time_limit::Real, invalid_indexes::Vector{Int}=Int[]
)
    delete(model, model[:break_constraint])
    unregister(model, :break_constraint)
    @constraint(model, break_constraint, sum(model[:I][i] for i in 1:n_ξ) == K)
    for i in invalid_indexes
        fix(model[:I][i], 0.0)
    end

    time_limit != -1 ? set_time_limit_sec(model, time_limit) : nothing

    return optimize!(model)
end
