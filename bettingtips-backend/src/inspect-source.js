const axios = require('axios');
const cheerio = require('cheerio');

const pages = {
  'BTTS': 'https://www.bettingtips.today/both-teams-to-score-predictions-tips/',
  'OVER_UNDER': 'https://www.bettingtips.today/over-under-predictions-tips/',
  '1X2': 'https://www.bettingtips.today/1x2-betting-tips/'
};

async function inspectPage(name, url) {
  console.log(`\n========== ${name} ==========`);

  try {
    const response = await axios.get(url, {
      timeout: 20000,
      headers: {
        'User-Agent': 'Mozilla/5.0 (compatible; BettingTipsPro/1.0)'
      }
    });

    const $ = cheerio.load(response.data);

    console.log('HTTP status:', response.status);
    console.log('Page title:', $('title').text().trim());

    const selectors = [
      'ul#myUL > li',
      'div.divleague',
      'span.leagueslinks',
      'div.fullgame',
      '.dividehome .teamtip',
      '.divideaway .teamtip',
      'time',
      '.icontip .spantipresult',
      'span.gameexplain',
      'a[itemprop="url"]'
    ];

    console.log('\nSelector counts:');

    for (const selector of selectors) {
      console.log(`${selector}: ${$(selector).length}`);
    }

    const firstMatch = $('div.fullgame').first();

    if (firstMatch.length) {
      console.log('\nFirst match HTML:');
      console.log(firstMatch.html().substring(0, 2500));
    } else {
      console.log('\nNo div.fullgame found.');
    }

  } catch (error) {
    console.log('ERROR:', error.message);
  }
}

async function main() {
  for (const [name, url] of Object.entries(pages)) {
    await inspectPage(name, url);
  }
}

main();
