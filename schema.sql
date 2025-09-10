CREATE EXTENSION vector;

-- Table: uploaded_files
CREATE TABLE uploaded_files (
  id SERIAL PRIMARY KEY,
  file_name TEXT,
  file_path TEXT,
  status TEXT DEFAULT 'Pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Table: rag_chunks
CREATE TABLE rag_chunks (
  id SERIAL PRIMARY KEY,
  chunk_text TEXT,
  embedding VECTOR(1536),
  source_type TEXT,
  source_name TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Index for pgvector
CREATE INDEX idx_rag_chunks_embedding ON rag_chunks USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100);
