# AI Voice Receptionist for Barbershops 💈📞

An AI-powered phone receptionist for barbershops, built on n8n, Vapi, Claude, and
Google Calendar — part of a larger multi-agent ecosystem (voice, WhatsApp, and
competitor monitoring) built with a team, targeting local barbershops in Berlin,
Germany.

## The Problem

Barbershops lose bookings to missed calls, language barriers, and after-hours
inquiries. Berlin barbershops especially serve a multilingual customer base —
staff fluent in German/English often struggle with Turkish, Arabic, or Russian
speaking customers, and vice versa.

## What This Does

A customer calls the shop. An AI voice agent answers immediately, in whichever
language the customer speaks (German/English, with fluency in additional
languages), and can:
- Answer FAQs (pricing, hours, parking, accessibility, payment methods)
- Check real-time appointment availability against Google Calendar
- Book, reschedule, or cancel appointments
- Take a message for the owner when it can't help directly
- Be used as a **live in-call transfer target** — staff mid-conversation with a
  customer they can't understand can transfer the call directly to the AI

## Architecture

```
Customer Call
     │
     ▼
  Vapi.ai  (speech-to-text, LLM turn-taking, text-to-speech)
     │  function/tool calls
     ▼
  n8n  (business logic, webhooks)
     │
     ├──► Postgres/Supabase (customers, bookings, services, FAQ)
     └──► Google Calendar (real-time availability + event creation)
```

**Why this architecture:** n8n orchestrates business logic reliably but isn't
built for real-time audio streaming, so voice handling is delegated to Vapi,
which calls back into n8n as tools/functions whenever it needs to actually
check availability, book an appointment, or look up shop info.

## Tech Stack

- **Voice AI**: Vapi.ai (orchestration), Deepgram Nova-3 (multilingual
  speech-to-text with code-switching), ElevenLabs (multilingual text-to-speech)
- **LLM**: Claude (Anthropic)
- **Automation/Orchestration**: n8n
- **Database**: Postgres (Supabase, EU-hosted for GDPR compliance)
- **Calendar**: Google Calendar API

## Key Engineering Challenges Solved

- **Payload shape mismatches**: Vapi's dashboard test tool sends a flat JSON
  payload, while real phone calls send a nested structure — all extraction
  logic handles both without breaking.
- **Multilingual voice quality**: discovered that "multilingual mode" on a TTS
  model preserves the original voice's native accent rather than eliminating
  it — fixed by selecting an actually native German-speaking voice rather than
  relying on multilingual mode alone.
- **Silent failure prevention**: replaced error-swallowing node settings with
  explicit validation and thrown errors, so broken logic surfaces immediately
  during testing instead of reporting false "success."
- **Zero-item chain breaks**: n8n workflows halt silently when a node returns
  zero items (e.g. no existing calendar events); fixed with "Always Output
  Data" to keep downstream availability-calculation logic running correctly.

## Status

MVP functional end-to-end: real phone calls can check availability, book
appointments (writing to Postgres + creating real Google Calendar events), ask
FAQs answered via Claude + a shop-specific knowledge base, and leave messages
for the owner when needed.

## Team

Built as part of a multi-agent barbershop automation suite — this repo covers
the voice/call layer. Companion systems (WhatsApp agent, competitor monitoring
agent) built by teammates, integrated through a shared Postgres schema.

n8n Workflows;
<img width="1863" height="580" alt="image" src="https://github.com/user-attachments/assets/6bcc1803-713f-4b2f-9b2b-f58c175da35f" />
<img width="1867" height="502" alt="image" src="https://github.com/user-attachments/assets/8e0300ae-1b26-49ee-b765-e2b336b58d52" />
<img width="1866" height="500" alt="image" src="https://github.com/user-attachments/assets/a726d47c-e67b-4528-9b28-7840eb1e452b" />
<img width="1865" height="552" alt="image" src="https://github.com/user-attachments/assets/f94d24cb-8bc2-45f3-9a03-dd5e0c04dd55" />

Vapi Dashboard ;
<img width="1892" height="911" alt="image" src="https://github.com/user-attachments/assets/b73b8968-8644-4c53-a865-84097eb9adab" />


