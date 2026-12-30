require "test_helper"

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "should get explore" do
    assert_queries_count(0) do
      get root_url
    end
    assert_response :success
    assert_select '[data-controller="preloader"]'
    assert_select 'header.fixed.pb-header-home[data-controller="menu navbar-scroll"]'
    assert_select 'section#hero[data-controller="carousel"]'
    assert_select 'section#hero [data-carousel-target="slide"]', count: 5
    assert_select "section#hero .pb-hero-scrim-right"
    assert_select "section#hero .pb-hero-scrim-vertical"
    assert_select 'section#hero img[srcset][sizes][loading="eager"][decoding="sync"][fetchpriority="high"]', count: 1
    assert_select 'link[rel="preload"][as="image"][imagesrcset][imagesizes][fetchpriority="high"]', count: 1
    assert_select '[data-carousel-target="thumb"]', count: 10
    assert_select "h1#hero-title", count: 1
    assert_select '[data-hero-stage="lead"]'
    assert_select '[data-hero-stage="meta"]'
    assert_select '[data-hero-stage="support"]'
    assert_select '[data-hero-stage="cta"]'
    assert_select '[data-hero-stage="media"]'
    assert_select ".pb-scroll-meter"
    assert_select ".btn-nav"
    assert_select ".btn-primary .btn-badge"
    assert_select ".btn-card-primary .btn-badge-sm"
    assert_select "section.bg-graphite"
    assert_select "section.bg-warm-bone"
    assert_select "section.pb-surface-colophon"
    assert_select '[data-controller="map-embed"]'
    assert_select "iframe.pb-map-frame"
    assert_includes response.body, "Reserva tu clase gratis"
    assert_select "#delta-orionis" do
      assert_select "h2#delta-orionis-title", text: /¿Buscas un sitio así\s+para tu academia o negocio\?/
      assert_select "p", text: /sin plantillas\./
      assert_select "p", text: /Primera consultoría gratis\./
      assert_select "a.btn-colophon-primary[href^='https://wa.me/50683037403']"
      assert_select 'a[href="https://deltaorionis.dev"]'
    end
    assert_not_includes response.body, "translation_missing"
    assert_not_includes response.body, "transition-all"
    assert_not_includes response.body, "<!--"
  end

  test "should get about us" do
    get "/about-us"
    assert_response :success
    assert_select "header.sticky"
    assert_select "header.pb-header-home", count: 0
    assert_select "section.bg-warm-bone"
    assert_select "section.pb-surface-colophon"
    assert_not_includes response.body, "translation_missing"
    assert_not_includes response.body, "transition-all"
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
    assert_select "header.sticky"
    assert_select "header.pb-header-home", count: 0
    assert_select "h1#programs-page-title", text: "Todas las disciplinas"
    assert_select "section.bg-warm-bone"
    assert_select "section.pb-surface-colophon"
    assert_select "title", text: I18n.t("meta.programs_title")
    assert_select %(meta[name="description"][content="#{I18n.t("meta.programs_description")}"])
    assert_not_includes response.body, "translation_missing"
    assert_not_includes response.body, "transition-all"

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
      assert_select "header.sticky"
      assert_select "header.pb-header-home", count: 0
      assert_select "title", text: program.seo_title
      assert_select %(meta[name="description"][content="#{program.seo_description}"])
      assert_select "h1#program-title", text: program.heading
      assert_select "section.bg-warm-bone"
      assert_select "section.pb-surface-colophon"
      assert_not_includes response.body, "translation_missing"
      assert_not_includes response.body, "transition-all"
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

  test "feedback page renders inside full-bleed main with max-w-5xl container" do
    get "/feedback"
    assert_response :success
    assert_select "main#main.w-full.flex-1"
    assert_select "section.max-w-5xl"
  end
end
