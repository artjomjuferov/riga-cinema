require_relative 'base_scraper'

module Scrapers
  class SplendidPalaceScraper < BaseScraper
    BASE_URL = 'https://www.splendidpalace.lv'
    SCRAPE_URL = "#{BASE_URL}/lv?all=true"

    def cinema_name
      'SPLENDID PALACE'
    end

    def scrape
      puts "\n🎬 Scraping #{cinema_name}..."
      movies = []
      
      begin
        # Use caching
        html = get_html(SCRAPE_URL, "splendid_palace_all")
        doc = Nokogiri::HTML(html)
        
        # Find movie cards
        doc.css('div.movie-card').each do |card|
          # Get title from the card
          title_elem = card.css('h1, h2, h3, h4').first
          title_elem ||= card.css('[class*="title"]').first
          next unless title_elem
          
          title = title_elem.text.strip
          next if title.empty?
          
          # Find the link within the card - Splendid uses /lv/splendid-garden-kino/ pattern
          link = card.css('a').find { |a| a['href'] && a['href'].include?('/lv/splendid-garden-kino/') }
          next unless link
          href = link['href']
          full_url = build_full_url(href, BASE_URL)

          # Extract date and time from "Tuvākais seanss" span
          date_span = card.css('span.title--secondary.title--emphasized').find { |s| s.text.strip.start_with?('Tuvākais seanss') }
          date = nil
          time = nil
          if date_span
            # The next sibling span contains the date and time, e.g., "25.11.2025 19:00"
            sibling = date_span.next_element
            if sibling
              datetime_text = sibling.text.strip
              # Capture date (DD.MM.) and time (HH:MM)
              match = datetime_text.match(/(\d{2}\.\d{2}\.\d{4})\s+(\d{2}:\d{2})/)
              if match
                date = match[1][0,5] + "."# keep "DD.MM." format
                time = match[2]
              else
                # Fallback: extract date only
                date_match = datetime_text.match(/(\d{2}\.\d{2}\.\d{4})/)
                date = date_match[1][0,5] + "." if date_match
              end
            end
          end
          
          # Avoid duplicates
          unless movies.any? { |m| m[:url] == full_url && m[:date] == date && m[:time] == time }
            movies << { title: title, url: full_url, date: date, time: time }
          end
        end
      rescue => e
        puts "❌ Error scraping #{cinema_name}: #{e.message}"
      end
      
      movies
    end
  end
end
