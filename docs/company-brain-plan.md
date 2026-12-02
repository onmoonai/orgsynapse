# Orgsynapse — AI-Native Company Brain

**Product vision:** Orgsynapse is a multi-tenant SaaS "company brain" for SMBs. It unifies
scattered company data (accounting, CRM, banking, documents, operations) into a portable
knowledge graph grounded by a canonical business ontology, and exposes it through a
conversational, agentic interface with cited, trustworthy answers.

**Date:** Nov 29, 2026 · **Status:** Planning / pre-build

---

## 1. Context & constraints

| Factor | Answer | Implication |
|---|---|---|
| Purpose | Full context layer: Q&A + agentic actions + relationship analysis | Graph must be first-class, not just vector search |
| Data reality | Client data is scattered across SaaS + files, nothing centralized | Incremental ingestion per source; no data-warehouse prerequisite |
| Product type | Multi-company SaaS (not internal tool) | Vendor-neutral core required; no per-tenant platform lock-in |
| Team | Small full-stack team (3–6 devs) | Boring tech, one primary database, managed services where possible |
| AI setup | Cloud LLM APIs first | Pluggable LLM adapter from day one; self-hosted as premium tier later |
| Markets | US (QuickBooks), UK (Xero), Turkey (Logo/Mikro/Paraşüt, e-Fatura) | Connector abstraction: one interface, per-market adapters |
| Existing base | Rails scaffold (`orgsynapse`), Kamal deploy setup | Rails is the product: UI, orchestration, ingestion jobs |

## 2. Vendor decision: ontology tools

**Decision: vendor-neutral core; NVIDIA Auto Ontology as internal onboarding tooling;
Microsoft Fabric IQ not a foundation — a future client-side integration at most.**

Rationale:

- **Fabric IQ / Foundry IQ** is a platform feature defined *over a client's own OneLake*.
  A multi-tenant product cannot be built on per-tenant Microsoft Fabric. Ontology is also
  still in preview. Possible future selling point: "export orgsynapse ontology into your
  Fabric IQ" for Microsoft-stack clients.
- **NVIDIA Auto Ontology** (Apache 2.0, Python, released Nov 2026, part of Agent Knowledge
  Foundation) generates ontology drafts from client data/docs/metadata. We own the output.
  Use it during client onboarding and domain expansion to draft fast, then have business
  experts refine and certify into *our* portable schema.
- **Portability:** canonical ontology stored in our own format (property-graph schema in
  Postgres; RDF/SHACL export for standards compliance and future integrations).

## 3. Ontology core (v1) — REA-based business core

Pattern: REA (Resources–Events–Agents), the classic accounting ontology, extended for
SMB company knowledge.

**Core entities:**
- **Party** (abstract) → **Person**, **Organization**
  - Roles: Customer, Vendor, Employee, Bank (counterparty resolution is THE killer feature)
- **Transaction** (economic event) → SalesInvoice, PurchaseInvoice, BankTransaction
  - amount, currency, date, status, counterparties, line items
- **Item / Product**
- **Project** (links deals, invoices, people, documents)
- **Document** (any source file/email/note, linked to parties & transactions)
- **Deal / Opportunity** (CRM origin)
- **Account** (bank account / ledger account)

**Core relationships:**
`Party—engaged_in—Transaction`, `Party—participates_in—Project`,
`Deal—billed_as—SalesInvoice`, `Transaction—settled_by—BankTransaction`,
`Document—about—Party/Transaction/Project`, `Person—works_on—Project`

**Principles:**
1. One canonical schema, versioned and exported (RDF/SHACL).
2. Per-client extensions allowed (custom entity types, custom properties) but core types
   are shared across all clients → connectors and retrieval logic stay reusable.
3. Business experts certify the ontology; the graph records **provenance** for every node
   (source system, sync timestamp, confidence).

## 4. Architecture

