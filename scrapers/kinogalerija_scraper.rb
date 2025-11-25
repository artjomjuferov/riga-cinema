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
            
            movie_href = link['href']
            next unless movie_href && movie_href.include?('/event/')
            
            # Extract movie title from the nested div structure
            # The title is in the second div inside the padding-left div
            title_divs = link.css('div[style*="padding-left"] div')
            next if title_divs.length < 2
            
            # Get the inner HTML and split on <br> to get just the title
            title_html = title_divs[1].inner_html
            title = title_html.split('<br>').first.strip
            next if title.empty?
            
            full_url = build_full_url(movie_href, BASE_URL)
            
            # Avoid duplicates (same URL and date)
            unless movies.any? { |m| m[:url] == full_url && m[:date] == date }
              movies << { title: title, url: full_url, date: date }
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
