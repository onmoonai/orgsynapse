# Orgsynapse

**The company brain for SMBs.** Orgsynapse unifies scattered company data —
accounting, CRM, bank feeds, documents — into a portable knowledge graph
grounded by a canonical business ontology, and lets you talk to it.

> Architecture and roadmap: [`docs/company-brain-plan.md`](docs/company-brain-plan.md)

## What's built (Phase 0 + a slice of Phase 1)

| Capability | Where |
|---|---|
| Multi-tenant skeleton (companies, users, session auth, audit log) | `app/models/`, `app/controllers/` |
| Canonical REA-style ontology (Party, EconomicEvent, Deal, Document, Item, Account) | `app/models/` |
| Provenance on every node (source system, external id, sync time, confidence) | `app/models/concerns/provenance.rb` |
| Connector abstraction + CSV bank feed adapter (idempotent sync) | `app/services/connectors/` |
| Entity resolution: duplicate detection + human review queue + safe merges | `app/services/entity_resolution/`, `app/controllers/entity_match_suggestions_controller.rb` |
| LLM adapter (OpenAI now, offline Fake provider, pluggable per client later) | `app/services/llm/` |
| Grounded chat with citations back to source systems | `app/services/retrieval/`, `app/views/conversations/` |

Ontology tools strategy (see the plan): **vendor-neutral core** — NVIDIA
Auto Ontology is used as an onboarding accelerator, not a platform; Microsoft
Fabric IQ is a future client-side integration, not a foundation.

## Setup

```bash
bin/setup            # or: bundle install && bin/rails db:prepare db:seed
bin/rails server
```

Requires PostgreSQL. Sign in to the demo company:

```
http://localhost:3000/sign_in
owner@demo.orgsynapse.dev / demo1234
```

## Environment

| Variable | Purpose |
|---|---|
| `OPENAI_API_KEY` | Enables the OpenAI answer provider (unset ⇒ offline Fake provider) |
| `LLM_PROVIDER` | `openai` or `fake` (default: auto-detect) |
| `LLM_MODEL` | Model override (default: `gpt-4o-mini`) |
| `ORGSYNAPSE_DATABASE_URL` | Production database (Kamal) |

## The demo flow

1. **Dashboard** — receivables, payables, parties, pending reviews.
2. **Connectors → CSV bank feed** — upload any CSV with
   `date, description, amount, counterparty, reference` and watch it sync
   idempotently into the graph with provenance.
3. **Review queue** — accept the suggested merge of "Fabrikam Logistics" /
   "Fabrikam Logistics Ltd." (one came from Xero, the other from HubSpot).
4. **Chat** — ask *"What do we know about Fabrikam?"* and get an answer with
   citations showing which source systems it came from.

## Tests

```bash
bin/rails test
```

## Roadmap

Phase 1: QuickBooks Online + Xero adapters · Phase 2: embedding-based entity
resolution · Phase 3: document ingestion + agentic actions · Phase 4:
Logo/e-Fatura (TR) connector, HR (permissioned), self-hosted LLM tier.
