Shared patterns: see `../SHARED/` for WhatsApp/tegeram/chat UX rules, stack decisions, and GDPR patterns.
The UX rules section below was the source for `../SHARED/whatsapp_ux.md`.

## What this project is

THOT is Abhinav's personal life management AI — a proactive assistant built on the Open Brain (OB1) architecture. Uses the Life Engine recipe: a self-improving loop that sends Telegram briefings based on calendar, habits, and memory in Supabase. Gets smarter each week by observing what Abhinav actually uses.

## Tech stack

OB1 MCP server (Deno Edge Function on Supabase) · Claude Sonnet via Claude Code /loop · OpenRouter (embeddings: text-embedding-3-small) · Supabase (PostgreSQL + pgvector) · Google Calendar MCP · Telegram (Claude Code Channels plugin)

## Active project path

C:\Users\abhinav.agarwal\OneDrive - talan.com\Bureau\Claude Project\PROJECTS\THOT\

## Current status & next steps

Setup phase — waiting on: Supabase project + SQL schemas, OB1 Edge Function deployment, Google Calendar MCP, Telegram bot creation.
Skill file: ~/.claude/skills/life-engine/SKILL.md (done)
Permissions: ~/.claude/settings.json (done)

## Key decisions already made

- Telegram over Discord (simpler, already on phone)
- Claude Code Channels plugin (no custom bridge server)
- Paris timezone (48.85, 2.35) and French UX for all messages
- Life Engine SQL schemas in THOT/setup/ folder


## 



### 1 — One question per message


### 2 — Echo + confirm before moving on


### 3 — Minimal valid answer set

### 4 — Voice / Whisper tolerance

### 5 — Progress signal

### 6 — Graceful re-ask on bad input


### 8 — Conversational tone
