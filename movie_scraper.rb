#!/usr/bin/env ruby

require 'selenium-webdriver'
require 'date'
require_relative 'scrapers/kinobize_scraper'
require_relative 'scrapers/splendid_palace_scraper'
require_relative 'scrapers/kinogalerija_scraper'

class MovieScraper
  def initialize
    options = Selenium::WebDriver::Chrome::Options.new
    options.add_argument('--headless')
    options.add_argument('--no-sandbox')
    options.add_argument('--disable-dev-shm-usage')
    options.add_argument('--disable-gpu')
    options.add_argument('--user-agent=Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36')
    
    @driver = Selenium::WebDriver.for :chrome, options: options
    @driver.manage.timeouts.implicit_wait = 10
    
    # Initialize scrapers
    @scrapers = [
      Scrapers::KinobizeScraper.new(@driver),
      Scrapers::SplendidPalaceScraper.new(@driver),
      Scrapers::KinogalerijaScraper.new(@driver)
    ]
  end

  def scrape_all
    results = {}
    
    @scrapers.each do |scraper|
      results[scraper.cinema_name] = scraper.scrape
    end
    
    results
  end

  def close
    @driver.quit
  end

    def print_results(cinema_name, movies)
      puts "\n" + "=" * 80
      puts "  #{cinema_name}"
      puts "=" * 80

      if movies.empty?
        puts "  No movies found."
      else
        # Group movies by date (may be nil)
        movies_by_date = movies.group_by { |m| m[:date] }
        # Sort dates chronologically; handle nil dates separately
        sorted_dates = movies_by_date.keys.compact.sort_by do |date_str|
          begin
            Date.strptime(date_str + Date.today.year.to_s, "%d.%m.%Y")
          rescue
            Date.new(2100, 1, 1)
          end
        end
        # Append nil dates at the end if any
        sorted_dates << nil if movies_by_date.key?(nil)

        sorted_dates.each do |date|
          puts "\n📅 #{date}" if date
          day_movies = movies_by_date[date] || []
          # Sort by time if present, otherwise keep order
          sorted_day = day_movies.sort_by { |m| m[:time] ? m[:time] : "zzzz" }
          sorted_day.each_with_index do |movie, idx|
            puts "  #{idx + 1}. #{movie[:title]}"
            puts "   ⏰ #{movie[:time]}" if movie[:time]
            puts "   🔗 #{movie[:url]}"
          end
        end
      end

      puts "\n"
    end
end

# Main execution
if __FILE__ == $0
  puts "\n🎥 Movie Scraper for Latvian Cinemas"
  puts "=" * 80
  
  scraper = MovieScraper.new
  
  begin
    # Scrape all cinemas
    results = scraper.scrape_all
          # Combine movies from all cinemas
      combined = []
      results.each do |cinema_name, movies|
        movies.each do |movie|
          movie[:cinema] = cinema_name
          combined << movie
        end
      end

      # Filter movies to only those within the next 7 days (including today)
      start_date = Date.today
      end_date = start_date + 7
      combined.select! do |movie|
        next false unless movie[:date]
        begin
          movie_date = Date.strptime(movie[:date] + Date.today.year.to_s, "%d.%m.%Y")
          movie_date >= start_date && movie_date <= end_date
        rescue
          false
        end
      end

      # Group by date (may be nil)
      movies_by_date = combined.group_by { |m| m[:date] }
      sorted_dates = movies_by_date.keys.compact.sort_by do |date_str|
        begin
          Date.strptime(date_str + Date.today.year.to_s, "%d.%m.%Y")
        rescue
          Date.new(2100, 1, 1)
        end
      end
      sorted_dates << nil if movies_by_date.key?(nil)

      sorted_dates.each do |date|
        puts "\n📅 #{date}" if date
        day_movies = movies_by_date[date] || []
        # Sort by time, then cinema name
        sorted_day = day_movies.sort_by do |m|
          [m[:time] ? m[:time] : "zzzz", m[:cinema]]
        end
        sorted_day.each_with_index do |movie, idx|
          puts "  #{idx + 1}. #{movie[:title]} (#{movie[:cinema]})"
          puts "   ⏰ #{movie[:time]}" if movie[:time]
          puts "   🔗 #{movie[:url]}"
          puts ""
        end
        puts ""
      end
    
    # Summary
    total = results.values.sum(&:size)
    puts "=" * 80
    puts "  📊 Total movies found: #{total}"
    results.each do |cinema_name, movies|
      puts "     • #{cinema_name}: #{movies.size}"
    end
    puts "=" * 80
    puts "\n"
  ensure
    scraper.close
  end
end
