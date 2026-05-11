@doc raw"""
    LOADS

The absolute path for the `LOADS` dataset stored inside Shift.jl.
This dataset provides hourly energy demand of 20 brazilian consumers (data obtained from CCEE)

# References
 * https://www.ccee.org.br/dados-e-analises/consumo
"""
const LOADS = joinpath(dirname(@__DIR__()), "datasets", "loads")

function get_load_path(i::Int)
    return LOADS * "_$(i).csv"
end