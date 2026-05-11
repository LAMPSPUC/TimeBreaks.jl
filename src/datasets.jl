@doc raw"""
    LOADS

The absolute path for the `LOADS` dataset stored inside TimeBreaks.jl.
This dataset provides hourly energy demand of 20 brazilian consumers (data obtained from CCEE)

# References
 * https://www.ccee.org.br/dados-e-analises/consumo
"""
const LOADS = joinpath(dirname(@__DIR__()), "datasets", "loads")

"""
    get_load_path(i::Int)::String

Return the file path for the i-th loads dataset CSV.

# Arguments
- `i::Int`: Dataset index (typically 1-5 for available loads datasets).

# Returns
- `String`: Full path to the CSV file for the i-th loads dataset.
"""
function get_load_path(i::Int)::String
    return LOADS * "_$(i).csv"
end