const axios = require('axios');
const cheerio = require('cheerio');

const SOURCE_URLS = {
  'gg-ng': 'https://www.bettingtips.today/both-teams-to-score-predictions-tips/',
  'over-under': 'https://www.bettingtips.today/over-under-predictions-tips/',
  '1x2': 'https://www.bettingtips.today/1x2-betting-tips/'
};

const cache = new Map();
const CACHE_DURATION = 5 * 60 * 1000;

async function scrapeTips(category, forceRefresh = false) {
  const url = SOURCE_URLS[category];

  if (!url) {
    throw new Error(`Unsupported category: ${category}`);
  }

  const cached = cache.get(category);

  if (
    !forceRefresh &&
    cached &&
    Date.now() - cached.timestamp < CACHE_DURATION
  ) {
    return {
      ...cached.data,
      cached: true
    };
  }

  const response = await axios.get(url, {
    timeout: 20000,
    headers: {
      'User-Agent': 'Mozilla/5.0 (compatible; BettingTipsPro/1.0)'
    }
  });

  const $ = cheerio.load(response.data);
  const tips = [];

  $('ul#myUL > li').each((_, item) => {
    const league =
      $(item).find('div.divleague span.leagueslinks').first().text().trim();

    $(item).find('div.fullgame').each((_, match) => {
      const element = $(match);

      const homeTeam =
        element.find('.dividehome .teamtip').first().text().trim() || 'Unknown';

      const awayTeam =
        element.find('.divideaway .teamtip').first().text().trim() || 'Unknown';

      const timeElement = element.find('time').first();

      const date = timeElement.attr('datetime') || '';
      const timeText = timeElement.text().trim();

      let matchTime = null;

      if (/^\d{4}-\d{2}-\d{2}$/.test(date) &&
          /^\d{1,2}:\d{2}$/.test(timeText)) {
        const [hours, minutes] = timeText.split(':');

        matchTime =
          `${date}T${hours.padStart(2, '0')}:${minutes}:00`;
      }

      const prediction =
        element.find('.icontip .spantipresult').first().text().trim() || '?';

      const tipText = element.find('span.gameexplain').text().trim();

      const ratingMatch = tipText.match(/value rating (\d) stars?/i);
      const confidenceMatch = tipText.match(/confidence (?:of )?(\d+)%/i);

      const rating = ratingMatch ? Number(ratingMatch[1]) : 0;
      const confidence = confidenceMatch ? Number(confidenceMatch[1]) : 0;

      const rawDetailUrl =
        element.find('a[itemprop="url"]').first().attr('href') || '';

      let detailUrl = rawDetailUrl;

      if (rawDetailUrl) {
        try {
          detailUrl = new URL(
            rawDetailUrl,
            'https://www.bettingtips.today'
          ).href;
        } catch {
          detailUrl = '';
        }
      }

      tips.push({
        id: detailUrl || `${homeTeam}-${awayTeam}-${matchTime}`,
        category,
        league,
        homeTeam,
        awayTeam,
        time: matchTime,
        prediction,
        valueRating: rating,
        confidence,
        detailUrl
      });
    });
  });

  const result = {
    category,
    source: 'Betting Tips Today',
    total: tips.length,
    fetchedAt: new Date().toISOString(),
    cached: false,
    tips
  };

  // Keep a previous successful result if a later request fails.
  cache.set(category, {
    timestamp: Date.now(),
    data: result
  });

  return result;
}

module.exports = {
  scrapeTips,
  SOURCE_URLS
};
