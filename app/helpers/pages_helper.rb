module PagesHelper
  HERO_SLIDES = [
    { desktop_image: "home/jiujitsugi-hero.webp", mobile_image: "home/jiujitsugi-hero-sm.webp", width: 1440, height: 1920, desktop_position: "lg:object-[50%_38%]", thumb_position: "object-[50%_38%]" },
    { desktop_image: "home/jiujitsugiclass-hero.webp", mobile_image: "home/jiujitsugiclass-hero-sm.webp", width: 1200, height: 1600, desktop_position: "lg:object-[50%_50%]", thumb_position: "object-[50%_50%]" },
    { desktop_image: "home/kids-hero.webp", mobile_image: "home/kids-hero-sm.webp", width: 1200, height: 1600, desktop_position: "lg:object-[50%_68%]", thumb_position: "object-[50%_68%]" },
    { desktop_image: "home/mma-hero.webp", mobile_image: "home/mma-hero-sm.webp", width: 1200, height: 1600, desktop_position: "lg:object-[50%_68%]", thumb_position: "object-[50%_68%]" },
    { desktop_image: "home/nogi-hero.webp", mobile_image: "home/nogi-hero-sm.webp", width: 1200, height: 1600, desktop_position: "lg:object-[50%_72%]", thumb_position: "object-[50%_72%]" }
  ].freeze
  HERO_MOBILE_WIDTH = 750
  HERO_SIZES = "100vw".freeze
  EDITORIAL_SURFACES = {
    obsidian: "w-full bg-ink text-bone",
    hero: "pb-surface-hero w-full text-bone",
    graphite: "w-full bg-graphite text-bone",
    warm_bone: "w-full bg-warm-bone text-warm-ink",
    colophon: "pb-surface-colophon w-full text-bone"
  }.freeze
  EDITORIAL_WIDTHS = {
    home: "mx-auto w-full max-w-6xl px-4 sm:px-6 lg:px-8",
    detail: "mx-auto w-full max-w-5xl px-4 sm:px-6 lg:px-8"
  }.freeze
  EDITORIAL_HEIGHTS = {
    monumental: "flex min-h-[600px] items-center py-14 sm:min-h-[640px] sm:py-16 lg:min-h-[660px]",
    reading: "py-12 sm:py-16",
    feature: "py-14 sm:py-16"
  }.freeze
  PACKAGE_KEYS = %i[complete bjj_box_mma bjj_mma box_mma mma kids students police].freeze
  PRIVATE_TIER_KEYS = %i[single pack_8 pack_10].freeze
  DELTA_ORIONIS_WHATSAPP = "50683037403".freeze

  def editorial_band_classes(surface:, height: :reading, extra: nil)
    [ EDITORIAL_SURFACES.fetch(surface), EDITORIAL_HEIGHTS.fetch(height), extra ].compact.join(" ")
  end

  def editorial_container_classes(scope = :home, extra = nil)
    [ EDITORIAL_WIDTHS.fetch(scope), extra ].compact.join(" ")
  end

  def adaptive_grid_classes(count)
    case count
    when 1
      "grid grid-cols-1 gap-8 lg:grid-cols-12 lg:items-center"
    when 2
      "grid grid-cols-1 gap-5 sm:grid-cols-2"
    else
      "grid grid-cols-1 gap-5 sm:grid-cols-2 lg:grid-cols-3"
    end
  end

  def editorial_heading_tone(tone = nil)
    tone == :light ? "text-warm-ink" : "text-bone"
  end

  def pricing_packages
    PACKAGE_KEYS.map do |key|
      highlighted = key == :complete
      featured_mobile = %i[complete kids].include?(key)
      visibility = featured_mobile ? "flex flex-col justify-between" : "hidden flex-col justify-between lg:flex"
      surface = highlighted ? "border-ink bg-ink text-bone" : "border-warm-ink/[0.08] bg-warm-card text-warm-ink"

      {
        key: key,
        name: t("home.packages.#{key}.name"),
        badge: t("home.packages.#{key}.badge", default: nil),
        desc: t("home.packages.#{key}.desc"),
        monthly: t("home.packages.#{key}.monthly"),
        bimonthly: t("home.packages.#{key}.bimonthly"),
        quarterly: t("home.packages.#{key}.quarterly"),
        save_info: t("home.packages.#{key}.save_info", default: nil),
        whatsapp_message: t("home.packages.#{key}.whatsapp_message"),
        highlighted: highlighted,
        featured_mobile: featured_mobile,
        article_class: "#{visibility} border p-6 #{surface}",
        item_data: featured_mobile ? {} : { section_toggle_target: "item" }
      }
    end
  end

  def program_band_surface(program, index)
    return :warm_bone if program.key == :private_class

    index.even? ? :graphite : :obsidian
  end

  def program_showcase_style(program, index)
    surface = program_band_surface(program, index)
    light = surface == :warm_bone
    image_first = light || index.odd?

    {
      band_classes: editorial_band_classes(surface: surface, height: :feature),
      light: light,
      title_class: light ? "text-warm-ink" : "text-bone",
      body_class: light ? "text-[#3F3F46]" : "text-bone/75",
      text_column_class: [ "lg:col-span-5", ("lg:order-2" if image_first) ].compact.join(" "),
      image_frame_class: [
        "aspect-[16/10] w-full overflow-hidden border lg:col-span-7",
        light ? "border-warm-ink/[0.10] bg-warm-card" : "border-white/[0.10] bg-card-dark",
        ("lg:order-1" if image_first)
      ].compact.join(" ")
    }
  end

  def other_programs_section_style(program)
    surface = program.faqs.any? ? :graphite : :obsidian
    card_surface = program.faqs.any? ? "bg-card-dark" : "bg-graphite"

    {
      band_classes: editorial_band_classes(surface: surface, height: :feature),
      card_class: "group flex flex-col justify-between border border-white/[0.12] #{card_surface} p-6 transition-colors hover:border-blood/65"
    }
  end

  def private_class_tiers
    PRIVATE_TIER_KEYS.map do |key|
      single = key == :single
      {
        key: key,
        name: t("home.private_classes.#{key}.name"),
        price: t("home.private_classes.#{key}.price"),
        desc: t("home.private_classes.#{key}.desc"),
        meta: t("home.private_classes.#{key}.#{single ? :tag : :savings}"),
        price_class: single ? "text-blood" : "text-warm-ink",
        meta_class: single ? "font-semibold text-[#52525B]" : "font-bold text-blood"
      }
    end
  end

  def quick_nav_items
    [
      quick_nav_item(href: "#disciplinas", key: :programs, icon: "arrow-down-right"),
      quick_nav_item(href: "#schedule-section", key: :schedule, icon: "arrow-down-right"),
      quick_nav_item(href: "#precios", key: :pricing, icon: "arrow-down-right"),
      quick_nav_item(href: "#contacto", key: :location, icon: "map-pin", accent: true)
    ]
  end

  private

  def quick_nav_item(href:, key:, icon:, accent: false)
    border_class = accent ? "border-blood/50 hover:border-blood hover:bg-blood/10" : "border-white/[0.12] hover:border-blood/65"
    label_class = accent ? "text-blood" : "text-bone transition-colors group-hover:text-blood"
    icon_class = accent ? "size-4 text-blood" : "size-4 text-bone/45 transition-transform group-hover:translate-x-0.5 group-hover:translate-y-0.5 group-hover:text-blood"

    {
      href: href,
      label: t("home.quick_nav.#{key}"),
      desc: t("home.quick_nav.#{key}_desc"),
      icon: icon,
      card_class: "group flex flex-col justify-between border bg-card-dark p-4 transition-colors #{border_class}",
      label_class: "text-xs font-bold uppercase tracking-wider #{label_class}",
      icon_class: icon_class
    }
  end

  public

  def delta_orionis_whatsapp_url
    "https://wa.me/#{DELTA_ORIONIS_WHATSAPP}?text=#{ERB::Util.url_encode(t("home.delta_orionis.whatsapp_message"))}"
  end

  def hero_slides
    total = HERO_SLIDES.size
    HERO_SLIDES.zip(t("home.slides")).each_with_index.map do |(asset, copy), index|
      active = index.zero?
      copy = copy.symbolize_keys if copy.respond_to?(:symbolize_keys)
      srcset = "#{image_path(asset[:mobile_image])} #{HERO_MOBILE_WIDTH}w, #{image_path(asset[:desktop_image])} #{asset[:width]}w"

      {
        index: index,
        image: asset[:desktop_image],
        mobile_image: asset[:mobile_image],
        srcset: srcset,
        sizes: HERO_SIZES,
        label: copy[:label],
        alt: copy[:alt],
        active: active,
        slide_class: hero_slide_class(active: active),
        protagonist_options: hero_protagonist_image_options(alt: copy[:alt], active: active, asset: asset, srcset: srcset),
        thumb_image_options: hero_thumb_image_options(position: asset[:thumb_position]),
        aria_label: t("home.carousel_slide", number: index + 1, total: total),
        thumb_aria_label: t("home.carousel_goto", number: index + 1)
      }
    end
  end

  def carousel_slides
    hero_slides
  end

  def hero_thumb_button_class(active:, variant:)
    size_class = variant == :desktop ? "h-9 w-14 sm:h-10 sm:w-16" : "h-8 w-12"
    state_class = active ? "ring-1 ring-white opacity-100" : "ring-1 ring-white/15 opacity-45"

    [
      "pb-hero-thumb relative shrink-0 overflow-hidden rounded-md cursor-pointer focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-bone",
      size_class,
      state_class
    ].join(" ")
  end

  def program_back_path
    if params[:from] == "home" || request.referer&.match?(%r{/(#.*)?\z})
      root_path(anchor: "disciplinas")
    else
      programs_path
    end
  end

  def program_back_label
    if params[:from] == "home" || request.referer&.match?(%r{/(#.*)?\z})
      t("programs_page.back_home")
    else
      t("programs_page.back")
    end
  end

  def weekly_phrase
    titles = t("home.hero_titles", default: [])
    return nil if titles.empty?

    current_week = Date.current.cweek
    title = titles[current_week % titles.size]
    title.respond_to?(:symbolize_keys) ? title.symbolize_keys : title
  end

  private

  def hero_slide_class(active:)
    visibility = active ? "z-[1] opacity-100" : "pointer-events-none z-0 opacity-0"
    "absolute inset-0 #{visibility} transition-opacity duration-1000 ease-out motion-reduce:transition-none"
  end

  def hero_protagonist_image_options(alt:, active:, asset:, srcset:)
    {
      alt: alt,
      width: asset[:width],
      height: asset[:height],
      srcset: srcset,
      sizes: HERO_SIZES,
      loading: (active ? "eager" : "lazy"),
      decoding: (active ? "sync" : "async"),
      fetchpriority: (active ? "high" : "low"),
      class: "h-full w-full object-cover object-center opacity-100 #{asset[:desktop_position]}"
    }
  end

  def hero_thumb_image_options(position:)
    {
      alt: "",
      width: 64,
      height: 40,
      loading: "lazy",
      decoding: "async",
      fetchpriority: "low",
      class: "h-full w-full object-cover #{position}"
    }
  end

  public

  def programs_structured_data(programs)
    payload = {
      "@context" => "https://schema.org",
      "@graph" => [
        {
          "@type" => "ItemList",
          "name" => t("programs_page.title"),
          "itemListElement" => programs.each_with_index.map do |program, index|
            {
              "@type" => "ListItem",
              "position" => index + 1,
              "name" => program.title,
              "url" => program_url(program)
            }
          end
        },
        {
          "@type" => "BreadcrumbList",
          "itemListElement" => [
            { "@type" => "ListItem", "position" => 1, "name" => t("nav.home"), "item" => root_url },
            { "@type" => "ListItem", "position" => 2, "name" => t("nav.programs"), "item" => canonical_url }
          ]
        }
      ]
    }

    ERB::Util.json_escape(payload.to_json).html_safe
  end

  def program_structured_data(program)
    graph = [
      {
        "@type" => "Course",
        "name" => program.seo_title.split(" | ").first,
        "description" => program.seo_description,
        "url" => canonical_url,
        "inLanguage" => "es",
        "image" => image_url(program.image),
        "provider" => {
          "@type" => "SportsActivityLocation",
          "name" => t("dojo.name"),
          "url" => root_url,
          "telephone" => t("dojo.telephone"),
          "address" => {
            "@type" => "PostalAddress",
            "streetAddress" => t("dojo.street_address"),
            "addressLocality" => t("dojo.locality"),
            "addressRegion" => t("dojo.region"),
            "postalCode" => t("dojo.postal_code"),
            "addressCountry" => t("dojo.country")
          }
        }
      },
      {
        "@type" => "BreadcrumbList",
        "itemListElement" => [
          { "@type" => "ListItem", "position" => 1, "name" => t("nav.home"), "item" => root_url },
          { "@type" => "ListItem", "position" => 2, "name" => t("nav.programs"), "item" => programs_url },
          { "@type" => "ListItem", "position" => 3, "name" => program.title, "item" => canonical_url }
        ]
      }
    ]

    if program.faqs.any?
      graph << {
        "@type" => "FAQPage",
        "mainEntity" => program.faqs.map do |faq|
          {
            "@type" => "Question",
            "name" => faq[:question],
            "acceptedAnswer" => {
              "@type" => "Answer",
              "text" => faq[:answer]
            }
          }
        end
      }
    end

    ERB::Util.json_escape({ "@context" => "https://schema.org", "@graph" => graph }.to_json).html_safe
  end
end
