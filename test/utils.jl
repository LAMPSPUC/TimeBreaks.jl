@testset "Function: get_level_matrix" begin
    X = TimeBreaks.get_level_matrix(5)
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

    # Use a simple random series to exercise `get_big_Ms` without heavy fit.
    aggregate_y = rand(100)
    N_innovations = length(aggregate_y) - 2

    M_up, M_down = TimeBreaks.get_big_Ms(aggregate_y)

    @test length(M_up) == N_innovations
    @test length(M_down) == N_innovations
    @test all(isfinite, M_up)
    @test all(isfinite, M_down)
end

@testset "Function: get_components_matrix" begin

    X = TimeBreaks.get_components_matrix(5, 2)

    @test X == [
        1.0  1.0  1.0  0.0;
        1.0  2.0  0.0  1.0;
        1.0  3.0  1.0  0.0;
        1.0  4.0  0.0  1.0;
        1.0  5.0  1.0  0.0
    ]
end

@testset "Function: get_Structural_Model_Utils" begin
    Random.seed!(1234)

    aggregate_y = rand(100)
    freq_seasonal = 12

    n_innovations, exogenous_indexes, X_matrix = TimeBreaks.get_Structural_Model_Utils(aggregate_y, freq_seasonal)

    @test n_innovations == length(aggregate_y) - 2
    @test exogenous_indexes == collect(1:14)
    @test size(X_matrix) == (length(aggregate_y), length(exogenous_indexes) + n_innovations)
end

