@testset "Function: detect_changepoints" begin
    Random.seed!(1234)
    aggregate_y = rand(300)
    aggregate_y[101:200] = aggregate_y[101:200] .+ 10.0
    freq_seasonal = 12

    changepoints = TimeBreaks.detect_changepoints(
        aggregate_y,
        freq_seasonal
    )

    @assert changepoints == [101, 201]
end

@testset "Function: get_exact_breaks" begin
    Random.seed!(1234)
    aggregate_y = rand(300)
    aggregate_y[101:200] = aggregate_y[101:200] .+ 10.0

    y = []
    for i in 1:300
        y = vcat(y, rand(720) .+ aggregate_y[i])
    end

    center_points = collect(360:720:length(y))
    changepoints  = [101, 200]

    high_frequency_breaks = TimeBreaks.get_exact_breaks(y, changepoints, center_points)

    @test high_frequency_breaks == [72360, 143640]
end

@testset "Function: detect_highfrequency_changepoints" begin
    Random.seed!(1234)
    aggregate_y = rand(300)
    aggregate_y[101:200] = aggregate_y[101:200] .+ 10.0

    y = []
    for i in 1:300
        y = vcat(y, rand(720) .+ aggregate_y[i])
    end

    dates = collect(DateTime(1993, 1, 1, 0, 0, 0):Dates.Hour(1):DateTime(2023, 12, 31, 23, 0, 0))[1:length(y)]

    high_frequency_breaks = detect_highfrequency_changepoints(y, dates)

    @test high_frequency_breaks == [71916, 144241]
end