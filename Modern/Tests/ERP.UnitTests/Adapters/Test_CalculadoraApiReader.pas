unit Test_CalculadoraApiReader;

interface

uses
  System.SysUtils,
  DUnitX.TestFramework,
  IHttpJsonClientUnit,
  FakeHttpJsonClientUnit,
  IDadosFiscaisReaderUnit,
  CalculadoraApiReaderUnit,
  VersaoSerproEtdUnit,
  EstadoEtdUnit,
  MunicipioEtdUnit,
  NbsAplicavelEtdUnit,
  ListaServicosLC116EtdUnit,
  IndicadorOperacaoEtdUnit,
  IndicadorOpNbsClassificacaoEtdUnit,
  LocalIncidenciaEnumUnit,
  DecimalCalculoUnit,
  AtividadeSimplesNacionalEtdUnit,
  TipoReceitaBrutaSimplesNacionalEtdUnit,
  RegimeApuracaoSimplesNacionalEtdUnit,
  EnquadramentoRegimeSimplesNacionalEtdUnit,
  TipoDfeCalculoSimplesNacionalEtdUnit,
  TipoDfeAtividadeSimplesNacionalEtdUnit,
  TransicaoAliquotaCompraGovSimplesNacionalEtdUnit,
  SituacaoIssParAliquotaSimplesNacionalEtdUnit;

type
  [TestFixture]
  TTestCalculadoraApiReader = class
  private
    FHttp: TFakeHttpJsonClient;
    FHttpIntf: IHttpJsonClient;
    FReader: IDadosFiscaisReader;
    FToken: string;

    function Url(const ATabela: string): string;
    function UrlVersao: string;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveMontarUrlComShapeETamanhoDePagina;

    [Test]
    procedure DeveLerMultiplasPaginasSeguindoNextUrl;

    [Test]
    procedure DeveEncerrarQuandoNextUrlNulo;

    [Test]
    procedure DeveConverterNextUrlHttpParaHttps;

    [Test]
    procedure DeveFalharQuandoTruncatedVerdadeiro;

    [Test]
    procedure DeveFalharQuandoOkFalso;

    [Test]
    procedure DeveFalharNoMeioSemListaParcial;

    [Test]
    procedure DeveLerUltimaVersaoComSortDesc;

    [Test]
    procedure DeveRetornarVersaoNulaQuandoTabelaVazia;

    [Test]
    procedure DeveLerNbsAplicavelComAnxoIdDireto;

    [Test]
    procedure DeveEncaminharToken;

    [Test]
    procedure DeveLerListaServicosLC116ComDatasENulos;

    [Test]
    procedure DeveLerIndicadoresOperacaoIbsCbsEmDuasPaginas;

    [Test]
    procedure DeveFalharQuandoCodigoLocalIncidenciaInvalido;

    [Test]
    procedure DeveLerClassificacoesNbsIndOpLcComFlagsEDatas;

    [Test]
    procedure DeveFalharQuandoTruncatedNaListaServicosLC116;

    [Test]
    procedure DeveLerAsOitoTabelasDoSimplesPelasUrlsDaFonte;

    [Test]
    procedure DeveSeguirPaginacaoDaTabelaDoSimples;

    [Test]
    procedure DeveFalharQuandoTabelaDoSimplesVierTruncadaOuComErro;

    [Test]
    procedure DevePreservarNulosDasTabelasDoSimples;

    [Test]
    procedure DeveDistinguirZeroRealDeNulo;

    [Test]
    procedure DeveTruncarDataComHoraParaODia;

    [Test]
    procedure DeveLerFatorCurrencyExato;

    [Test]
    procedure DeveLerFlagsEIdsComOsTiposDaLinha;

    [Test]
    procedure DeveLerSituacoesIssComCamposDaFonte;
  end;

implementation

