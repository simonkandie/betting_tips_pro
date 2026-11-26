CREATE TABLE IF NOT EXISTS public.tips (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    category TEXT NOT NULL CHECK (
        category IN ('gg-ng', 'over-under', '1x2')
    ),

    league TEXT,
    home_team TEXT NOT NULL,
    away_team TEXT NOT NULL,

    match_time TIMESTAMP WITHOUT TIME ZONE,

    prediction TEXT NOT NULL,

    value_rating INTEGER DEFAULT 0 CHECK (
        value_rating BETWEEN 0 AND 5
    ),

    confidence INTEGER DEFAULT 0 CHECK (
        confidence BETWEEN 0 AND 100
    ),

    detail_url TEXT NOT NULL,

    source TEXT DEFAULT 'Betting Tips Today',

    fetched_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),

    UNIQUE (category, detail_url)
);

-- Improve category and match-time queries
CREATE INDEX tips_category_match_time_idx
ON public.tips (category, match_time);

-- Improve confidence-based filtering
CREATE INDEX tips_confidence_idx
ON public.tips (confidence DESC);

-- Enable Row Level Security
ALTER TABLE public.tips ENABLE ROW LEVEL SECURITY;

-- Allow the Flutter application to read predictions
GRANT SELECT ON public.tips TO anon, authenticated;

CREATE POLICY "Public can read tips"
ON public.tips
FOR SELECT
TO anon, authenticated
USING (true);
