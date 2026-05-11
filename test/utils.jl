@testset "Function: get_level_matrix" begin
    X = Shift.get_level_matrix(5)
    @test size(X) == (5, 5)
    @test X == [
        1.0  0.0  0.0  0.0  0.0;
        1.0  1.0  0.0  0.0  0.0;
        1.0  1.0  1.0  0.0  0.0;
        1.0  1.0  1.0  1.0  0.0;
        1.0  1.0  1.0  1.0  1.0
    ]
end

@testset "Function: get_big_Ms" begin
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
    T = size(X, 1)

    M_up, M_down = Shift.get_big_Ms(
        N_innovations, X, aggregate_y, innovations_indexes, valid_indexes, T
    )

    @test length(M_up) == N_innovations
    @test length(M_down) == N_innovations

    @test isapprox(M_up[1],   0.39227, atol=1e-3)
    @test isapprox(M_down[1], -0.56495, atol=1e-3)
end