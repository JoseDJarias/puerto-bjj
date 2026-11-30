class ApplicationController < ActionController::Base
  include Authentication

  CANONICAL_HOST = "www.puertojiujitsu.com"

  before_action :redirect_to_canonical_host

  private

  def redirect_to_canonical_host
    return unless Rails.env.production?
    return if request.host == CANONICAL_HOST

    redirect_to "#{request.protocol}#{CANONICAL_HOST}#{request.fullpath}", status: :moved_permanently, allow_other_host: true
  end
end
