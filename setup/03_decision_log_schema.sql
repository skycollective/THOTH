-- ============================================================
-- STEP 3 — Decision Log Schema
-- Run in Supabase SQL Editor
-- ============================================================

CREATE TABLE IF NOT EXISTS decision_log (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  decision TEXT NOT NULL,          -- What was decided
  context TEXT,                    -- Situation, constraints, stakes
  options_considered TEXT,         -- Alternatives that were on the table
  reasoning TEXT,                  -- Why this choice was made
  advisor_lens TEXT,               -- Perspectives applied (stoic, contrarian, etc.)
  biases_flagged TEXT[],           -- Cognitive biases detected
  confidence INTEGER               -- Self-assessed confidence 1-10
    CHECK (confidence BETWEEN 1 AND 10),
  domain TEXT,                     -- work / relationship / health / finance / project / life
  outcome TEXT,                    -- Filled in later during review
  outcome_rating INTEGER           -- How did it go? 1-5
    CHECK (outcome_rating BETWEEN 1 AND 5),
  reviewed_at TIMESTAMPTZ,
  open_brain_id UUID,              -- Link to corresponding Open Brain thought
  tags TEXT[]
);

-- Auto-update timestamps
CREATE TRIGGER decision_log_updated
  BEFORE UPDATE ON decision_log
  FOR EACH ROW
  EXECUTE FUNCTION update_life_engine_updated_at();

-- Row Level Security
ALTER TABLE decision_log ENABLE ROW LEVEL SECURITY;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.decision_log TO service_role;

-- Indexes
CREATE INDEX IF NOT EXISTS idx_decision_log_created ON decision_log(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_decision_log_domain ON decision_log(domain);
CREATE INDEX IF NOT EXISTS idx_decision_log_unreviewed ON decision_log(reviewed_at) WHERE reviewed_at IS NULL;
CREATE INDEX IF NOT EXISTS idx_decision_log_tags ON decision_log USING gin(tags);
CREATE INDEX IF NOT EXISTS idx_decision_log_biases ON decision_log USING gin(biases_flagged);

-- Verification
SELECT table_name FROM information_schema.tables WHERE table_name = 'decision_log';
