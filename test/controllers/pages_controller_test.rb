require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "should get explore" do
    get root_url
    assert_response :success
  end

  test "should get about us" do
    get "/about-us"
    assert_response :success
  end

  test "canonical tag strips query parameters" do
    get "/program/kids?from=home"
    assert_response :success
    assert_select 'link[rel="canonical"][href="http://www.example.com/program/kids"]'
    assert_includes response.headers["Content-Security-Policy"], "script-src 'self' 'strict-dynamic' 'unsafe-inline' 'nonce-"
    assert_equal "same-origin-allow-popups", response.headers["Cross-Origin-Opener-Policy"]
  end
end
