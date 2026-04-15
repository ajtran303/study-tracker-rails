module AnalyticsHelper
  def heatmap_color(intensity)
    case intensity
    when 0 then "bg-gray-100"
    when 1 then "bg-green-200"
    when 2 then "bg-green-300"
    when 3 then "bg-green-500"
    else "bg-green-700"
    end
  end
end
