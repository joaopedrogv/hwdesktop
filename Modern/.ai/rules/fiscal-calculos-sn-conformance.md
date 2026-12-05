---
name: fiscal-calculos-sn-conformance
description: Preserve Java conformity, compiler compatibility, and accepted differences in the Simples Nacional calculator.
applies_to:
  - "Fiscal.Calculos.SN/**"
  - "Tests/ERP.UnitTests/Application/UseCases/SimplesNacional/**"
  - "Tests/ERP.UnitTests/Domain/Services/SimplesNacional/**"
  - "Tests/ERP.UnitTests/Support/Fakes/CargaSimplesNacionalTesteUnit.pas"
  - "Tests/ERP.UnitTests/Support/Fakes/FakeParametrizacaoSimplesNacionalRepositoryUnit.pas"
  - "Tests/ERP.UnitTests/Support/Fakes/InsumoSimplesFixturesUnit.pas"
  - "Tests/ERP.UnitTests/Support/Fakes/StubClassificacaoTributariaSimplesRepositoryUnit.pas"
  - "Tests/ERP.IntegrationTests/Fiscal/Test_ClassificacaoTributariaSimplesRepository.pas"
  - "Tests/ERP.IntegrationTests/Fiscal/Test_ParametrizacaoSimplesNacionalCarga.pas"
---

# Fiscal.Calculos.SN — Conformidade com o Java

## Referência e mapeamento

- Use como referência a calculadora oficial `calculadora-rtc-simples-nacional`.
  A implementação inicial corresponde ao Java 1.0.2, commit
  `a926d5a76095ac0295a6612a9a54db7ffead2396`, e à carga 1.7.3 do repositório
  `calculadora-rtc-regime-regular`. Em atualização, identifique as novas
  referências e registre divergências aprovadas com a justificativa.
- Mantenha a correspondência entre classes Java e units Delphi com o sufixo
  `Unit`. Use `// Java:` conciso para a origem do port e para adaptações de
  mapeamento que precisem de rastreabilidade.
- Preserve a compatibilidade com Delphi 2006. Registre novas units de produção
  em `package/pkModern.dpk`, `package/pkModern.bdsproj`,
  `package/MirrorPacote.dpr` e `package/MirrorPacote.dproj` no mesmo incremento.

## Contrato de cálculo e validação

- Preserve alíquota ausente, zero informado e grupos ausentes. Use a precisão
  integral do Java no cálculo e os arredondamentos HALF_EVEN nos pontos em que
  a referência os aplica.
- Preserve a classificação dos erros, os códigos `VSN-*`, os campos envolvidos
  e as mensagens Java, conforme as decisões do recorte.
- Os testes do motor usam a fixture de dados de teste
  `CargaSimplesNacionalTesteUnit`, que não afirma versão nem é carga oficial. O
  conteúdo da carga sincronizada é validado por testes de integração pelo
  adaptador; a verificação de versão (igualdade estrita com 73) vive no
  adaptador.

## Decisões da primeira entrega

- O cálculo não assistido cobre NF-e e NFC-e. O recorte guarda os modelos
  admitidos e exclui NCM/NBS, ISS, metadados de transporte e memória de cálculo.
  Anexos III–V e fator R têm uma guarda de escopo para quando a cobertura mudar.
- Erros fiscais saem como resultado estruturado. Falhas técnicas são
  propagadas. O IS na receita segue o indicador por vigência e o tratamento
  de `pRedutor` segue o Java.
- O tipo de documento é conferido antes de carregar a parametrização.
  `VSN-014` cobre modelo ausente e `VSN-015` cobre modelo fora do recorte.
  A redação de `VSN-015` para os modelos 77, 94, 95 e 96 ainda requer decisão.
