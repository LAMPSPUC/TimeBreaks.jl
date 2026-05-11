@testset "Function: aggregate_data" begin
    Random.seed!(1234)
    dates = collect(DateTime(2013, 1, 1, 0, 0, 0):Dates.Hour(1):DateTime(2023, 12, 31, 23, 0, 0))
    y     = rand(length(dates))
    aggregation_function1 = Dates.month
    aggregation_function2 = Dates.week

    aggregate_y1, center_points1 = TimeBreaks.aggregate_data(y, dates, aggregation_function1)
    aggregate_y2, center_points2 = TimeBreaks.aggregate_data(y, dates, aggregation_function2)

    @test length(aggregate_y1) == 131
    @test length(aggregate_y2) == 573

    @test center_points1[1] == 372
    @test center_points1[50] == 36144
    @test center_points1[end] == 95304

    @test center_points2[1] == 72
    @test center_points2[300] == 50292
    @test center_points2[end] == 96156

    @test isapprox(aggregate_y1[50], 0.46786, atol=1e-3)
    @test isapprox(aggregate_y2[300], 0.53477, atol=1e-3)

end