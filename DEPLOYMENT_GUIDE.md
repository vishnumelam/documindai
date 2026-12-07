# DocuMind AI deployment (local first, cloud readiness)

This deployment branch adds a Windows-friendly local Docker stack without changing the existing RAG implementation.

## What the local stack runs

- React/Vite frontend, built into Nginx
- FastAPI backend
- Qdrant with a persistent Docker volume
- PostgreSQL 16 with a persistent Docker volume
- Uploaded PDFs in a persistent Docker volume
- Ollama running natively on Windows, accessed from the backend container

The current application code calls Ollama for both generation and embeddings. The OpenAI provider file is explicitly a placeholder; it is not a working cloud provider. PostgreSQL is provisioned for the existing architecture, but do not assume application metadata is stored there until the code's persistence layer is implemented and verified.

## Windows setup (no VS Code required)

1. Install Docker Desktop for Windows and Git for Windows.
2. Install Ollama for Windows from https://ollama.com/download.
3. Open PowerShell in this repository folder and run:

   ```powershell
   Copy-Item .env.local.example .env.local
   ```

4. In a separate PowerShell window, download the existing models:

   ```powershell
   ollama pull qwen3:4b
   ollama pull nomic-embed-text
   ```

5. Double-click `start-documind.bat`.
6. Open http://localhost:8080.

The API documentation is available at http://localhost:8080/api/docs.

To stop the application, double-click `stop-documind.bat`. To inspect containers, double-click `status-documind.bat`.

Equivalent commands:

```powershell
docker compose -f docker-compose.local.yml up -d --build
docker compose -f docker-compose.local.yml ps
docker compose -f docker-compose.local.yml logs -f backend
docker compose -f docker-compose.local.yml stop
```

Do not run `docker compose down -v` unless you intentionally want to delete all local database, vector, and uploaded-file volumes. Use `docker compose down` to remove containers while retaining named volumes.

## Laptop resource note

The target laptop has 8 GB RAM. Qwen3 4B plus embeddings, Docker, Qdrant, PostgreSQL and Windows can exceed comfortable memory. Close other applications, allow Ollama to use available system memory, and expect slower first-time model loading. The model files are downloaded once and cached by Ollama.

## Cloud deployment status

Do not deploy the current code directly to a public URL yet. The existing repository has important blockers that must be resolved before a secure, persistent cloud deployment is feature-complete:

1. `openai_provider.py` is a placeholder, while embedding generation and the current RAG service call Ollama directly. A cloud inference provider and matching embedding provider must be implemented behind the existing interfaces.
2. The current document APIs have no authentication or per-user authorization. Publicly exposing upload, list, delete, and query routes would expose documents to strangers.
3. Uploaded PDFs are written to the local `uploads` directory. Render's free filesystem is ephemeral, so uploads need object storage integration and durable document metadata.
4. The current health endpoint considers Ollama mandatory. Cloud mode needs provider-aware health checks.
5. Online embeddings must use a distinct Qdrant collection from local Ollama embeddings. Do not mix vectors from different embedding models; re-ingest documents into the cloud collection.
6. Free cloud services can sleep, pause, enforce quotas, or suspend inactive resources. This is suitable for a portfolio/demo, not guaranteed always-on production hosting.

Recommended cloud target after these code changes:
- Render for the React static site and FastAPI service
- Qdrant Cloud for the online vector collection
- Supabase Storage for PDF objects
- Supabase PostgreSQL for durable application metadata, once database persistence is wired into the app
- A supported cloud LLM/embedding provider with a verified free quota

Configure secrets in the hosting providers' secret/environment settings, never in Git. Set CORS to the exact deployed frontend origin. Add login, password hashing, session/token expiry, per-user document ownership, upload size limits, and rate limiting before making the service public.

## Data and repository safety

- Never commit `.env.local`, API keys, uploaded documents, model files, or database dumps.
- The repository currently contains personal PDF files under `backend/uploads/`. This branch removes them from its current tree, but a normal branch commit does **not** erase earlier Git history. To purge historical copies, a coordinated history rewrite (for example, git-filter-repo) and force-push is required; this is intentionally not performed by this deployment branch.
- Rotate any credentials or personal identifiers that may have been exposed in those files.
- Keep a private backup before any history rewrite.

## Verification checklist

- [ ] Docker Desktop is running
- [ ] Ollama reports both models via `ollama list`
- [ ] Containers are healthy/running via `status-documind.bat`
- [ ] Frontend opens at http://localhost:8080
- [ ] API health responds at http://localhost:8080/api/health
- [ ] Upload a test PDF
- [ ] Ask a question about the uploaded PDF
- [ ] Confirm source information is returned
- [ ] Confirm document listing and deletion work
- [ ] Restart containers and verify Qdrant vectors and uploaded files persist
- [ ] Test multi-document retrieval with at least two PDFs