const
  BASE_URL = 'https://data.exemplo.test';
  DATABASE = 'rtc-v0039';

  NEXT_UF_HTTPS = BASE_URL + '/' + DATABASE + '/UF.json?_shape=objects&_next=1';
  NEXT_UF_HTTP = 'http://data.exemplo.test/' + DATABASE + '/UF.json?_shape=objects&_next=1';
  NEXT_MUNI_HTTPS = BASE_URL + '/' + DATABASE + '/MUNICIPIO.json?_shape=objects&_next=1';

  ENVELOPE_UF_PAGINA_1 =
    '{"ok":true,"next":"1","next_url":"' + NEXT_UF_HTTPS + '",' +
    '"rows":[{"UF_CD":35,"UF_NOME":"Sao Paulo","UF_SIGLA":"SP"}],"truncated":false}';

  ENVELOPE_UF_PAGINA_1_HTTP =
    '{"ok":true,"next":"1","next_url":"' + NEXT_UF_HTTP + '",' +
    '"rows":[{"UF_CD":35,"UF_NOME":"Sao Paulo","UF_SIGLA":"SP"}],"truncated":false}';

  ENVELOPE_UF_PAGINA_2 =
    '{"ok":true,"next":null,"next_url":null,' +
    '"rows":[{"UF_CD":33,"UF_NOME":"Rio de Janeiro","UF_SIGLA":"RJ"}],"truncated":false}';

  ENVELOPE_UF_UNICA =
    '{"ok":true,"next":null,"next_url":null,' +
    '"rows":[{"UF_CD":35,"UF_NOME":"Sao Paulo","UF_SIGLA":"SP"}],"truncated":false}';

  ENVELOPE_UF_VAZIO =
    '{"ok":true,"next":null,"next_url":null,"rows":[],"truncated":false}';

  ENVELOPE_UF_TRUNCADO =
    '{"ok":true,"next":"1","next_url":"' + NEXT_UF_HTTPS + '",' +
    '"rows":[{"UF_CD":35,"UF_NOME":"Sao Paulo","UF_SIGLA":"SP"}],"truncated":true}';

  ENVELOPE_UF_OK_FALSO =
    '{"ok":false,"next":null,"next_url":null,"rows":[],"truncated":false}';

  ENVELOPE_MUNI_PAGINA_1 =
    '{"ok":true,"next":"1","next_url":"' + NEXT_MUNI_HTTPS + '",' +
    '"rows":[{"MUNI_CD":3550308,"MUNI_UF_CD":35,"MUNI_NOME":"Sao Paulo"}],"truncated":false}';

  ENVELOPE_VERSAO =
    '{"ok":true,"next":null,"next_url":null,' +
    '"rows":[{"VRBD_ID":39,"VRBD_DATA":"2026-01-01","VRBD_DESCRICAO":"versao alvo",' +
    '"VRBD_VERSAO_BASE_DADO":null}],"truncated":false}';

  ENVELOPE_VERSAO_VAZIO =
    '{"ok":true,"next":null,"next_url":null,"rows":[],"truncated":false}';

  ENVELOPE_NBS_APLICAVEL =
    '{"ok":true,"next":null,"next_url":null,' +
    '"rows":[{"NBSA_ID":1,"NBSA_NBS_CD":"1.01","NBSA_CLTR_ID":2,"NBSA_ANXO_ID":null,' +
    '"NBSA_INICIO_VIGENCIA":"2026-01-01","NBSA_FIM_VIGENCIA":null}],"truncated":false}';

  NEXT_LC116_HTTPS =
    BASE_URL + '/' + DATABASE + '/LISTA_SERVICOS_LC_116.json?_shape=objects&_next=1';

  NEXT_INDICADOR_HTTPS =
    BASE_URL + '/' + DATABASE + '/INDICADOR_OPERACAO_IBS_CBS.json?_shape=objects&_next=1';

  ENVELOPE_LC116_UNICO =
    '{"ok":true,"next":null,"next_url":null,' +
    '"rows":[' +
    '{"LSLC_CD":"1.01","LSLC_DESCRICAO":"Servico A",' +
    '"LSLC_INICIO_VIGENCIA":"2026-01-01","LSLC_FIM_VIGENCIA":null},' +
    '{"LSLC_CD":"1.02","LSLC_DESCRICAO":"Servico B",' +
    '"LSLC_INICIO_VIGENCIA":"2026-02-01","LSLC_FIM_VIGENCIA":"2026-12-31"}' +
    '],"truncated":false}';

  ENVELOPE_LC116_TRUNCADO =
    '{"ok":true,"next":"1","next_url":"' + NEXT_LC116_HTTPS + '",' +
    '"rows":[{"LSLC_CD":"1.01","LSLC_DESCRICAO":"Servico A",' +
    '"LSLC_INICIO_VIGENCIA":"2026-01-01","LSLC_FIM_VIGENCIA":null}],"truncated":true}';

  ENVELOPE_INDICADOR_PAGINA_1 =
    '{"ok":true,"next":"1","next_url":"' + NEXT_INDICADOR_HTTPS + '",' +
    '"rows":[{"IOIC_ID":10,"IOIC_CD":"000001","IOIC_LOCAL_INCIDENCIA":"Local da Prestacao",' +
    '"IOIC_INICIO_VIGENCIA":"2026-01-01","IOIC_FIM_VIGENCIA":null,' +
    '"IOIC_TIPO_OPERACAO":null,"IOIC_CD_LOCAL_FORNECIMENTO_DFE":28,' +
    '"IOIC_CD_LOCAL_INCIDENCIA":4}],"truncated":false}';

  ENVELOPE_INDICADOR_PAGINA_2 =
    '{"ok":true,"next":null,"next_url":null,' +
    '"rows":[{"IOIC_ID":11,"IOIC_CD":"000002","IOIC_LOCAL_INCIDENCIA":"",' +
    '"IOIC_INICIO_VIGENCIA":"2026-03-01","IOIC_FIM_VIGENCIA":"2026-12-31",' +
    '"IOIC_TIPO_OPERACAO":"Tipo X","IOIC_CD_LOCAL_FORNECIMENTO_DFE":null,' +
    '"IOIC_CD_LOCAL_INCIDENCIA":null}],"truncated":false}';

  ENVELOPE_INDICADOR_ENUM_INVALIDO =
    '{"ok":true,"next":null,"next_url":null,' +
    '"rows":[{"IOIC_ID":12,"IOIC_CD":"000003","IOIC_LOCAL_INCIDENCIA":"",' +
    '"IOIC_INICIO_VIGENCIA":"2026-01-01","IOIC_FIM_VIGENCIA":null,' +
    '"IOIC_TIPO_OPERACAO":null,"IOIC_CD_LOCAL_FORNECIMENTO_DFE":null,' +
    '"IOIC_CD_LOCAL_INCIDENCIA":99}],"truncated":false}';

  ENVELOPE_CLASSIF =
    '{"ok":true,"next":null,"next_url":null,' +
    '"rows":[' +
    '{"CNIL_ID":100,"CNIL_LSLC_CD":"1.01","CNIL_NBS_CD":"1.0101",' +
    '"CNIL_IOIC_ID":10,"CNIL_CLTR_ID":2,"CNIL_INICIO_VIGENCIA":"2026-01-01",' +
    '"CNIL_FIM_VIGENCIA":null,"CNIL_IN_PS_ONEROSA":1,"CNIL_IN_ADQ_EXTERIOR":0},' +
    '{"CNIL_ID":101,"CNIL_LSLC_CD":"1.02","CNIL_NBS_CD":"1.0102",' +
    '"CNIL_IOIC_ID":11,"CNIL_CLTR_ID":3,"CNIL_INICIO_VIGENCIA":"2026-02-01",' +
    '"CNIL_FIM_VIGENCIA":"2026-12-31","CNIL_IN_PS_ONEROSA":0,"CNIL_IN_ADQ_EXTERIOR":1}' +
    '],"truncated":false}';

  NEXT_TRANSICAO_HTTPS =
    BASE_URL + '/' + DATABASE + '/TRANSICAO_ALIQUOTA_COMPRA_GOV_SIMPLES_NACIONAL.json?_shape=objects&_next=1';

  ENVELOPE_ATIVIDADE_SIMPLES =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"ATSN_ID":1,"ATSN_ORDEM":2,"ATSN_DESCRICAO":"Comercio","ATSN_ANEXO_SEM_FATOR_R":"I",' +
    '"ATSN_ANEXO_COM_FATOR_R":"III","ATSN_ROTULO":"Rotulo","ATSN_ROTULO_CURTO":"Rotulo curto",' +
    '"ATSN_CATIVSN":"01","ATSN_IN_NAO_TRIBUTAVEL":1,"ATSN_INICIO_VIGENCIA":"2026-01-01",' +
    '"ATSN_FIM_VIGENCIA":null,"ATSN_IN_ISS_NO_SIMPLES":0,"ATSN_IN_ADMITE_BENEFICIO_MUNICIPAL":1}' +
    '],"truncated":false}';

  ENVELOPE_ATIVIDADE_NULOS =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"ATSN_ID":9,"ATSN_ORDEM":3,"ATSN_DESCRICAO":"Servico","ATSN_ANEXO_SEM_FATOR_R":null,' +
    '"ATSN_ANEXO_COM_FATOR_R":null,"ATSN_ROTULO":"Rotulo","ATSN_ROTULO_CURTO":"Rotulo curto",' +
    '"ATSN_CATIVSN":null,"ATSN_IN_NAO_TRIBUTAVEL":0,"ATSN_INICIO_VIGENCIA":"2026-01-01",' +
    '"ATSN_FIM_VIGENCIA":null,"ATSN_IN_ISS_NO_SIMPLES":0,"ATSN_IN_ADMITE_BENEFICIO_MUNICIPAL":0}' +
    '],"truncated":false}';

  ENVELOPE_ATIVIDADE_TRUNCADO =
    '{"ok":true,"next":null,"next_url":null,"rows":[],"truncated":true}';

  ENVELOPE_TRBS =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"TRBS_ID":1,"TRBS_CD":0,"TRBS_DESCRICAO":"Receita","TRBS_IN_COMPOE_RECEITA":1,' +
    '"TRBS_IN_IS_COMPOE_RECEITA":0,"TRBS_FATOR_RECEITA":0.5,"TRBS_IN_PENDENTE_SUSPENSO":0,' +
    '"TRBS_IN_EXIGE_ALIQUOTA":1,"TRBS_IN_VEDADO_NAO_TRIBUTAVEL":0,' +
    '"TRBS_INICIO_VIGENCIA":"2026-01-01","TRBS_FIM_VIGENCIA":null,' +
    '"TRBS_VOCABULARIO_REGIME":null}' +
    '],"truncated":false}';

  ENVELOPE_REGIME =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"RASN_ID":1,"RASN_CD":"SN_PLENO","RASN_DESCRICAO":"Regime pleno",' +
    '"RASN_IN_CALCULA_TRIBUTOS":1,"RASN_IN_GERA_IBS":1,"RASN_DESTINO_DEVIDO":"DEVIDO",' +
    '"RASN_DESTINO_PENDENTE_SUSPENSO":"PENDENTE_SUSPENSO",' +
    '"RASN_INICIO_VIGENCIA":"2026-01-01","RASN_FIM_VIGENCIA":null}' +
    '],"truncated":false}';

  ENVELOPE_REGIME_SOMENTE_RECEITA =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"RASN_ID":5,"RASN_CD":"SOMENTE_RECEITA","RASN_DESCRICAO":"Somente receita",' +
    '"RASN_IN_CALCULA_TRIBUTOS":0,"RASN_IN_GERA_IBS":null,"RASN_DESTINO_DEVIDO":null,' +
    '"RASN_DESTINO_PENDENTE_SUSPENSO":null,' +
    '"RASN_INICIO_VIGENCIA":"2026-01-01","RASN_FIM_VIGENCIA":null}' +
    '],"truncated":false}';

  ENVELOPE_REGIME_GERA_IBS_ZERO =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"RASN_ID":1,"RASN_CD":"SN_PLENO","RASN_DESCRICAO":"Regime pleno",' +
    '"RASN_IN_CALCULA_TRIBUTOS":1,"RASN_IN_GERA_IBS":0,"RASN_DESTINO_DEVIDO":"DEVIDO",' +
    '"RASN_DESTINO_PENDENTE_SUSPENSO":"PENDENTE_SUSPENSO",' +
    '"RASN_INICIO_VIGENCIA":"2026-01-01","RASN_FIM_VIGENCIA":null}' +
    '],"truncated":false}';

  ENVELOPE_ENQUADRAMENTO =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"ERSN_ID":1,"ERSN_VOCABULARIO_REGIME":"CRT","ERSN_CRT":0,"ERSN_TPREGIMEIBSCBS":null,' +
    '"ERSN_OPSIMPNAC":null,"ERSN_REGAPIBSCBSSN":null,"ERSN_RASN_ID":1,' +
    '"ERSN_INICIO_VIGENCIA":"2026-01-01","ERSN_FIM_VIGENCIA":null}' +
    '],"truncated":false}';

  ENVELOPE_ENQUADRAMENTO_NULOS =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"ERSN_ID":2,"ERSN_VOCABULARIO_REGIME":"NFSE","ERSN_CRT":null,' +
    '"ERSN_TPREGIMEIBSCBS":null,"ERSN_OPSIMPNAC":null,"ERSN_REGAPIBSCBSSN":null,' +
    '"ERSN_RASN_ID":1,"ERSN_INICIO_VIGENCIA":"2026-01-01","ERSN_FIM_VIGENCIA":null}' +
    '],"truncated":false}';

  ENVELOPE_TDCS =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"TDCS_ID":1,"TDCS_TPDF_ID":55,"TDCS_INICIO_VIGENCIA":"2026-01-01",' +
    '"TDCS_FIM_VIGENCIA":null,"TDCS_VOCABULARIO_REGIME":"CRT",' +
    '"TDCS_CASAS_ALIQUOTA_CALCULO":0,"TDCS_MAXIMO_ITENS":null,"TDCS_IN_ADMITE_IS":1}' +
    '],"truncated":false}';

  ENVELOPE_TDCS_NULOS =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"TDCS_ID":2,"TDCS_TPDF_ID":65,"TDCS_INICIO_VIGENCIA":"2026-01-01",' +
    '"TDCS_FIM_VIGENCIA":null,"TDCS_VOCABULARIO_REGIME":"NFSE",' +
    '"TDCS_CASAS_ALIQUOTA_CALCULO":null,"TDCS_MAXIMO_ITENS":null,"TDCS_IN_ADMITE_IS":0}' +
    '],"truncated":false}';

  ENVELOPE_TDAS =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"TDAS_ID":1,"TDAS_ATSN_ID":1,"TDAS_TPDF_ID":55,' +
    '"TDAS_INICIO_VIGENCIA":"2026-01-01","TDAS_FIM_VIGENCIA":null}' +
    '],"truncated":false}';

  ENVELOPE_TRANSICAO =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"TACG_ID":1,"TACG_FATOR":0.5,"TACG_INICIO_VIGENCIA":"2026-01-01",' +
    '"TACG_FIM_VIGENCIA":null}' +
    '],"truncated":false}';

  ENVELOPE_TRANSICAO_DATA_COM_HORA =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"TACG_ID":1,"TACG_FATOR":0.5,"TACG_INICIO_VIGENCIA":"2027-01-01 00:00:00",' +
    '"TACG_FIM_VIGENCIA":"2027-06-30 12:34:56"}' +
    '],"truncated":false}';

  ENVELOPE_TRANSICAO_FATORES_EXATOS =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"TACG_ID":1,"TACG_FATOR":1,"TACG_INICIO_VIGENCIA":"2026-01-01","TACG_FIM_VIGENCIA":null},' +
    '{"TACG_ID":2,"TACG_FATOR":1.0,"TACG_INICIO_VIGENCIA":"2026-01-01","TACG_FIM_VIGENCIA":null},' +
    '{"TACG_ID":3,"TACG_FATOR":0.5,"TACG_INICIO_VIGENCIA":"2026-01-01","TACG_FIM_VIGENCIA":null},' +
    '{"TACG_ID":4,"TACG_FATOR":0.1,"TACG_INICIO_VIGENCIA":"2026-01-01","TACG_FIM_VIGENCIA":null},' +
    '{"TACG_ID":5,"TACG_FATOR":0.1000,"TACG_INICIO_VIGENCIA":"2026-01-01","TACG_FIM_VIGENCIA":null},' +
    '{"TACG_ID":6,"TACG_FATOR":0.0001,"TACG_INICIO_VIGENCIA":"2026-01-01","TACG_FIM_VIGENCIA":null}' +
    '],"truncated":false}';

  ENVELOPE_TRANSICAO_PAGINA_1 =
    '{"ok":true,"next":"1","next_url":"' + NEXT_TRANSICAO_HTTPS + '",' +
    '"rows":[{"TACG_ID":1,"TACG_FATOR":0.5,"TACG_INICIO_VIGENCIA":"2026-01-01",' +
    '"TACG_FIM_VIGENCIA":null}],"truncated":false}';

  ENVELOPE_TRANSICAO_PAGINA_2 =
    '{"ok":true,"next":null,"next_url":null,' +
    '"rows":[{"TACG_ID":2,"TACG_FATOR":1,"TACG_INICIO_VIGENCIA":"2026-02-01",' +
    '"TACG_FIM_VIGENCIA":null}],"truncated":false}';

  ENVELOPE_TRANSICAO_OK_FALSO =
    '{"ok":false,"next":null,"next_url":null,"rows":[],"truncated":false}';

  ENVELOPE_SIPA =
    '{"ok":true,"next":null,"next_url":null,"rows":[' +
    '{"SIPA_ID":1,"SIPA_CAMPO":"CRT","SIPA_VALOR":1,"SIPA_REGRA":"ISS_NAO_INCIDE",' +
    '"SIPA_TIPO_ALIQUOTA":"SEM_REDISTRIBUICAO","SIPA_ORDEM":1,' +
    '"SIPA_INICIO_VIGENCIA":"2026-01-01","SIPA_FIM_VIGENCIA":null}' +
    '],"truncated":false}';

