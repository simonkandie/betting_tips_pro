require('dotenv').config();

const { scrapeTips, SOURCE_URLS } = require('./services/scraper');
const { upsertTips } = require('./services/supabaseService');

async function main() {
  console.log('\nStarting Supabase predictions import...\n');

  let failedCategories = 0;

  for (const category of Object.keys(SOURCE_URLS)) {
    try {
      console.log(`Fetching ${category}...`);

      // Always fetch fresh predictions.
      const result = await scrapeTips(category, true);

      if (!result || !Array.isArray(result.tips)) {
        throw new Error('Scraper returned an invalid result.');
      }

      console.log(`Scraped: ${result.tips.length} predictions`);

      const validTips = result.tips.filter(
        tip =>
          tip.detailUrl &&
          tip.homeTeam &&
          tip.awayTeam &&
          tip.prediction
      );

      if (validTips.length === 0) {
        throw new Error(
          'No valid predictions found. Existing database records were left untouched.'
        );
      }

      console.log(`Valid predictions: ${validTips.length}`);

      const saved = await upsertTips(
        category,
        validTips,
        result.source
      );

      if (saved !== validTips.length) {
        throw new Error(
          `Expected to save ${validTips.length}, but saved ${saved}.`
        );
      }

      console.log(`Saved/updated: ${saved} predictions`);
      console.log(`Category ${category}: SUCCESS\n`);

    } catch (error) {
      failedCategories++;

      console.error(`Category ${category}: FAILED`);
      console.error(error.message);
    }
  }

  if (failedCategories > 0) {
    throw new Error(`${failedCategories} category import(s) failed.`);
  }

  console.log('All category imports completed successfully.');
}

main().catch(error => {
  console.error('\nImport process failed:', error.message);
  process.exitCode = 1;
});