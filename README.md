# RAG Chat & Document Processing (CFML)

Inspired by the talk of Abdul Raheem in CFCamp 2025: "How to Train your RAG".

## Overview
A ColdFusion/Lucee Retrieval-Augmented Generation (RAG) app to ingest knowledge from uploaded files and scraped websites, store embeddings in PostgreSQL (pgvector), and chat with that knowledge through OpenAI.

## What it does
- Upload PDFs/DOCs → extract text, chunk (~500 words), embed, index in Postgres.
- Scrape websites or sitemaps → clean body text, chunk, embed, index.
- Ask questions in chat → retrieves closest chunks via pgvector and prompts the LLM with them.
- Export chunks to CSV and reset data when needed.

## Example Use Cases
- Research: collect references, then ask targeted questions across sources.
- Education: answer questions from notes, slides, and curated links.
- Legal: search internal memos, precedents, and regulations for quick context.
- Writing & Blogs: draft articles using your ingested corpus.
- Enterprise Knowledge: internal FAQ/KB, onboarding, support playbooks, and SOPs.
- Compliance & Policy: centralize policies and ask policy Q&A with attributions.
- Documentation: ingest READMEs/guides and chat with your docs.

## How to use (task1–task6)
- task1) Install runtime
  - Install latest Lucee (or run via CommandBox).
  - Ensure Java is available on PATH (used for Apache Tika).
- task2) Set up PostgreSQL + pgvector
  - Enable pgvector in your database:
    ```sql
    CREATE EXTENSION vector;
    ```
  - Windows users can use precompiled pgvector binaries: https://github.com/andreiramani/pgvector_pgsql_windows
  - Run `schema.sql` from this project to create tables/indexes.
- task3) Configure datasource and API key
  - Create a DSN named `ragdb` (Postgres) in your CF/Lucee admin.
  - In `Application.cfc`, set `application.apiKey` to your OpenAI API key (prefer environment/secret store for production).
  - Paths (`uploads`, `libs`, `tikaJar`) are centralized in `application.paths`.
- task4) Start the server
  - With CommandBox (recommended):
    ```bash
    box server start
    ```
    Optionally: `box server start cfengine=lucee@6`
- task5) Ingest content
  - Upload: go to `/cfml/upload.cfm` and upload PDFs/DOCs.
  - Scrape: go to `/cfml/scrape_import.cfm` and enter URLs or a sitemap URL.
  - Check `/cfml/dashboard.cfm` for status and export CSV.
- task6) Chat with your data
  - Open `index.cfm`, ask questions, and get answers grounded in your ingested chunks.

## Routes
- Chat: `/index.cfm`
- Upload: `/cfml/upload.cfm`
- Scrape & Import: `/cfml/scrape_import.cfm`
- Dashboard: `/cfml/dashboard.cfm`
- Reset (dangerous): `/cfml/reset.cfm`

## Reset
- Visit `/cfml/reset.cfm` → confirm to delete all records (`rag_chunks`, `uploaded_files`) and clear files in `uploads/`.

## Notes & Tips
- Protect admin pages (upload, scrape, dashboard, reset) with authentication in production.
- Increase timeouts or use background jobs for large documents.
- Consider enabling citations and chunk attribution in responses as a future enhancement.

## Credits
- Inspired by Abdul Raheem’s talk at CFCamp 2025: "How to Train your RAG".
- Libraries: Apache Tika (text extraction), Jsoup (web scraping).
- Storage & search: PostgreSQL + pgvector.
- LLM API: OpenAI.

## Disclaimer
This code is for educational purposes only. No warranty or guarantees of fitness for a particular purpose. Use at your own risk.

I will improve the UX in future. If you find bugs or want to discuss additional use cases, please open an issue or reach out.
