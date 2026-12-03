unit CodigoValidacaoSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/exceptionhandler/enumeration/CodigoValidacaoSimples.java
// Somente os codigos do recorte (desenho 6.2). Fora do recorte: VSN-000,
// VSN-013, VSN-028 a VSN-033, VSN-035 a VSN-038, VSN-040 a VSN-051 e VSN-999.

interface

type
  CodigoValidacaoSimples = (
    cvsVsn001,
    cvsVsn002,
    cvsVsn003,
    cvsVsn004,
    cvsVsn005,
    cvsVsn006,
    cvsVsn007,
    cvsVsn010,
    cvsVsn011,
    cvsVsn012,
    cvsVsn014,
    cvsVsn015,
    cvsVsn016,
    cvsVsn017,
    cvsVsn018,
    cvsVsn019,
    cvsVsn020,
    cvsVsn021,
    cvsVsn022,
    cvsVsn023,
    cvsVsn024,
    cvsVsn025,
    cvsVsn026,
    cvsVsn027,
    cvsVsn034,
    cvsVsn039
  );

const
  // Java: CodigoValidacaoSimples.code
  CODIGO_VALIDACAO_SIMPLES: array[CodigoValidacaoSimples] of string = (
    'VSN-001',
    'VSN-002',
    'VSN-003',
    'VSN-004',
    'VSN-005',
    'VSN-006',
    'VSN-007',
    'VSN-010',
    'VSN-011',
    'VSN-012',
    'VSN-014',
    'VSN-015',
    'VSN-016',
    'VSN-017',
    'VSN-018',
    'VSN-019',
    'VSN-020',
    'VSN-021',
    'VSN-022',
    'VSN-023',
    'VSN-024',
    'VSN-025',
    'VSN-026',
    'VSN-027',
    'VSN-034',
    'VSN-039'
  );

  // Java: CodigoValidacaoSimples.titulo
  TITULO_VALIDACAO_SIMPLES: array[CodigoValidacaoSimples] of string = (
    'Base de cálculo do Simples ausente',
    'Base de cálculo do Simples inválida (negativa/fora do formato)',
    'Valor do Imposto Seletivo inválido (negativo/fora do formato)',
    'Alíquota pCBSSN ausente',
    'Alíquota pCBSSN inválida (negativa/fora do formato)',
    'Alíquota pIBSSN ausente',
    'Alíquota pIBSSN inválida (negativa/fora do formato)',
    'Número do item ausente',
    'Lista de itens vazia',
    'Data do fato gerador ausente/inválida',
    'Tipo de documento fiscal (tpDoc) ausente',
    'Tipo de documento fiscal (tpDoc) não suportado',
    'Código de Regime Tributário (CRT) ausente/inválido',
    'Tipo de regime do IBS/CBS (tpRegimeIBSCBS) inválido',
    'tpRegimeIBSCBS incompatível com o CRT',
    'Operação fora do escopo do cálculo do Simples Nacional',
    'Código de Classificação Tributária (cClassTrib) ausente',
    'cClassTrib desconhecido ou fora de vigência',
    'cClassTrib incompatível com o tpDoc',
    'Código de Atividade do Simples Nacional incompatível com cClassTrib',
    'Tipo de ente governamental (tpEnteGov) inválido',
    'Parametrização de compra governamental indisponível para a data',
    'Parametrização do cálculo do Simples Nacional indisponível para a data',
    'cClassTrib sem tratamento implementado no cálculo do Simples Nacional',
    'Número de itens não admitido pelo documento',
    'Alíquotas efetivas do contribuinte (aliquotasEfetivas) ausentes'
  );

implementation

end.
