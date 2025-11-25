require 'selenium-webdriver'
require 'nokogiri'
require 'fileutils'
require 'digest'

module Scrapers
  class BaseScraper
    attr_reader :driver
    CACHE_DIR = 'cache'

    def initialize(driver)
      @driver = driver
      ensure_cache_dir
    end

    def scrape
      raise NotImplementedError, "Subclasses must implement the scrape method"
    end

    def cinema_name
      raise NotImplementedError, "Subclasses must implement the cinema_name method"
    end

    protected

    def parse_html
      Nokogiri::HTML(@driver.page_source)
    end

    def build_full_url(href, base_url)
      href.start_with?('http') ? href : "#{base_url}#{href}"
    end

    # Get HTML from cache or fetch fresh
    def get_html(url, cache_key)
      if cached_html = load_from_cache(cache_key)
        puts "   ✓ Retrieved from cache"
        cached_html
      else
        puts "   ↓ Fetching fresh data..."
        @driver.get(url)
        sleep(2) # Wait for page to load
        html = @driver.page_source
        save_to_cache(cache_key, html)
        html
      end
    end

    private

    def ensure_cache_dir
      FileUtils.mkdir_p(CACHE_DIR) unless Dir.exist?(CACHE_DIR)
    end

    def cache_file_path(cache_key)
      # Use MD5 hash of cache_key to create a safe filename
      filename = Digest::MD5.hexdigest(cache_key)
      File.join(CACHE_DIR, "#{filename}.html")
    end

    def load_from_cache(cache_key)
      file_path = cache_file_path(cache_key)
      
      return nil unless File.exist?(file_path)
      
      # Check if cache is from today (expires at midnight)
      file_date = File.mtime(file_path).to_date
      today = Time.now.to_date
      
      if file_date == today
        File.read(file_path)
      else
        # Cache expired (from previous day), delete it
        File.delete(file_path)
        nil
      end
    end

    def save_to_cache(cache_key, html)
      file_path = cache_file_path(cache_key)
      File.write(file_path, html)
    end
  end
end
