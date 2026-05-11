module PlotsExt

using TimeBreaks: TimeBreaks

using Plots, Dates

function TimeBreaks.plot_change_points(y::Vector, dates::Vector, high_frequency_breaks::Vector)
    dates = Date.(dates)
    T = length(y)
    p = plot(dates, y, w = 2, color = :deepskyblue3, lab = "Time Series", xticks=(dates[[1, Int(floor(T/2)), T]], string.(dates[[1, Int(floor(T/2)), T]])))
    # vertical line plots at high_frequency_breaks, dashed line style
    min_y = minimum(y[findall(j -> !isnan(j), y)]); max_y = maximum(y[findall(j -> !isnan(j), y)])
    if length(high_frequency_breaks) > 0
        plot!([dates[high_frequency_breaks[1]], dates[high_frequency_breaks[1]]], [min_y, max_y], color = :firebrick1, lab = "Break Points", linestyle = :dash, w = 2)
        for break_point in high_frequency_breaks[2:end]
            plot!([dates[break_point], dates[break_point]], [min_y, max_y], color = :firebrick1, lab = "", linestyle = :dash, w = 2)
        end
        plot!()
    end
    return p
end

end
