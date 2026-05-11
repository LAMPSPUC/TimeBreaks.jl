"""
    function build_model(aggregate_y::Vector{Fl}, X::Matrix{Tl}, initial_states_indexes::Vector{Int}, innovations_indexes::Vector{Int}, SSL_coefs::Vector{Pl}, K::Int, optimizer::DataType, valid_indexes::Vector{Int}) where {Fl<:AbstractFloat, Tl<:AbstractFloat, Pl<:AbstractFloat}

    This function builds the optimization model to detect `K` changepoints in the input time series `aggregate_y` given the input matrix `X`, the initial states column indexes in the X matrix `initial_states_indexes`, the innovations indexes `innovations_indexes`, the SSL coefficients `SSL_coefs`, the optimizer `optimizer`, and the valid indexes `valid_indexes`.

    # Arguments
    - `aggregate_y::Vector{Fl}`: The input time series.
    - `X::Matrix{Tl}`: The input matrix.
    - `initial_states_indexes::Vector{Int}`: The initial states indexes.
    - `innovations_indexes::Vector{Int}`: The innovations indexes.
    - `SSL_coefs::Vector{Pl}`: The SSL coefficients.
    - `K::Int`: The number of changepoints.
    - `optimizer::DataType`: The optimizer to be used.
    - `valid_indexes::Vector{Int}`: The valid indexes.

    # Returns
    - `model::Model`: The optimization model.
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
            intial_states_θ[1:length(exogenous_indexes)]
            innovations_θ[1:N_innovations]
            ε[valid_indexes]
            I[1:N_innovations], Bin
        end
    )

    # fix.(I, 0.0)

    @expression(
        model,
        y_hat[t in valid_indexes],
        X[t, exogenous_indexes]' * intial_states_θ +
            X[t, innovations_indexes]' * innovations_θ
    )

    M_up, M_down = get_big_Ms(
        aggregate_y
    )

    @constraints(
        model,
        begin
            aux1[i=1:N_innovations], innovations_θ[i] ≤ I[i] * M_up[i]
            aux2[i=1:N_innovations], innovations_θ[i] ≥ I[i] * M_down[i]
            break_constraint, sum(I[i] for i in 1:N_innovations) == K
            [t in valid_indexes], ε[t] >= (aggregate_y[t] - y_hat[t])
            [t in valid_indexes], ε[t] >= -(aggregate_y[t] - y_hat[t])
        end
    )

    @objective(model, Min, sum(ε))

    return model
end

"""
    function update_model!(model::Model, K::Int, n_ξ::Int, time_limit::Real, invalid_indexes::Vector{Int} = Int[])

    This function updates the optimization model `model` given the number of changepoints `K`, the number of innovations `n_ξ`, the time limit `time_limit`, and the invalid indexes `invalid_indexes`.

    # Arguments
    - `model::Model`: The optimization model.
    - `K::Int`: The number of changepoints.
    - `n_ξ::Int`: The number of innovations.
    - `time_limit::Real`: The time limit.
    - `invalid_indexes::Vector{Int}`: The invalid indexes.

    # Returns
    - `model::Model`: The updated optimization model.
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