{ TTestCalculadoraApiReader }

procedure TTestCalculadoraApiReader.Setup;
begin
  // Placeholder gerado em runtime; nenhum token real no fixture.
  FToken := StringOfChar('t', 12);

  FHttp := TFakeHttpJsonClient.Create;
  FHttpIntf := FHttp;

  FReader := CalculadoraApiReader.Create(FHttpIntf);
  FReader.Configurar(BASE_URL, FToken, DATABASE);
end;

procedure TTestCalculadoraApiReader.TearDown;
begin
  // O reader e o fake sao TInterfacedObject; liberados ao soltar a ultima referencia.
  FReader := nil;
  FHttpIntf := nil;
  FHttp := nil;
  FToken := '';
end;

function TTestCalculadoraApiReader.Url(const ATabela: string): string;
begin
  Result := BASE_URL + '/' + DATABASE + '/' + ATabela + '.json?_shape=objects&_size=1000';
end;

function TTestCalculadoraApiReader.UrlVersao: string;
begin
  Result := Url('VERSAO_BASE_DADO') + '&_sort_desc=VRBD_ID&_size=1';
end;

procedure TTestCalculadoraApiReader.DeveMontarUrlComShapeETamanhoDePagina;
var
  Estados: EstadosEtd;
begin
  FHttp.ConfigurarResposta(Url('UF'), ENVELOPE_UF_UNICA);

  Estados := FReader.ObterEstados();

  Assert.AreEqual(1, Length(Estados));
  Assert.AreEqual('SP', Estados[0].Sigla);
  Assert.IsTrue(FHttp.FoiChamado(Url('UF')));
