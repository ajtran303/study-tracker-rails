module NavigationHelper
  def nav_link(label, path, icon_name)
    active = current_page?(path)
    css = "flex items-center px-3 py-2 text-sm font-medium rounded-md #{active ? 'bg-indigo-50 text-indigo-700' : 'text-gray-600 hover:bg-gray-50 hover:text-gray-900'}"

    link_to path, class: css, "aria-current": (active ? "page" : nil) do
      content_tag(:span, label)
    end
  end

  def mobile_nav_link(label, path, icon_name)
    active = current_page?(path)
    css = "flex flex-col items-center justify-center flex-1 py-1 text-xs #{active ? 'text-indigo-600' : 'text-gray-500'}"

    link_to path, class: css, "aria-current": (active ? "page" : nil) do
      content_tag(:span, label, class: "mt-0.5")
    end
  end
end
