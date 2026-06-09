-- ============================================================
-- STEP 1 of 2 — OB1 Base Schema
-- Run this FIRST in Supabase SQL Editor
-- ============================================================

-- 1. Enable vector extension (also do this via Database > Extensions UI)
-- create extension if not exists vector;

-- 2. Thoughts table
create table thoughts (
  id uuid default gen_random_uuid() primary key,
  content text not null,
  embedding vector(1536),
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create index on thoughts using hnsw (embedding vector_cosine_ops);
create index on thoughts using gin (metadata);
create index on thoughts (created_at desc);

create or replace function update_updated_at()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

create trigger thoughts_updated_at
  before update on thoughts
  for each row
  execute function update_updated_at();

-- 3. Semantic search function
create or replace function match_thoughts(
  query_embedding vector(1536),
  match_threshold float default 0.7,
  match_count int default 10,
  filter jsonb default '{}'::jsonb
)
returns table (
  id uuid,
  content text,
  metadata jsonb,
  similarity float,
  created_at timestamptz
)
language plpgsql
as $$
begin
  return query
  select
    t.id,
    t.content,
    t.metadata,
    1 - (t.embedding <=> query_embedding) as similarity,
    t.created_at
  from thoughts t
  where 1 - (t.embedding <=> query_embedding) > match_threshold
    and (filter = '{}'::jsonb or t.metadata @> filter)
  order by t.embedding <=> query_embedding
  limit match_count;
end;
$$;

-- 4. Row Level Security
alter table thoughts enable row level security;

create policy "Service role full access"
  on thoughts
  for all
  using (auth.role() = 'service_role');

-- 5. Grant permissions
grant select, insert, update, delete on table public.thoughts to service_role;

-- 6. Deduplication fingerprint
ALTER TABLE thoughts ADD COLUMN IF NOT EXISTS content_fingerprint TEXT;

CREATE UNIQUE INDEX IF NOT EXISTS idx_thoughts_fingerprint
  ON thoughts (content_fingerprint)
  WHERE content_fingerprint IS NOT NULL;

CREATE OR REPLACE FUNCTION upsert_thought(p_content TEXT, p_payload JSONB DEFAULT '{}')
RETURNS JSONB AS $$
DECLARE
  v_fingerprint TEXT;
  v_existing_id UUID;
  v_result JSONB;
BEGIN
  v_fingerprint := encode(digest(p_content, 'sha256'), 'hex');

  SELECT id INTO v_existing_id
  FROM thoughts
  WHERE content_fingerprint = v_fingerprint;

  IF v_existing_id IS NOT NULL THEN
    UPDATE thoughts
    SET metadata = metadata || (p_payload - 'embedding'),
        updated_at = now()
    WHERE id = v_existing_id;
    v_result := jsonb_build_object('id', v_existing_id, 'action', 'merged');
  ELSE
    INSERT INTO thoughts (content, embedding, metadata, content_fingerprint)
    VALUES (
      p_content,
      (p_payload->>'embedding')::vector,
      p_payload - 'embedding',
      v_fingerprint
    )
    RETURNING jsonb_build_object('id', id, 'action', 'inserted') INTO v_result;
  END IF;

  RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Verify: should show table "thoughts"
SELECT table_name FROM information_schema.tables WHERE table_name = 'thoughts';