end;

procedure TTestCalculadoraApiReader.DeveLerMultiplasPaginasSeguindoNextUrl;
var
  Estados: EstadosEtd;
begin
  FHttp.ConfigurarResposta(Url('UF'), ENVELOPE_UF_PAGINA_1);
  FHttp.ConfigurarResposta(NEXT_UF_HTTPS, ENVELOPE_UF_PAGINA_2);

  Estados := FReader.ObterEstados();

  Assert.AreEqual(2, Length(Estados));
  Assert.AreEqual('SP', Estados[0].Sigla);
  Assert.AreEqual('RJ', Estados[1].Sigla);
  Assert.IsTrue(FHttp.FoiChamado(Url('UF')));
  Assert.IsTrue(FHttp.FoiChamado(NEXT_UF_HTTPS));
end;

procedure TTestCalculadoraApiReader.DeveEncerrarQuandoNextUrlNulo;
var
  Estados: EstadosEtd;
begin
  FHttp.ConfigurarResposta(Url('UF'), ENVELOPE_UF_UNICA);

  Estados := FReader.ObterEstados();

  Assert.AreEqual(1, Length(Estados));
  Assert.AreEqual(1, FHttp.TotalDeChamadas);
end;

procedure TTestCalculadoraApiReader.DeveConverterNextUrlHttpParaHttps;
var
  Estados: EstadosEtd;
begin
  FHttp.ConfigurarResposta(Url('UF'), ENVELOPE_UF_PAGINA_1_HTTP);
  FHttp.ConfigurarResposta(NEXT_UF_HTTPS, ENVELOPE_UF_PAGINA_2);

  Estados := FReader.ObterEstados();

  Assert.AreEqual(2, Length(Estados));
  Assert.IsTrue(FHttp.FoiChamado(NEXT_UF_HTTPS));
  Assert.IsFalse(FHttp.FoiChamado(NEXT_UF_HTTP));
end;

procedure TTestCalculadoraApiReader.DeveFalharQuandoTruncatedVerdadeiro;
var
  Falhou: Boolean;
begin
  FHttp.ConfigurarResposta(Url('UF'), ENVELOPE_UF_TRUNCADO);

  Falhou := False;
  try
    FReader.ObterEstados();
  except
    on E: Exception do
    begin
      Falhou := True;
      Assert.IsTrue(E.Message.Contains('truncated'));
      Assert.IsFalse(E.Message.Contains(FToken));
    end;
  end;

  Assert.IsTrue(Falhou, 'Deveria abortar quando truncated=true.');
  Assert.AreEqual(1, FHttp.TotalDeChamadas);
end;

procedure TTestCalculadoraApiReader.DeveFalharQuandoOkFalso;
var
  Falhou: Boolean;
begin
  FHttp.ConfigurarResposta(Url('UF'), ENVELOPE_UF_OK_FALSO);

  Falhou := False;
  try
    FReader.ObterEstados();
  except
    on E: Exception do
      Falhou := True;
  end;

  Assert.IsTrue(Falhou, 'Deveria abortar quando ok=false.');
end;

procedure TTestCalculadoraApiReader.DeveFalharNoMeioSemListaParcial;
var
  Municipios: MunicipiosEtd;
  Falhou: Boolean;
