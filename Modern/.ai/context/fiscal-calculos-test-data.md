---
name: fiscal-calculos-test-data
description: Dados de teste oficiais da calculadora RTC, separação entre base de produção e base de teste, V0053 e a dependência das alíquotas nominais de 2027.
---

# Fiscal.Calculos — Dados de teste e alíquotas nominais

Leia este documento **antes de planejar ou executar testes de integração** de
`Fiscal.Calculos`. Ele registra uma dependência que já quebrou a suíte uma vez: a base
oficial de produção não contém as alíquotas de CBS/IBS de 2027, e os testes oficiais
dependem das **alíquotas nominais informadas no item**.

## 1. Banco oficial de teste

O projeto Java usa `calculadora-pro.db` (SQLite, somente leitura):

- `source/src/test/resources/application-testes.yml` aponta para
  `jdbc:sqlite:file:./calculadora/db/calculadora-pro.db?mode=ro`.
- O banco não acompanha o fonte. O `source/README.md` explica que o build Maven
  (`mvnw initialize`/`verify`) o cria em `target/banco/` a partir de `source/sql/`
  (Flyway) e o copia para `calculadora/db/` quando ausente.
- O workflow `.github/workflows/daily.yml` extrai o `calculadora-pro.db` da **imagem
  Docker oficial** e publica `calculadora-pro.db.zip` como asset de cada release do
  espelho `hwsistemas-team/calculadora-rtc-mirror`.

Aquisição do asset de uma tag:

```text
https://github.com/hwsistemas-team/calculadora-rtc-mirror/releases/download/<tag>/calculadora-pro.db.zip
```

Exemplo verificado em 2026-11-27: `tag = v0073`, asset de 1.333.144 bytes, SQLite com
`VERSAO_BASE_DADO = V0073`. Para listar tags/assets:

```text
https://api.github.com/repos/hwsistemas-team/calculadora-rtc-mirror/releases
```

## 2. Produção × teste: o efeito do V0053

`source/sql/manutencao/V0053__ajustes_aliquotas.sql` é uma migração **de produção**:

- apaga as vigências de CBS/IBS (`AADV/AARE/ALRE` com `TBTO_ID` 2, 3 e 4) iniciadas
  depois de 31/12/2026;
- encerra em 31/12/2026 as vigências iniciadas até essa data.

Verificação no asset oficial v0073 (2026-11-27):

| Consulta | Resultado |
|---|---|
| `ALIQUOTA_REFERENCIA` | 3 registros no total; **nenhum vigente em 2027** |
| `ALIQUOTA_PADRAO` | 0 registros |
| `TIPO_DFE` 55/65 | `permiteNcmZero=1`, `possuiTratamento=1` |
| `TIPO_DFE` 77/94/95/96 | `0/0` |

Ou seja: **não é defeito da base** ela não ter alíquotas de CBS/IBS em 2027. Também não
adianta semear a base de produção com esses dados: o V0053 os remove de propósito.

## 3. Por que os testes oficiais de 2027 passam

Os fixtures oficiais de 2027 trazem `aliquotasNominais` no item, por exemplo:

```json
"aliquotasNominais": {
  "cbs": 8.4,
  "ibsEstadual": 0.05,
  "ibsMunicipal": 0.05,
  "impostoSeletivo": { "adValorem": 13, "adRem": 21.3 }
}
```

O Java usa essas alíquotas nominais:

- `ProcessamentoItemService.validarAliquotasNominais`:
  - antes de 2027, qualquer nominal informada → `REG-036`;
  - a partir de 2027, quando o CST exige grupo IBS/CBS, os três campos
    `cbs`/`ibsEstadual`/`ibsMunicipal` são obrigatórios → `REG-037`.
- `CalculoCbsIbsService.obterAliquotaNominal` escolhe a nominal por tributo;
  `aliquotaInformadaAplicada` faz a nominal prevalecer sobre expressões fixas
  (`0`, `2.08/100`); `expressaoUsaAliquota` decide se a expressão ainda é avaliada.

Sem as nominais, o Delphi cai no repositório (`BuscarAliquotaPadrao`/`Referencia`) e
falha em 2027 com “Alíquota de referência ou padrão não encontrada”.

## 4. Implicação para o plano de uma nova demanda de conformidade

1. **Não presuma** que a base espelho tem as alíquotas de 2027. Antes de escrever
   testes de integração, confira `ALIQUOTA_REFERENCIA`/`ALIQUOTA_PADRAO` e a data dos
   fixtures.
2. **I14/I16 são pré-requisito** dos testes de 2027: contrato `AliquotasNominais`,
   validação temporal (REG-036/037) e precedência nominal em CBS/IBS. Planeje-os antes
   de rodar os `Teste_000001_*`/`Teste_200002_*`/`Teste_200032_*` contra o banco oficial.
3. **Separe dados de teste do espelho de produção.** A base de teste do ERP deve ser
   semeada com o mesmo dataset do `calculadora-pro.db` (ou um subconjunto equivalente)
   e não deve ser substituída pela sincronização de produção. A sincronização de
   `TIPO_DFE` pode ser validada à parte.
4. **Nunca acrescente 2027 ao `rtc-v0042-v0073.sql`.** Isso desfaria o V0053 na
   produção. Um seed de teste, se necessário, é artefato separado e não entra no script
   de migração.
5. **Fixtures do ERP devem espelhar o JSON oficial**, incluindo `aliquotasNominais` e
   o grupo `impostoSeletivo` nominal, quando a data for 2027.

## 5. Checklist rápido

- [ ] Baixei/verifiquei o `calculadora-pro.db` da tag exata?
- [ ] A data do fixture é 2027? O item tem as três nominais de CBS/IBS?
- [ ] O ERP já implementa I14 (validação/contrato) e I16 (precedência)?
- [ ] A base de teste é separada da base sincronizada de produção?
- [ ] Nenhum DML de 2027 foi colocado no script de migração?
