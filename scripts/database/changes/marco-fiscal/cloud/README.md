# Migration SQLite do banco de nuvem `hwdesktop-sync`

Arquivos SQLite da tabela de negócio `marco_fiscal`, consumida pelo ERP via
Datasette. Não substituem as migrações Firebird da mesma pasta (`../001-marco-fiscal.sql`,
`../002-sincronizacao.sql`): `SINCRONIZACAO_ROTINA` e o estado/lease existem apenas
no Firebird local.

| Arquivo | Conteúdo |
|---|---|
| `001-marco-fiscal.sqlite.sql` | DDL da tabela `marco_fiscal` e do índice por `relogio_logico`. |
| `002-seed-marco-fiscal.sqlite.sql` | Dados de **teste** para validação da leitura em nuvem. |

Nenhum comando foi executado e nenhum banco foi publicado. A construção do arquivo,
o upload e a liberação de acesso são passos do desenvolvedor.

## Construção do arquivo

O upload do Datasette substitui o banco pelo nome do arquivo, então o arquivo precisa
se chamar `hwdesktop-sync.db`. No diretório raiz do checkout, com `sqlite3` no `PATH`:

```bat
sqlite3 hwdesktop-sync.db ".read scripts/database/changes/marco-fiscal/cloud/001-marco-fiscal.sqlite.sql"
sqlite3 hwdesktop-sync.db ".read scripts/database/changes/marco-fiscal/cloud/002-seed-marco-fiscal.sqlite.sql"
sqlite3 hwdesktop-sync.db ".schema marco_fiscal"
sqlite3 hwdesktop-sync.db "SELECT chave, vigencia_producao, vigencia_homologacao, relogio_logico, atualizado_em FROM marco_fiscal ORDER BY relogio_logico;"
```

- A ordem importa: DDL antes do seed.
- O DDL usa `CREATE TABLE IF NOT EXISTS`/`CREATE INDEX IF NOT EXISTS`, mas não
  altera tabela existente. Um `marco_fiscal` anterior com colunas diferentes
  precisa de `DROP TABLE marco_fiscal;` antes de recriar, em banco de teste.
- O seed usa `INSERT OR REPLACE` por `chave`, portanto reaplicá-lo sobrescreve a
  linha da mesma chave.
- SQLite aceita `SMALLINT` com afinidade `INTEGER`; o tipo e o `CHECK` 0..32767
  seguem o desenho. O limite superior é responsabilidade da origem.

## Publicação no Datasette

1. Enviar `hwdesktop-sync.db` pela interface ou pela API de upload do serviço
   (`datasette-upload-dbs`, diretório `/data`, limite de 250 MB). O ator precisa da
   permissão `upload-dbs` do serviço.
2. Confirmar a leitura da tabela:

   ```text
   https://data.hwsistemasti.com.br/hwdesktop-sync/marco_fiscal.json?relogio_logico__gt=0&_sort=relogio_logico&_size=1000&_shape=objects
   ```

   com `Authorization: Bearer <token do ERP>`; a resposta deve trazer `ok: true`,
   `truncated: false` e as linhas publicadas.
3. Apontar `rtc_api_url` para a base do serviço; o leitor monta
   `{rtc_api_url}/hwdesktop-sync/marco_fiscal.json`.

O repositório `datasette-service` é externo a este checkout e não é alterado por
esta migração. A configuração atual dele (`datasette.yaml`) lista apenas o banco
`rtc-versions`. É necessário acrescentar `hwdesktop-sync` e conceder ao **ator do
token de leitura do ERP** as permissões `view-instance`, `view-database` e
`view-table` sobre `hwdesktop-sync`/`marco_fiscal`. Conceder apenas aos atores
`admin` e `pipeline` (o padrão atual de `rtc-versions.databases`) não habilita o
ERP; esse ator precisa ser identificado e autorizado explicitamente. Confirmar a
leitura autenticada antes de depender do acesso.

## Disciplina dos dados

- `relogio_logico` é uma sequência global monotônica, começa em `1`, não é
  reutilizada e deve ser incrementada em **toda** alteração da linha, inclusive
  correções para datas menores.
- Ao alterar várias linhas, cada linha recebe um relógio novo ou o conjunto é
  publicado atomicamente; o ERP só avança o cursor depois do lote completo e usa o
  maior relógio recebido, sem recuar.
- A faixa é 0..32767, sendo `0` apenas o cursor local "nunca sincronizado". A
  origem precisa definir o reinício da sequência nesse teto.
- `vigencia_producao`/`vigencia_homologacao` são `TEXT` no formato `yyyy-mm-dd`.
- `atualizado_em` é opcional, diagnóstico, e não é cursor da API.

## Escopo do seed

O seed contém apenas a capacidade `NFSE.NT009.CINDOP` com produção `2026-12-07`,
homologação `2026-11-28` e relógio `1`. Ele serve para testes de leitura,
paginação e gravação local; não é dado de produção. Uma segunda linha comentada
(`NFSE.TESTE.PAGINACAO`, relógio `2`) pode ser ativada manualmente para exercitar
a paginação, e não deve ser publicada em produção.
