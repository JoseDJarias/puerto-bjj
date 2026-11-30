# Set the host name for URL creation
SitemapGenerator::Sitemap.default_host = "https://www.puertojiujitsu.com"

SitemapGenerator::Sitemap.create do
  add programs_path, priority: 0.9, changefreq: "weekly"

  Program.all.each do |program|
    add program_path(program), priority: 0.8, changefreq: "weekly"
  end

  add about_us_path, priority: 0.7, changefreq: "monthly"
  add feedback_path, priority: 0.5, changefreq: "yearly"
end
