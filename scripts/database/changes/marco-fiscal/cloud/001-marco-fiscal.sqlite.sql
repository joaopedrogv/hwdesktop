-- Banco de nuvem hwdesktop-sync (SQLite lido pelo Datasette).
-- Equivalente em nuvem de 001-marco-fiscal.sql (Firebird), sem equivalencia de tipos.
-- Idempotente em banco de teste novo; tabela existente incompativel exige DROP e recriacao.

CREATE TABLE IF NOT EXISTS marco_fiscal (
  chave                TEXT PRIMARY KEY,
  vigencia_producao    TEXT NOT NULL,
  vigencia_homologacao TEXT NOT NULL,
  relogio_logico       SMALLINT NOT NULL,
  atualizado_em        TEXT,
  CHECK (relogio_logico BETWEEN 0 AND 32767)
);

CREATE INDEX IF NOT EXISTS idx_marco_fiscal_relogio_logico
  ON marco_fiscal (relogio_logico);
