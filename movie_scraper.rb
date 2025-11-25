#!/usr/bin/env ruby

require 'selenium-webdriver'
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
      movies.each_with_index do |movie, index|
        puts "\n#{index + 1}. #{movie[:title]}"
        puts "   📅 #{movie[:date]}" if movie[:date]
        puts "   🔗 #{movie[:url]}"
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
    
    # Print results
    results.each do |cinema_name, movies|
      scraper.print_results(cinema_name, movies)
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
