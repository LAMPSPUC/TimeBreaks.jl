module TimeBreaks

using Dates, Statistics, HiGHS, JuMP, LinearAlgebra, StateSpaceLearning, DecisionTree

include("detect_changepoints.jl")
include("aggregate.jl")
include("optimization_model.jl")
include("utils.jl")
include("plots.jl")
include("datasets.jl")

const AGGREGATION_DICT = Dict(
    "week"  => Dict("function" => Dates.week, "freq_seasonal" => 52),
    "month" => Dict("function" => Dates.month, "freq_seasonal" => 12),
)

export detect_changepoints, detect_highfrequency_changepoints, plot_change_points, get_load_path

end