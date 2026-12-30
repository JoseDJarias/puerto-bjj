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

  test "hero_slides configures LCP priority on first slide and lazy loading on others" do
    slides = hero_slides
    assert_equal 5, slides.size

    first = slides.first
    assert first[:active]
    assert first[:mobile_image].present?
    assert_includes first[:srcset], "750w"
    assert_includes first[:srcset], "1440w"
    assert_equal "100vw", first[:sizes]
    assert_equal "eager", first[:protagonist_options][:loading]
    assert_equal "sync", first[:protagonist_options][:decoding]
    assert_equal "high", first[:protagonist_options][:fetchpriority]
    assert_includes first[:protagonist_options][:class], "opacity-100"
    assert_includes first[:protagonist_options][:class], "lg:object-[50%_38%]"
    assert_equal first[:srcset], first[:protagonist_options][:srcset]
    assert_equal first[:sizes], first[:protagonist_options][:sizes]
    assert_includes first[:slide_class], "opacity-100"

    assert_includes slides[2][:protagonist_options][:class], "lg:object-[50%_68%]"

    slides.drop(1).each do |slide|
      assert_not slide[:active]
      assert slide[:mobile_image].present?
      assert_includes slide[:srcset], "750w"
      assert_includes slide[:srcset], "1200w"
      assert_equal "lazy", slide[:protagonist_options][:loading]
      assert_equal "async", slide[:protagonist_options][:decoding]
      assert_equal "low", slide[:protagonist_options][:fetchpriority]
      assert_includes slide[:protagonist_options][:class], "opacity-100"
      assert_includes slide[:slide_class], "opacity-0"
    end

    slides.each do |slide|
      assert_equal "lazy", slide[:thumb_image_options][:loading]
      assert_equal "low", slide[:thumb_image_options][:fetchpriority]
    end
  end

  test "weekly_phrase reads localized hero titles" do
    phrase = weekly_phrase
    assert phrase[:white].present?
    assert phrase[:red].present?
  end

  test "hero_thumb_button_class applies size and active ring classes" do
    desktop_active = hero_thumb_button_class(active: true, variant: :desktop)
    desktop_inactive = hero_thumb_button_class(active: false, variant: :desktop)
    mobile_active = hero_thumb_button_class(active: true, variant: :mobile)

    assert_includes desktop_active, "h-9 w-14 sm:h-10 sm:w-16"
    assert_includes desktop_active, "ring-white opacity-100"
    assert_includes desktop_inactive, "ring-white/15 opacity-45"
    assert_includes mobile_active, "h-8 w-12"
  end
end
