const supabase = require('../config/supabase');

async function upsertTips(category, tips, source = 'Betting Tips Today') {
  if (!Array.isArray(tips) || tips.length === 0) {
    return 0;
  }

  const now = new Date().toISOString();

  const rows = tips
    .filter(tip => tip.detailUrl && tip.homeTeam && tip.awayTeam && tip.prediction)
    .map(tip => ({
      category,
      league: tip.league || null,
      home_team: tip.homeTeam,
      away_team: tip.awayTeam,
      match_time: tip.time || null,
      prediction: tip.prediction,
      value_rating: Number(tip.valueRating) || 0,
      confidence: Number(tip.confidence) || 0,
      detail_url: tip.detailUrl,
      source,
      fetched_at: now,
      updated_at: now
    }));

  let saved = 0;

  for (let i = 0; i < rows.length; i += 100) {
    const batch = rows.slice(i, i + 100);

    const { data, error } = await supabase
      .from('tips')
      .upsert(batch, {
        onConflict: 'category,detail_url'
      })
      .select('id');

    if (error) {
      throw new Error(`Supabase save failed: ${error.message}`);
    }

    saved += data.length;
  }

  return saved;
}

async function getTips(category, limit = 100, offset = 0) {
  const { data, error, count } = await supabase
    .from('tips')
    .select('*', { count: 'exact' })
    .eq('category', category)
    .order('match_time', { ascending: true })
    .range(offset, offset + limit - 1);

  if (error) {
    throw new Error(`Supabase read failed: ${error.message}`);
  }

  return {
    total: count,
    tips: data
  };
}

module.exports = {
  upsertTips,
  getTips
};