begin
  FHttp.ConfigurarResposta(Url('MUNICIPIO'), ENVELOPE_MUNI_PAGINA_1);
  FHttp.ConfigurarFalha(NEXT_MUNI_HTTPS, 'falha simulada na segunda pagina', 500);

  Falhou := False;
  try
    Municipios := FReader.ObterMunicipios();
    Municipios.Free;
  except
    on E: Exception do
    begin
      Falhou := True;
      Assert.IsTrue(E.Message.Contains('500'));
    end;
  end;

  Assert.IsTrue(Falhou, 'Deveria propagar a falha da pagina intermediaria.');
  Assert.IsTrue(FHttp.FoiChamado(Url('MUNICIPIO')));
  Assert.IsTrue(FHttp.FoiChamado(NEXT_MUNI_HTTPS));
end;

procedure TTestCalculadoraApiReader.DeveLerUltimaVersaoComSortDesc;
var
  Versao: VersaoSerproEtd;
begin
  FHttp.ConfigurarResposta(UrlVersao, ENVELOPE_VERSAO);

  Versao := FReader.ObterUltimaVersao();

  Assert.IsFalse(Versao.IsNull);
  Assert.AreEqual(39, Versao.Id);
  Assert.AreEqual('versao alvo', Versao.Descricao);
  Assert.IsTrue(Versao.Data = EncodeDate(2026, 1, 1));
  Assert.IsTrue(Versao.Versao.IsNull);
  Assert.IsTrue(FHttp.FoiChamado(UrlVersao));
end;

procedure TTestCalculadoraApiReader.DeveRetornarVersaoNulaQuandoTabelaVazia;
var
  Versao: VersaoSerproEtd;
begin
  FHttp.ConfigurarResposta(UrlVersao, ENVELOPE_VERSAO_VAZIO);

  Versao := FReader.ObterUltimaVersao();

  Assert.IsTrue(Versao.IsNull);
end;

procedure TTestCalculadoraApiReader.DeveLerNbsAplicavelComAnxoIdDireto;
var
  Lista: NbssAplicaveisEtd;
begin
  FHttp.ConfigurarResposta(Url('NBS_APLICAVEL'), ENVELOPE_NBS_APLICAVEL);

  Lista := FReader.ObterNBSsAplicaveis();
  try
    Assert.AreEqual(1, Lista.Count);
    Assert.AreEqual('1.01', NbsAplicavelEtd(Lista[0]).Nbs);
    Assert.IsTrue(NbsAplicavelEtd(Lista[0]).AnexoId.IsNull);
  finally
    Lista.Free;
  end;

  // Sem LEFT JOIN: a leitura usa a propria tabela NBS_APLICAVEL.
  Assert.IsTrue(FHttp.FoiChamado(Url('NBS_APLICAVEL')));
end;

procedure TTestCalculadoraApiReader.DeveEncaminharToken;
begin
  FHttp.ConfigurarResposta(Url('UF'), ENVELOPE_UF_UNICA);

  FReader.ObterEstados();

  Assert.IsTrue(FHttp.TokenFoiEnviado);
end;

procedure TTestCalculadoraApiReader.DeveLerListaServicosLC116ComDatasENulos;
var
  Lista: ListaServicosLC116EtdList;
begin
  FHttp.ConfigurarResposta(Url('LISTA_SERVICOS_LC_116'), ENVELOPE_LC116_UNICO);

  Lista := FReader.ObterListaServicosLC116();
  try
    Assert.AreEqual(2, Lista.Count);
    Assert.AreEqual('1.01', Lista[0].Codigo);
    Assert.AreEqual('Servico A', Lista[0].Descricao);
    Assert.IsTrue(Lista[0].InicioVigencia = EncodeDate(2026, 1, 1));
    Assert.IsTrue(Lista[0].FimVigencia.IsNull, 'Vigencia final nula deve ser preservada.');
    Assert.AreEqual('1.02', Lista[1].Codigo);
    Assert.IsTrue(Lista[1].FimVigencia.HasValue);
    Assert.IsTrue(Lista[1].FimVigencia.Value = EncodeDate(2026, 12, 31));
  finally
    Lista.Free;
  end;

  Assert.IsTrue(FHttp.FoiChamado(Url('LISTA_SERVICOS_LC_116')));
end;

procedure TTestCalculadoraApiReader.DeveLerIndicadoresOperacaoIbsCbsEmDuasPaginas;
var
  Lista: IndicadoresOperacaoEtd;
begin
  FHttp.ConfigurarResposta(Url('INDICADOR_OPERACAO_IBS_CBS'), ENVELOPE_INDICADOR_PAGINA_1);
  FHttp.ConfigurarResposta(NEXT_INDICADOR_HTTPS, ENVELOPE_INDICADOR_PAGINA_2);

  Lista := FReader.ObterIndicadoresOperacaoIbsCbs();

  Assert.AreEqual(2, Length(Lista));
  Assert.AreEqual(10, Lista[0].Id);
  Assert.AreEqual('000001', Lista[0].Codigo);
  Assert.IsTrue(Lista[0].InicioVigencia = EncodeDate(2026, 1, 1));
  Assert.IsTrue(Lista[0].FimVigencia.IsNull, 'Vigencia final nula deve ser preservada.');
  Assert.IsTrue(Lista[0].TipoOperacao.IsNull, 'Tipo de operacao nulo deve ser preservado.');
  Assert.IsTrue(Lista[0].CodigoLocalFornecimentoDfe.HasValue);
  Assert.AreEqual(28, Lista[0].CodigoLocalFornecimentoDfe.Value);
  Assert.IsTrue(
    Lista[0].CodigoLocalIncidencia = LocalIncidenciaEnumUnit.liLocalPrestacao,
    'Codigo 4 deve mapear para liLocalPrestacao.'
  );

  Assert.AreEqual(11, Lista[1].Id);
  Assert.IsTrue(Lista[1].FimVigencia.Value = EncodeDate(2026, 12, 31));
  Assert.AreEqual('Tipo X', Lista[1].TipoOperacao.ToText(''));
  Assert.IsTrue(Lista[1].CodigoLocalFornecimentoDfe.IsNull, 'Codigo DFe nulo deve ser preservado.');
  Assert.IsTrue(
    Lista[1].CodigoLocalIncidencia = LocalIncidenciaEnumUnit.liUnassigned,
    'Ausencia do codigo tipado deve mapear para liUnassigned.'
  );

  Assert.IsTrue(FHttp.FoiChamado(Url('INDICADOR_OPERACAO_IBS_CBS')));
  Assert.IsTrue(FHttp.FoiChamado(NEXT_INDICADOR_HTTPS));
end;

procedure TTestCalculadoraApiReader.DeveFalharQuandoCodigoLocalIncidenciaInvalido;
var
  Falhou: Boolean;
