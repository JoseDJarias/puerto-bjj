module ApplicationHelper
  def canonical_url
    return content_for(:canonical_url) if content_for?(:canonical_url)

    host = Rails.env.production? ? ApplicationController::CANONICAL_HOST : request.host_with_port
    path = request.path == "/" ? "/" : request.path.chomp("/")
    "#{request.protocol}#{host}#{path}"
  end
end
