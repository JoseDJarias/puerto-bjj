module PagesHelper
  SLIDE_IMAGES = %w[home/jiujitsugi-hero.jpeg home/jiujitsugiclass-hero.jpeg home/kids-hero.jpeg home/mma-hero.jpeg home/nogi-hero.jpeg].freeze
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

  def carousel_slides
    SLIDE_IMAGES.zip(t("home.slides")).map { |image, copy| copy.merge(image: image) }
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

 HERO_TITLES = [
    { white: "EL TATAMI TE",    red: "ESPERA" },
    { white: "APRENDE A",       red: "LUCHAR" },
    { white: "SUPERA TUS",      red: "LÍMITES" },
    { white: "DA EL PRIMER",    red: "PASO" },
    { white: "DOMINA LA",       red: "TÉCNICA" },
    { white: "ENTRA AL",        red: "TATAMI" },
    { white: "APRENDE A",       red: "DEFENDERTE" },
    { white: "PONTE A",         red: "PRUEBA" },
    { white: "NUNCA DEJES DE",  red: "APRENDER" },
    { white: "CAMBIA TU",       red: "ENFOQUE" }
  ].freeze

  def weekly_phrase
    return nil if HERO_TITLES.empty?

    current_week = Date.current.cweek
    index = current_week % HERO_TITLES.size
    HERO_TITLES[index]
  end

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