begin
  FHttp.ConfigurarResposta(Url('INDICADOR_OPERACAO_IBS_CBS'), ENVELOPE_INDICADOR_ENUM_INVALIDO);

  Falhou := False;
  try
    FReader.ObterIndicadoresOperacaoIbsCbs();
  except
    on E: Exception do
      Falhou := True;
  end;

  Assert.IsTrue(Falhou, 'Codigo de local de incidencia fora de 1..7 deve abortar a leitura.');
end;

procedure TTestCalculadoraApiReader.DeveLerClassificacoesNbsIndOpLcComFlagsEDatas;
var
  Lista: IndicadoresOpNbsClassificacaoEtd;
begin
  FHttp.ConfigurarResposta(Url('CLASSIF_NBS_INDOP_LC'), ENVELOPE_CLASSIF);

  Lista := FReader.ObterClassificacoesNbsIndOpLc();

  Assert.AreEqual(2, Length(Lista));
  Assert.AreEqual(100, Lista[0].Id);
  Assert.AreEqual('1.01', Lista[0].ListaServicosCd);
  Assert.AreEqual('1.0101', Lista[0].NbsCd);
  Assert.AreEqual(10, Lista[0].IndiceOperacaoId);
  Assert.AreEqual(2, Lista[0].ClassificacaoTributariaId);
  Assert.IsTrue(Lista[0].InicioVigencia = EncodeDate(2026, 1, 1));
  Assert.IsTrue(Lista[0].FimVigencia.IsNull, 'Vigencia final nula deve ser preservada.');
  Assert.IsTrue(Lista[0].InPrestacaoOnerosa, 'Flag 1 deve mapear para True.');
  Assert.IsFalse(Lista[0].InAquisicaoExterior, 'Flag 0 deve mapear para False.');

  Assert.AreEqual(101, Lista[1].Id);
  Assert.IsTrue(Lista[1].FimVigencia.Value = EncodeDate(2026, 12, 31));
  Assert.IsFalse(Lista[1].InPrestacaoOnerosa, 'Flag 0 deve mapear para False.');
  Assert.IsTrue(Lista[1].InAquisicaoExterior, 'Flag 1 deve mapear para True.');

  Assert.IsTrue(FHttp.FoiChamado(Url('CLASSIF_NBS_INDOP_LC')));
end;

procedure TTestCalculadoraApiReader.DeveFalharQuandoTruncatedNaListaServicosLC116;
var
  Falhou: Boolean;
begin
  FHttp.ConfigurarResposta(Url('LISTA_SERVICOS_LC_116'), ENVELOPE_LC116_TRUNCADO);

  Falhou := False;
  try
    FReader.ObterListaServicosLC116();
  except
    on E: Exception do
    begin
      Falhou := True;
      Assert.IsTrue(E.Message.Contains('truncated'));
      Assert.IsFalse(E.Message.Contains(FToken));
    end;
  end;

  Assert.IsTrue(Falhou, 'Deveria abortar quando truncated=true.');
  Assert.AreEqual(1, FHttp.TotalDeChamadas);
end;

procedure TTestCalculadoraApiReader.DeveLerAsOitoTabelasDoSimplesPelasUrlsDaFonte;
var
  Atividades: AtividadesSimplesNacionalEtd;
  TiposReceita: TiposReceitaBrutaSimplesNacionalEtd;
  Regimes: RegimesApuracaoSimplesNacionalEtd;
  Enquadramentos: EnquadramentosRegimeSimplesNacionalEtd;
  TiposCalculo: TiposDfeCalculoSimplesNacionalEtd;
  TiposAtividade: TiposDfeAtividadeSimplesNacionalEtd;
  Transicoes: TransicoesAliquotaCompraGovSimplesNacionalEtd;
  Situacoes: SituacoesIssParAliquotaSimplesNacionalEtd;
begin
  FHttp.ConfigurarResposta(Url('ATIVIDADE_SIMPLES_NACIONAL'), ENVELOPE_ATIVIDADE_SIMPLES);
  FHttp.ConfigurarResposta(Url('TIPO_RECEITA_BRUTA_SIMPLES_NACIONAL'), ENVELOPE_TRBS);
  FHttp.ConfigurarResposta(Url('REGIME_APURACAO_SIMPLES_NACIONAL'), ENVELOPE_REGIME);
  FHttp.ConfigurarResposta(Url('ENQUADRAMENTO_REGIME_SIMPLES_NACIONAL'), ENVELOPE_ENQUADRAMENTO);
  FHttp.ConfigurarResposta(Url('TIPO_DFE_CALCULO_SIMPLES_NACIONAL'), ENVELOPE_TDCS);
  FHttp.ConfigurarResposta(Url('TIPO_DFE_ATIVIDADE_SIMPLES_NACIONAL'), ENVELOPE_TDAS);
  FHttp.ConfigurarResposta(Url('TRANSICAO_ALIQUOTA_COMPRA_GOV_SIMPLES_NACIONAL'), ENVELOPE_TRANSICAO);
  FHttp.ConfigurarResposta(Url('SITUACAO_ISS_PAR_ALIQUOTA_SIMPLES_NACIONAL'), ENVELOPE_SIPA);

  Atividades := FReader.ObterAtividadesSimplesNacional();
  TiposReceita := FReader.ObterTiposReceitaBrutaSimplesNacional();
  Regimes := FReader.ObterRegimesApuracaoSimplesNacional();
  Enquadramentos := FReader.ObterEnquadramentosRegimeSimplesNacional();
  TiposCalculo := FReader.ObterTiposDfeCalculoSimplesNacional();
  TiposAtividade := FReader.ObterTiposDfeAtividadeSimplesNacional();
  Transicoes := FReader.ObterTransicoesAliquotaCompraGovSimplesNacional();
  Situacoes := FReader.ObterSituacoesIssParAliquotaSimplesNacional();

  Assert.AreEqual(1, Length(Atividades));
  Assert.AreEqual(1, Length(TiposReceita));
  Assert.AreEqual(1, Length(Regimes));
  Assert.AreEqual(1, Length(Enquadramentos));
  Assert.AreEqual(1, Length(TiposCalculo));
  Assert.AreEqual(1, Length(TiposAtividade));
  Assert.AreEqual(1, Length(Transicoes));
  Assert.AreEqual(1, Length(Situacoes));

  Assert.IsTrue(FHttp.FoiChamado(Url('ATIVIDADE_SIMPLES_NACIONAL')));
  Assert.IsTrue(FHttp.FoiChamado(Url('TIPO_RECEITA_BRUTA_SIMPLES_NACIONAL')));
  Assert.IsTrue(FHttp.FoiChamado(Url('REGIME_APURACAO_SIMPLES_NACIONAL')));
  Assert.IsTrue(FHttp.FoiChamado(Url('ENQUADRAMENTO_REGIME_SIMPLES_NACIONAL')));
  Assert.IsTrue(FHttp.FoiChamado(Url('TIPO_DFE_CALCULO_SIMPLES_NACIONAL')));
  Assert.IsTrue(FHttp.FoiChamado(Url('TIPO_DFE_ATIVIDADE_SIMPLES_NACIONAL')));
  Assert.IsTrue(FHttp.FoiChamado(Url('TRANSICAO_ALIQUOTA_COMPRA_GOV_SIMPLES_NACIONAL')));
  Assert.IsTrue(FHttp.FoiChamado(Url('SITUACAO_ISS_PAR_ALIQUOTA_SIMPLES_NACIONAL')));
