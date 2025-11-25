require_relative 'base_scraper'

module Scrapers
  class KinobizeScraper < BaseScraper
    BASE_URL = 'https://www.kinobize.lv'
    SCRAPE_URL = "#{BASE_URL}/lv/repertuars/viss-repertuars"

    def cinema_name
      'KINOBIZE.LV'
    end

    def scrape
      puts "\n🎬 Scraping #{cinema_name}..."
      movies = []
      
      begin
        # Use caching
        html = get_html(SCRAPE_URL, "kinobize_repertuars")
        doc = Nokogiri::HTML(html)
        
        # Find all <li> elements that contain movie listings
        doc.css('li').each do |li|
          # Check if this <li> has a date
          day_elem = li.css('p.day').first
          next unless day_elem
          
          # Extract and format the date
          date_text = day_elem.text.strip
          formatted_date = format_date(date_text)

          # Extract time if present (e.g., <p class="clock">21:30</p>)
          time_elem = li.css('p.clock').first
          time_text = time_elem ? time_elem.text.strip : nil
          
          # Find all movies within this <li>
          li.css('a.change-image').each do |link|
            href = link['href']
            next unless href
            
            title_elem = link.css('p.movie-title').first
            next unless title_elem
            
            title = title_elem.text.strip
            next if title.empty?
            
            full_url = build_full_url(href, BASE_URL)
            
            # Avoid duplicates (same title, date, and time)
            unless movies.any? { |m| m[:url] == full_url && m[:date] == formatted_date && m[:time] == time_text }
              movies << { title: title, url: full_url, date: formatted_date, time: time_text }
            end
          end
        end
      rescue => e
        puts "❌ Error scraping #{cinema_name}: #{e.message}"
      end
      
      movies
    end

    private

    def format_date(date_text)
      case date_text
      when 'Šodien'
        Date.today.strftime('%d.%m.')
      when 'Rītdien'
        (Date.today + 1).strftime('%d.%m.')
      else
        # Extract just the numbers (e.g., "Piektdien, 28.11." -> "28.11.")
        date_text.match(/(\d{2}\.\d{2}\.)/)[1] rescue date_text
      end
    end
  end
end
