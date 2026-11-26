const express = require('express');
const supabase = require('../config/supabase');
const { SOURCE_URLS } = require('../services/scraper');

const router = express.Router();

router.get('/:category', async (req, res) => {
  const { category } = req.params;

  if (!SOURCE_URLS[category]) {
    return res.status(404).json({
      error: 'Unknown prediction category',
      supportedCategories: Object.keys(SOURCE_URLS)
    });
  }

  try {
    const offset = Math.max(0, Number(req.query.offset) || 0);
    const requestedLimit = Number(req.query.limit) || 100;
    const limit = Math.min(500, Math.max(1, requestedLimit));
    const from = offset;
    const to = offset + limit - 1;

    const { data, error, count } = await supabase
      .from('tips')
      .select('*', { count: 'exact' })
      .eq('category', category)
      .order('match_time', { ascending: true })
      .range(from, to);

    if (error) {
      throw new Error(`Supabase read failed: ${error.message}`);
    }

    const result = {
      category,
      source: 'Betting Tips Today',
      total: count,
      fetchedAt: data?.[0]?.fetched_at || null,
      tips: (data || []).map(row => ({
        id: row.id,
        category: row.category,
        league: row.league,
        homeTeam: row.home_team,
        awayTeam: row.away_team,
        time: row.match_time,
        prediction: row.prediction,
        valueRating: row.value_rating,
        confidence: row.confidence,
        detailUrl: row.detail_url
      }))
    };

    return res.json({
      ...result,
      pagination: {
        offset,
        limit,
        total: result.total,
        hasMore: offset + limit < result.total
      }
    });
  } catch (error) {
    console.error(`Scraping error (${category}):`, error.message);

    return res.status(502).json({
      error: 'Could not retrieve predictions',
      message: error.message
    });
  }
});

module.exports = router;
