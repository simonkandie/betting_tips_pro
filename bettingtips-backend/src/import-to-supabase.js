require('dotenv').config();

const { scrapeTips, SOURCE_URLS } = require('./services/scraper');
const { upsertTips } = require('./services/supabaseService');

async function main() {
  console.log('\nStarting Supabase predictions import...\n');

  for (const category of Object.keys(SOURCE_URLS)) {
    try {
      console.log(`Fetching ${category}...`);

      const result = await scrapeTips(category);

      if (!result || !Array.isArray(result.tips)) {
        throw new Error('Scraper returned an invalid result');
      }

      console.log(`Scraped: ${result.tips.length} predictions`);

      const saved = await upsertTips(
        category,
        result.tips,
        result.source
      );

      console.log(`Saved/updated: ${saved} predictions`);
      console.log(`Category ${category}: SUCCESS\n`);

    } catch (error) {
      console.error(`Category ${category}: FAILED`);
      console.error(error.message);
      process.exitCode = 1;
    }
  }

  console.log('Import process finished.');
}

main();
