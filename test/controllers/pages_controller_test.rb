require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "should get explore" do
    get root_url
    assert_response :success
    assert_select '[data-controller="preloader"]'
    assert_select '[data-hero-stage="lead"]'
    assert_select '[data-hero-stage="media"]'
    assert_select ".pb-scroll-meter"
    assert_select ".btn-nav"
    assert_select ".btn-primary .btn-badge"
    assert_select ".btn-card-primary .btn-badge-sm"
    assert_includes response.body, "Reserva tu clase gratis"
    assert_select "#delta-orionis" do
      assert_select "p", text: /Este sitio fue diseñado y desarrollado por Delta Orionis\./
      assert_select "p", text: /Primera consultoría completamente gratis/
      assert_select "h3", text: "Consultoría en Software"
      assert_select 'a[href="https://deltaorionis.dev"]'
      assert_select 'a[href^="https://wa.me/50683037403"]'
    end
    assert_not_includes response.body, "translation_missing"
    assert_not_includes response.body, "<!--"
  end

  test "should get about us" do
    get "/about-us"
    assert_response :success
    assert_not_includes response.body, "translation_missing"
    assert_not_includes response.body, "<!--"
  end

  test "canonical tag strips query parameters" do
    get "/program/kids?from=home"
    assert_response :success
    assert_select 'link[rel="canonical"][href="http://www.example.com/program/kids"]'
    assert_includes response.headers["Content-Security-Policy"], "script-src 'self' 'strict-dynamic' 'unsafe-inline' 'nonce-"
    assert_equal "same-origin-allow-popups", response.headers["Cross-Origin-Opener-Policy"]
  end

  test "programs index renders SEO metadata and valid JSON-LD" do
    get programs_path
    assert_response :success
    assert_select '[data-controller="preloader"]', count: 0
    assert_select "h1#programs-page-title", text: "Todas las disciplinas"
    assert_select "title", text: I18n.t("meta.programs_title")
    assert_select %(meta[name="description"][content="#{I18n.t("meta.programs_description")}"])
    assert_not_includes response.body, "translation_missing"

    json_ld = css_select('script[type="application/ld+json"]').first&.text
    assert_not_nil json_ld
    parsed = JSON.parse(json_ld)
    types = parsed["@graph"].map { |node| node["@type"] }
    assert_includes types, "ItemList"
    assert_includes types, "BreadcrumbList"
  end

  test "all program detail pages render SEO metadata, clean DOM, and valid JSON-LD" do
    Program.all.each do |program|
      get program_path(program)
      assert_response :success
      assert_select '[data-controller="preloader"]', count: 0
      assert_select "title", text: program.seo_title
      assert_select %(meta[name="description"][content="#{program.seo_description}"])
      assert_select "h1#program-title", text: program.heading
      assert_not_includes response.body, "translation_missing"
      assert_not_includes response.body, "<!--"

      json_ld = css_select('script[type="application/ld+json"]').first&.text
      assert_not_nil json_ld
      parsed = JSON.parse(json_ld)
      types = parsed["@graph"].map { |node| node["@type"] }
      assert_includes types, "Course"
      assert_includes types, "BreadcrumbList"
      assert_includes types, "FAQPage"
    end
  end
end
