module ApplicationHelper
  def canonical_url
    return content_for(:canonical_url) if content_for?(:canonical_url)

    host = Rails.env.production? ? ApplicationController::CANONICAL_HOST : request.host_with_port
    path = request.path == "/" ? "/" : request.path.chomp("/")
    "#{request.protocol}#{host}#{path}"
  end

  def transparent_header?
    content_for?(:transparent_header)
  end

  def site_header_attributes
    if transparent_header?
      {
        class: "fixed inset-x-0 top-0 z-50 pb-header-home",
        data: {
          controller: "menu navbar-scroll",
          action: "keydown.esc@window->menu#hide turbo:before-cache@document->menu#hide"
        }
      }
    else
      {
        class: "sticky top-0 z-40 bg-ink/95 backdrop-blur",
        data: {
          controller: "menu",
          action: "keydown.esc@window->menu#hide turbo:before-cache@document->menu#hide"
        }
      }
    end
  end
end