end;

procedure TTestCalculadoraApiReader.DeveSeguirPaginacaoDaTabelaDoSimples;
var
  Lista: TransicoesAliquotaCompraGovSimplesNacionalEtd;
begin
  FHttp.ConfigurarResposta(
    Url('TRANSICAO_ALIQUOTA_COMPRA_GOV_SIMPLES_NACIONAL'),
    ENVELOPE_TRANSICAO_PAGINA_1
  );
  FHttp.ConfigurarResposta(NEXT_TRANSICAO_HTTPS, ENVELOPE_TRANSICAO_PAGINA_2);

  Lista := FReader.ObterTransicoesAliquotaCompraGovSimplesNacional();

  Assert.AreEqual(2, Length(Lista));
  Assert.AreEqual(1, Lista[0].Id);
  Assert.AreEqual(2, Lista[1].Id);
  Assert.IsTrue(FHttp.FoiChamado(NEXT_TRANSICAO_HTTPS));
end;

procedure TTestCalculadoraApiReader.DeveFalharQuandoTabelaDoSimplesVierTruncadaOuComErro;
var
  Falhou: Boolean;
begin
  FHttp.ConfigurarResposta(Url('ATIVIDADE_SIMPLES_NACIONAL'), ENVELOPE_ATIVIDADE_TRUNCADO);

  Falhou := False;
  try
    FReader.ObterAtividadesSimplesNacional();
  except
    on E: Exception do
    begin
      Falhou := True;
      Assert.IsTrue(E.Message.Contains('truncated'));
    end;
  end;

  Assert.IsTrue(Falhou, 'Deveria abortar quando truncated=true.');

  FHttp.ConfigurarResposta(
    Url('TRANSICAO_ALIQUOTA_COMPRA_GOV_SIMPLES_NACIONAL'),
    ENVELOPE_TRANSICAO_OK_FALSO
  );

  Falhou := False;
  try
    FReader.ObterTransicoesAliquotaCompraGovSimplesNacional();
  except
    on E: Exception do
    begin
      Falhou := True;
      Assert.IsTrue(E.Message.Contains('ok'));
    end;
  end;

  Assert.IsTrue(Falhou, 'Deveria abortar quando ok=false.');
end;

procedure TTestCalculadoraApiReader.DevePreservarNulosDasTabelasDoSimples;
var
  Atividades: AtividadesSimplesNacionalEtd;
  TiposReceita: TiposReceitaBrutaSimplesNacionalEtd;
  Regimes: RegimesApuracaoSimplesNacionalEtd;
  Enquadramentos: EnquadramentosRegimeSimplesNacionalEtd;
  TiposCalculo: TiposDfeCalculoSimplesNacionalEtd;
  TiposAtividade: TiposDfeAtividadeSimplesNacionalEtd;
  Transicoes: TransicoesAliquotaCompraGovSimplesNacionalEtd;
  Situacoes: SituacoesIssParAliquotaSimplesNacionalEtd;
begin
  FHttp.ConfigurarResposta(Url('ATIVIDADE_SIMPLES_NACIONAL'), ENVELOPE_ATIVIDADE_NULOS);
  FHttp.ConfigurarResposta(Url('TIPO_RECEITA_BRUTA_SIMPLES_NACIONAL'), ENVELOPE_TRBS);
  FHttp.ConfigurarResposta(Url('REGIME_APURACAO_SIMPLES_NACIONAL'), ENVELOPE_REGIME_SOMENTE_RECEITA);
  FHttp.ConfigurarResposta(Url('ENQUADRAMENTO_REGIME_SIMPLES_NACIONAL'), ENVELOPE_ENQUADRAMENTO_NULOS);
  FHttp.ConfigurarResposta(Url('TIPO_DFE_CALCULO_SIMPLES_NACIONAL'), ENVELOPE_TDCS_NULOS);
  FHttp.ConfigurarResposta(Url('TIPO_DFE_ATIVIDADE_SIMPLES_NACIONAL'), ENVELOPE_TDAS);
  FHttp.ConfigurarResposta(Url('TRANSICAO_ALIQUOTA_COMPRA_GOV_SIMPLES_NACIONAL'), ENVELOPE_TRANSICAO);
  FHttp.ConfigurarResposta(Url('SITUACAO_ISS_PAR_ALIQUOTA_SIMPLES_NACIONAL'), ENVELOPE_SIPA);

  Atividades := FReader.ObterAtividadesSimplesNacional();
  TiposReceita := FReader.ObterTiposReceitaBrutaSimplesNacional();
  Regimes := FReader.ObterRegimesApuracaoSimplesNacional();
  Enquadramentos := FReader.ObterEnquadramentosRegimeSimplesNacional();
  TiposCalculo := FReader.ObterTiposDfeCalculoSimplesNacional();
  TiposAtividade := FReader.ObterTiposDfeAtividadeSimplesNacional();
  Transicoes := FReader.ObterTransicoesAliquotaCompraGovSimplesNacional();
  Situacoes := FReader.ObterSituacoesIssParAliquotaSimplesNacional();

  Assert.IsTrue(Atividades[0].AnexoSemFatorR.IsNull);
  Assert.IsTrue(Atividades[0].AnexoComFatorR.IsNull);
  Assert.IsTrue(Atividades[0].CAtivSN.IsNull);
  Assert.IsTrue(Atividades[0].FimVigencia.IsNull);

  Assert.IsTrue(TiposReceita[0].VocabularioRegime.IsNull);
  Assert.IsTrue(TiposReceita[0].FimVigencia.IsNull);

  Assert.IsTrue(Regimes[0].InGeraIbs.IsNull);
  Assert.IsTrue(Regimes[0].DestinoDevido.IsNull);
  Assert.IsTrue(Regimes[0].DestinoPendenteSuspenso.IsNull);
  Assert.IsTrue(Regimes[0].FimVigencia.IsNull);

  Assert.IsTrue(Enquadramentos[0].Crt.IsNull);
  Assert.IsTrue(Enquadramentos[0].TpRegimeIbsCbs.IsNull);
  Assert.IsTrue(Enquadramentos[0].OpSimpNac.IsNull);
  Assert.IsTrue(Enquadramentos[0].RegApIbsCbsSn.IsNull);
  Assert.IsTrue(Enquadramentos[0].FimVigencia.IsNull);

  Assert.IsTrue(TiposCalculo[0].CasasAliquotaCalculo.IsNull);
  Assert.IsTrue(TiposCalculo[0].MaximoItens.IsNull);
  Assert.IsTrue(TiposCalculo[0].FimVigencia.IsNull);

  Assert.IsTrue(TiposAtividade[0].FimVigencia.IsNull);
  Assert.IsTrue(Transicoes[0].FimVigencia.IsNull);
  Assert.IsTrue(Situacoes[0].FimVigencia.IsNull);
