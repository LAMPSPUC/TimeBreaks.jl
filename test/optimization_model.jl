@testset "Functions: build_model and update_model!" begin
    Random.seed!(1234)

    aggregate_y = rand(100)
    ssl_model = Shift.StateSpaceLearning.StructuralModel(
        aggregate_y;
        level=true,
        stochastic_level=true,
        trend=true,
        stochastic_trend=false,
        seasonal=true,
        stochastic_seasonal=false,
        freq_seasonal=12,
        outlier=false,
        ζ_ω_threshold=0,
    )
    Shift.StateSpaceLearning.fit!(ssl_model; α=1.0, information_criteria="bic")

    innovations_indexes = ssl_model.output.components["ξ"]["Indexes"]
    N_innovations = length(innovations_indexes)
    X = ssl_model.X
    valid_indexes = ssl_model.output.valid_indexes
    initiaL_states_indexes = ssl_model.output.components["initial_states"]["Indexes"]
    SSL_coefs = ssl_model.output.coefs
    K = 1
    optimizer = HiGHS.Optimizer

    model = Shift.build_model(
        aggregate_y,
        X,
        initiaL_states_indexes,
        innovations_indexes,
        SSL_coefs,
        K,
        optimizer,
        valid_indexes,
    )

    @test typeof(model) == JuMP.Model
    #test if has variables
    @test haskey(model, :intial_states_θ)
    @test haskey(model, :innovations_θ)
    @test haskey(model, :ε)
    @test haskey(model, :I)

    # check if length of variables are correct
    @test length(model[:intial_states_θ]) == length(initiaL_states_indexes)
    @test length(model[:innovations_θ]) == N_innovations
    @test length(model[:ε]) == length(valid_indexes)
    @test length(model[:I]) == N_innovations

    K = 10
    Shift.update_model!(model, K, N_innovations, 10, [1, 10, 30, 40])
    # test if right hand side of constraint "break_constraint" is 10
    innovations_θ = [value(model[:innovations_θ][i]) for i in eachindex(ssl_model.output.components["ξ"]["Indexes"])]

    @test count(i -> i != 0, innovations_θ) == 10

end