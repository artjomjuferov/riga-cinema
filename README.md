# Movie Scraper for Latvian Cinemas

A Ruby console script that scrapes movie listings from three popular Latvian cinema websites:

- **Kinobize.lv** - https://www.kinobize.lv/lv/repertuars/viss-repertuars
- **Splendid Palace** - https://www.splendidpalace.lv/lv?all=true
- **Kinogalerija.lv** - https://www.kinogalerija.lv/index.php/lv/sodien-2

## Features

✨ **Modular Architecture** - Each cinema has its own scraper class
💾 **Smart Caching** - Saves HTML pages and reuses them until midnight
⚡ **Fast Execution** - Cached data loads instantly
🎯 **Clean Output** - Shows cache status for each scraper

## Prerequisites

- Ruby (2.7 or higher)
- Chrome or Chromium browser installed
- Bundler gem

## Installation

1. Install dependencies:
```bash
bundle install
```

## Usage

Run the scraper:
```bash
ruby movie_scraper.rb
```

The script will:
1. Launch a headless Chrome browser
2. Check cache for each cinema (valid until midnight)
3. Fetch fresh data if cache is missing or from previous day
4. Extract movie titles and links
5. Display results in the console

## Output Format

The script outputs:
- Cinema name
- Cache status (✓ Retrieved from cache or ↓ Fetching fresh data...)
- List of movies with titles
- Direct links to each movie's page
- Summary of total movies found

## Architecture

```
dynamic-whirlpool/
├── movie_scraper.rb          # Main orchestrator
├── cache/                    # HTML cache directory (auto-created)
└── scrapers/
    ├── base_scraper.rb       # Base class with caching logic
    ├── kinobize_scraper.rb   # Kinobize scraper
    ├── splendid_palace_scraper.rb  # Splendid Palace scraper
    └── kinogalerija_scraper.rb     # Kinogalerija scraper
```

## How It Works

The scraper uses:
- **Selenium WebDriver** - For browser automation (handles JavaScript-heavy sites)
- **Nokogiri** - For HTML parsing
- **Headless Chrome** - Runs without opening a visible browser window
- **File-based Caching** - Stores HTML pages with 7-day expiration

## Caching

- HTML pages are saved to the `cache/` directory
- Cache expires at midnight each day (not 24 hours from creation)
- Expired cache files are automatically deleted
- Cache keys are MD5 hashed for safe filenames

## Troubleshooting

If you encounter errors:

1. **Chrome driver issues**: Make sure Chrome/Chromium is installed
2. **Timeout errors**: Some websites may be slow; the script waits 2 seconds per page
3. **No movies found**: The website structure may have changed; check the selectors in the code
4. **Cache issues**: Delete the `cache/` directory to force fresh data

## Notes

- The script runs in headless mode (no visible browser window)
- It includes a User-Agent header to avoid being blocked
- Duplicate movies are automatically filtered out
- Cache reduces load on cinema websites and speeds up repeated runs