end;

procedure TTestCalculadoraApiReader.DeveDistinguirZeroRealDeNulo;
var
  Enquadramentos: EnquadramentosRegimeSimplesNacionalEtd;
  TiposCalculo: TiposDfeCalculoSimplesNacionalEtd;
  Regimes: RegimesApuracaoSimplesNacionalEtd;
begin
  FHttp.ConfigurarResposta(Url('ENQUADRAMENTO_REGIME_SIMPLES_NACIONAL'), ENVELOPE_ENQUADRAMENTO);
  FHttp.ConfigurarResposta(Url('TIPO_DFE_CALCULO_SIMPLES_NACIONAL'), ENVELOPE_TDCS);
  FHttp.ConfigurarResposta(Url('REGIME_APURACAO_SIMPLES_NACIONAL'), ENVELOPE_REGIME_GERA_IBS_ZERO);

  Enquadramentos := FReader.ObterEnquadramentosRegimeSimplesNacional();
  TiposCalculo := FReader.ObterTiposDfeCalculoSimplesNacional();
  Regimes := FReader.ObterRegimesApuracaoSimplesNacional();

  Assert.IsTrue(Enquadramentos[0].Crt.HasValue);
  Assert.AreEqual(0, Enquadramentos[0].Crt.Value);
  Assert.IsTrue(Enquadramentos[0].TpRegimeIbsCbs.IsNull);

  Assert.IsTrue(TiposCalculo[0].CasasAliquotaCalculo.HasValue);
  Assert.AreEqual(0, TiposCalculo[0].CasasAliquotaCalculo.Value);
  Assert.IsTrue(TiposCalculo[0].MaximoItens.IsNull);

  Assert.IsFalse(Regimes[0].InGeraIbs.IsNull);
  Assert.IsFalse(Regimes[0].InGeraIbs.Value);
end;

procedure TTestCalculadoraApiReader.DeveTruncarDataComHoraParaODia;
var
  Lista: TransicoesAliquotaCompraGovSimplesNacionalEtd;
begin
  FHttp.ConfigurarResposta(
    Url('TRANSICAO_ALIQUOTA_COMPRA_GOV_SIMPLES_NACIONAL'),
    ENVELOPE_TRANSICAO_DATA_COM_HORA
  );

  Lista := FReader.ObterTransicoesAliquotaCompraGovSimplesNacional();

  Assert.AreEqual(1, Length(Lista));
  Assert.IsTrue(Lista[0].InicioVigencia = EncodeDate(2027, 1, 1));
  Assert.IsTrue(Lista[0].FimVigencia.HasValue);
  Assert.IsTrue(Lista[0].FimVigencia.Value = EncodeDate(2027, 6, 30));
end;

procedure TTestCalculadoraApiReader.DeveLerFatorCurrencyExato;
var
  Lista: TransicoesAliquotaCompraGovSimplesNacionalEtd;
  I: Integer;
const
  VALORES: array[0..5] of string = (
    '1', '1', '0.5', '0.1', '0.1', '0.0001'
  );
begin
  FHttp.ConfigurarResposta(
    Url('TRANSICAO_ALIQUOTA_COMPRA_GOV_SIMPLES_NACIONAL'),
    ENVELOPE_TRANSICAO_FATORES_EXATOS
  );

  Lista := FReader.ObterTransicoesAliquotaCompraGovSimplesNacional();

  Assert.AreEqual(6, Length(Lista));

  for I := 0 to 5 do
    Assert.IsTrue(
      DecimalCalculo.DeCurrency(Lista[I].Fator).Igual(DecimalCalculo.DeTexto(VALORES[I])),
      'Fator ' + IntToStr(I) + ' deve ser exato.'
    );
end;

procedure TTestCalculadoraApiReader.DeveLerFlagsEIdsComOsTiposDaLinha;
var
  Atividades: AtividadesSimplesNacionalEtd;
  Regimes: RegimesApuracaoSimplesNacionalEtd;
begin
  FHttp.ConfigurarResposta(Url('ATIVIDADE_SIMPLES_NACIONAL'), ENVELOPE_ATIVIDADE_SIMPLES);
  FHttp.ConfigurarResposta(Url('REGIME_APURACAO_SIMPLES_NACIONAL'), ENVELOPE_REGIME);

  Atividades := FReader.ObterAtividadesSimplesNacional();
  Regimes := FReader.ObterRegimesApuracaoSimplesNacional();

  Assert.AreEqual(1, Atividades[0].Id);
  Assert.IsTrue(Atividades[0].InNaoTributavel);
  Assert.IsFalse(Atividades[0].InIssNoSimples);
  Assert.IsTrue(Atividades[0].InAdmiteBeneficioMunicipal);

  Assert.AreEqual(1, Regimes[0].Id);
  Assert.IsFalse(Regimes[0].InGeraIbs.IsNull);
  Assert.IsTrue(Regimes[0].InGeraIbs.Value);
end;

procedure TTestCalculadoraApiReader.DeveLerSituacoesIssComCamposDaFonte;
var
  Lista: SituacoesIssParAliquotaSimplesNacionalEtd;
begin
  FHttp.ConfigurarResposta(Url('SITUACAO_ISS_PAR_ALIQUOTA_SIMPLES_NACIONAL'), ENVELOPE_SIPA);

  Lista := FReader.ObterSituacoesIssParAliquotaSimplesNacional();

  Assert.AreEqual(1, Length(Lista));
  Assert.AreEqual(1, Lista[0].Id);
  Assert.AreEqual('CRT', Lista[0].Campo);
  Assert.AreEqual(1, Lista[0].Valor);
  Assert.AreEqual('ISS_NAO_INCIDE', Lista[0].Regra);
  Assert.AreEqual('SEM_REDISTRIBUICAO', Lista[0].TipoAliquota);
  Assert.AreEqual(1, Lista[0].Ordem);
  Assert.IsTrue(Lista[0].InicioVigencia = EncodeDate(2026, 1, 1));
  Assert.IsTrue(Lista[0].FimVigencia.IsNull);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestCalculadoraApiReader);

end.
