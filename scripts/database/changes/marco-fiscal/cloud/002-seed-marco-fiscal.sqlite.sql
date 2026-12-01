-- Dados de teste para hwdesktop-sync.marco_fiscal. Nao publicar em producao.
-- relogio_logico e global e monotonico: incremente em toda alteracao da origem.

INSERT OR REPLACE INTO marco_fiscal (
  chave,
  vigencia_producao,
  vigencia_homologacao,
  relogio_logico,
  atualizado_em
) VALUES (
  'NFSE.NT009.CINDOP',
  '2026-12-07',
  '2026-11-28',
  1,
  '2026-11-30 00:00:00'
);

-- Linha opcional para exercitar a paginacao do leitor; permanece comentada.
-- INSERT OR REPLACE INTO marco_fiscal (
--   chave, vigencia_producao, vigencia_homologacao, relogio_logico, atualizado_em
-- ) VALUES ('NFSE.TESTE.PAGINACAO', '2026-12-07', '2026-11-28', 2, '2026-11-30 00:00:00');
