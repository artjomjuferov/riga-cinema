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
          if link
            href = link['href']
            full_url = build_full_url(href, BASE_URL)
          else
            # If no direct link, skip
            next
          end
          
          # Avoid duplicates
          unless movies.any? { |m| m[:url] == full_url }
            movies << { title: title, url: full_url }
          end
        end
      rescue => e
        puts "❌ Error scraping #{cinema_name}: #{e.message}"
      end
      
      movies
    end
  end
end
