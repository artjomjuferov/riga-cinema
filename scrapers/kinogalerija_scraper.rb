require_relative 'base_scraper'

module Scrapers
  class KinogalerijaScraper < BaseScraper
    BASE_URL = 'https://www.kinogalerija.lv'
    SCRAPE_URL = "#{BASE_URL}/index.php/lv/sodien-2"

    def cinema_name
      'KINOGALERIJA.LV'
    end

    def scrape
      puts "\n🎬 Scraping #{cinema_name}..."
      movies = []
      
      begin
        # Use caching
        html = get_html(SCRAPE_URL, "kinogalerija_sodien")
        doc = Nokogiri::HTML(html)
        
        # Find all div.m_week elements (each represents a day)
        doc.css('div.m_week').each do |week_div|
          # Extract date from div.w_day link's edate parameter
          w_day = week_div.css('div.w_day a').first
          next unless w_day
          
          href = w_day['href']
          date = extract_date_from_edate(href)
          next unless date
          
          # Find all movies (div.week_d) within this day
          week_div.css('div.week_d').each do |movie_div|
            # Find the link to the event
            link = movie_div.css('a').first
            next unless link
            href = link['href']
            next unless href && href.include?('/event/')
            
            # Extract title and time from the nested div structure
            inner_divs = link.css('div[style*="padding-left"] div')
            next if inner_divs.length < 2
            time_text = inner_divs[0].text.strip
            title = inner_divs[1].text.strip.split("\n").first.strip
            next if title.empty?
            
            full_url = build_full_url(href, BASE_URL)
            
            # Avoid duplicates (same URL, date, and time)
            unless movies.any? { |m| m[:url] == full_url && m[:date] == date && m[:time] == time_text }
              movies << { title: title, url: full_url, date: date, time: time_text }
            end
          end
        end
      rescue => e
        puts "❌ Error scraping #{cinema_name}: #{e.message}"
      end
      
      movies
    end

    private

    def extract_date_from_edate(href)
      # Extract date from URL like "/index.php/lv/sodien-2/showdays?edate=2025-11-25"
      match = href.match(/edate=(\d{4}-\d{2}-\d{2})/)
      return nil unless match
      
      date_str = match[1]
      # Parse the date and format it as DD.MM.
      begin
        date = Date.parse(date_str)
        date.strftime('%d.%m.')
      rescue
        date_str
      end
    end
  end
end