```
┌────────────────────────────────────────────────────────────┐
│ Rails app (orgsynapse) — product                           │
│  • Chat UI (answers w/ citations to source systems)        │
│  • Admin: connectors, entity-review queue, ontology editor │
│  • Agent orchestration (actions: drafts, reports, tasks)   │
│  • Multi-tenant auth, permissions, audit log                │
├────────────────────────────────────────────────────────────┤
│ Retrieval: hybrid GraphRAG                                  │
│  • graph traversal (multihop, SQL/AGE over Postgres)        │
│  • vector search (pgvector) over entities + doc chunks      │
├────────────────────────────────────────────────────────────┤
│ Company Knowledge Graph — Postgres (+ Apache AGE) + pgvector│
│  • tenant-partitioned, provenance-tracked                  │
├────────────────────────────────────────────────────────────┤
│ Canonical ontology layer (portable schema, versioned,      │
│  RDF/SHACL export) — drafted via Auto Ontology, certified  │
├────────────────────────────────────────────────────────────┤
│ Python sidecar services                                     │
│  • Auto Ontology bootstrap (onboarding pipeline)           │
│  • Embeddings, entity resolution (rules + similarity + ML) │
│  • LLM adapter (OpenAI/Anthropic first; self-hosted later)  │
├────────────────────────────────────────────────────────────┤
│ Ingestion (Rails background jobs, per-connector)            │
│  • US: QuickBooks Online API, Stripe, HubSpot               │
│  • UK: Xero API, bank CSV/CAMT.53 feeds                     │
│  • TR: Logo/Mikro/Paraşüt APIs, e-Fatura UBL-TR XML,       │
│    MT940/CAMT bank files                                    │
│  • Generic: Drive/SharePoint folder watchers, CSV import   │
└────────────────────────────────────────────────────────────┘
```

**Key design calls:**
- **Postgres-first** (AGE for graph, pgvector for semantic search). One DB keeps ops
  simple for a small team. Escape hatch: Neo4j if multihop query needs outgrow AGE.
- **Connector abstraction:** one `AccountingConnector` / `CRMConnector` / `BankFeed`
  interface; market adapters map their schemas onto the canonical ontology. A new market
  = a new adapter, not a new product.
- **Entity resolution as a product surface:** a human-review queue in Rails where
  "Acme Ltd (Xero)", "ACME INC (QBO)", "ACME (bank feed)" become one Party with rules
  learned per client. Budget ~40% of effort here.
- **LLM adapter:** all model calls behind one interface; per-client provider config;
  design now for EU-hosted / self-hosted premium tier.

## 5. Phases

**Phase 0 — Foundations (weeks 1–2)**
- Multi-tenant Rails skeleton: auth, tenant scoping, audit log, connector credential vault
- Postgres + AGE + pgvector provisioning; canonical ontology v0 (Parties, Transactions)
- LLM adapter + basic chat scaffolding (no retrieval yet)

**Phase 1 — Finance + CRM core (weeks 3–8)**
- QuickBooks Online + Xero connectors (invoices, customers, vendors, accounts)
- One bank feed (CAMT/CSV) + Stripe
- HubSpot/Pipedrive deals
- Party + Transaction graph populated per client; provenance from day one
- Hybrid retrieval over the graph; chat answers with citations
- **Demo question:** "Which customers slowed their payments this quarter, and what's our
  total exposure per account?"

**Phase 2 — Entity resolution (weeks 9–12)**
- Cross-source Party resolution (rules + embeddings + fuzzy)
- Human-review queue; per-client learned rules
- Auto Ontology integration into onboarding: draft → expert refinement → deploy
- **Demo question:** "Everything we know about ACME across CRM, invoices, and bank."

**Phase 3 — Documents & ops knowledge (weeks 13–18)**
- Drive/SharePoint/email ingestion, chunking, doc→entity linking
- Document-aware Q&A grounded in the graph
- First agentic actions: draft dunning email, monthly account summary, reconcile suggestion

**Phase 4 — Turkey market + HR (weeks 19–24)**
- Logo/Paraşüt connector, e-Fatura UBL-TR ingestion, MT940 bank import
- HR data (permissioned, GDPR-sensitive, role-gated)
- Agentic actions GA; pluggable LLM tiers (cloud / EU-hosted / self-hosted)

## 6. Risks & mitigations

| Risk | Mitigation |
|---|---|
| Entity resolution quality makes or breaks trust | Human review queue from day one; measure precision per client |
| Ontology scope creep (clients want everything) | Canonical core is fixed; extensions are additive, never core rewrites |
| HR/financial data privacy across markets | Per-tenant data residency options; LLM adapter tiers; DPA-first onboarding |
| AGE/graph-on-Postgres limits multihop queries | Design queries against a thin graph interface; Neo4j as escape hatch |
| Vendor ontology hype (Fabric IQ GA shifts, Auto Ontology changes) | Portable schema + RDF export = swappable; vendors are accelerants, not foundations |
| Multi-market connector cost | Strict connector abstraction; add markets only through adapters |

## 7. Open questions

1. Pricing model (per-seat, per-connector, per-domain?) — affects multi-tenant isolation level
2. Which accounting connector ships first in TR (Logo vs Paraşüt vs Mikro) — depends on first real client
3. e-Fatura ingestion depth: metadata only vs full UBL-TR line items
4. When to introduce Neo4j evaluation checkpoint (end of Phase 1?)
5. Design partner: first real client in which market to co-build Phase 1 with?
