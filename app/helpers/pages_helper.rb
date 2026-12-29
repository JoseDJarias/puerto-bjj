module PagesHelper
  SLIDE_IMAGES = %w[home/jiujitsugi-hero.jpeg home/jiujitsugiclass-hero.jpeg home/kids-hero.jpeg home/mma-hero.jpeg home/nogi-hero.jpeg].freeze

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
