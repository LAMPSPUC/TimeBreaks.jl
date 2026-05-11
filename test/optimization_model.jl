@testset "Functions: build_model and update_model!" begin
    Random.seed!(1234)

    aggregate_y = rand(100)

    n_innovations, exogenous_indexes, X_matrix = TimeBreaks.get_Structural_Model_Utils(aggregate_y, 12)

    valid_indexes = collect(1:length(aggregate_y))
    K = 1
    optimizer = HiGHS.Optimizer

    model = TimeBreaks.build_model(
        aggregate_y,
        X_matrix,
        exogenous_indexes,
        K,
        optimizer,
        valid_indexes,
        n_innovations,
    )

    @test typeof(model) == JuMP.Model
    #test if has variables
    @test haskey(model, :initial_states_theta)
    @test haskey(model, :innovations_theta)
    @test haskey(model, :epsilon)
    @test haskey(model, :I)

    # check if length of variables are correct
    @test length(model[:initial_states_theta]) == length(exogenous_indexes)
    @test length(model[:innovations_theta]) == n_innovations
    @test length(model[:epsilon]) == length(valid_indexes)
    @test length(model[:I]) == n_innovations

    K = 10
    TimeBreaks.update_model!(model, K, n_innovations, K, [1, 3, 5, 7])
    # test if right hand side of constraint "break_constraint" is K
    innovations_theta = [value(model[:innovations_theta][i]) for i in collect(1:n_innovations)]

    @test count(i -> i != 0, innovations_theta) == 10

end