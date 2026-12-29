require "test_helper"

class PagesHelperTest < ActionView::TestCase
  test "editorial_band_classes composes surface, height, and extra classes" do
    classes = editorial_band_classes(surface: :obsidian, height: :monumental, extra: "pb-parallax-scope")
    assert_includes classes, "w-full bg-ink text-bone"
    assert_includes classes, "min-h-[600px]"
    assert_includes classes, "pb-parallax-scope"
  end

  test "editorial_container_classes returns master widths per scope" do
    assert_includes editorial_container_classes(:home), "max-w-6xl"
    assert_includes editorial_container_classes(:detail, "space-y-12"), "max-w-5xl"
    assert_includes editorial_container_classes(:detail, "space-y-12"), "space-y-12"
  end

  test "adaptive_grid_classes prevents orphaned columns" do
    assert_includes adaptive_grid_classes(1), "lg:grid-cols-12"
    assert_includes adaptive_grid_classes(2), "sm:grid-cols-2"
    assert_not_includes adaptive_grid_classes(2), "lg:grid-cols-3"
    assert_includes adaptive_grid_classes(3), "lg:grid-cols-3"
    assert_includes adaptive_grid_classes(5), "lg:grid-cols-3"
  end

  test "pricing_packages returns all eight packages with highlighted complete plan" do
    packages = pricing_packages
    assert_equal 8, packages.size
    highlighted = packages.select { |pkg| pkg[:highlighted] }
    assert_equal [ :complete ], highlighted.map { |pkg| pkg[:key] }
    featured_mobile = packages.select { |pkg| pkg[:featured_mobile] }
    assert_equal %i[complete kids], featured_mobile.map { |pkg| pkg[:key] }
    assert packages.all? { |pkg| pkg[:name].present? && pkg[:monthly].present? && pkg[:whatsapp_message].present? }
  end

  test "program_band_surface highlights private classes in warm bone and alternates group bands" do
    assert_equal :graphite, program_band_surface(Program.find(:kids), 0)
    assert_equal :obsidian, program_band_surface(Program.find(:jiu_jitsu), 1)
    assert_equal :warm_bone, program_band_surface(Program.find(:private_class), 5)
  end

  test "quick_nav_items returns precomputed classes" do
    items = quick_nav_items
    assert_equal 4, items.size
    assert items.all? { |item| item[:card_class].present? && item[:label_class].present? && item[:icon_class].present? }
    assert_includes items.last[:label_class], "text-blood"
  end

  test "program_showcase_style returns surface and column order classes" do
    kids_style = program_showcase_style(Program.find(:kids), 0)
    gi_style = program_showcase_style(Program.find(:jiu_jitsu), 1)
    private_style = program_showcase_style(Program.find(:private_class), 5)

    assert_not kids_style[:light]
    assert_not_includes kids_style[:text_column_class], "lg:order-2"
    assert_includes gi_style[:text_column_class], "lg:order-2"
    assert private_style[:light]
    assert_includes private_style[:band_classes], "bg-warm-bone"
    assert_includes private_style[:text_column_class], "lg:order-2"
  end

  test "other_programs_section_style alternates cleanly after FAQs" do
    style = other_programs_section_style(Program.find(:kids))
    assert_includes style[:band_classes], "bg-graphite"
    assert_includes style[:card_class], "bg-card-dark"
  end
end
