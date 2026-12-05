unit Test_SimplesNacionalNaoAssistidoService;

interface

uses
  SysUtils,
  DUnitX.TestFramework,
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  StringNullableUnit,
  CurrencyNullableUnit,
  BooleanNullableUnit,
  DecimalCalculoUnit,
  DecimalCalculoNullableUnit,
  EstadoItemSimplesEnumUnit,
  MotivoNaoCalculoSimplesEnumUnit,
  MotivoResolucaoAliquotaUnit,
  RegraAliquotaSimplesEnumUnit,
  TipoAliquotaSimplesEnumUnit,
  VocabularioRegimeSimplesEnumUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  CodigoValidacaoSimplesUnit,
  TipoReceitaBrutaSimplesUnit,
  ParametrizacaoSimplesNacionalUnit,
  ParAliquotasSimplesUnit,
  AliquotasEfetivasInputUnit,
  OperacaoSimplesNaoAssistidaInputUnit,
  ErroDetalheUnit,
  ObjetoSimplesDomainUnit,
  ObservabilidadeSimplesDomainUnit,
  TributosSimplesDomainUnit,
  ResolucaoAliquotaItemDomainUnit,
  TotalSimplesDomainUnit,
  IParametrizacaoSimplesNacionalRepositoryUnit,
  IClassificacaoTributariaSimplesRepositoryUnit,
  SimplesNacionalNaoAssistidoServiceUnit,
  FakeParametrizacaoSimplesNacionalRepositoryUnit,
  StubClassificacaoTributariaSimplesRepositoryUnit,
  CargaSimplesNacionalTesteUnit;

type
  [TestFixture]
  TTestSimplesNacionalNaoAssistidoService = class
  private
    FParametrizacao: IParametrizacaoSimplesNacionalRepository;
    FClassificacao: IClassificacaoTributariaSimplesRepository;
    FService: ISimplesNacionalNaoAssistidoService;
    FCargaFake: FakeParametrizacaoSimplesNacionalRepository;
    procedure ConfigurarParametrizacao(
      const AParametrizacao: ParametrizacaoSimplesNacional);
    function Processar(const AAliquotas: AliquotasEfetivasInput;
      const AItens: ItemSimplesUnificadoInputArray): ObservabilidadeSimplesDomain;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure DeveEscolherParUnicoDoAnexoPelaAtividade;
    [Test]
    procedure DevePreservarPrecisaoIntegralDaAliquota;
    [Test]
    procedure DeveAvisarDivergenciaEntreRegimeEImpedimentoDoSublimite;
    [Test]
    procedure DeveSuspenderExportacaoIndiretaNaOperacao;
    [Test]
    procedure DeveTratarAtividade90SemAliquota;
    [Test]
    procedure DeveNaoCalcularAtividadeDesconhecida;
    [Test]
    procedure DeveMarcarItemNaoImplementado;
    [Test]
    procedure DeveSomenteInformarReceitaQuandoOptanteRegular;
    [Test]
    procedure DeveRejeitarOperacaoSemLinhaDeAliquotas;
    [Test]
    procedure DeveFalharItemQuandoCbsExigidaAusente;
    [Test]
    procedure DeveFalharItemQuandoIbsExigidaAusente;
    [Test]
    procedure DeveIgnorarIbsAusenteQuandoRegimeNaoGeraIbs;
    [Test]
    procedure DeveAceitarAnexoNaoUsadoAusente;
    [Test]
    procedure DeveRejeitarAliquotaInvalidaEmAnexoNaoUsado;
    [Test]
    procedure DeveCalcularNfceComMesmaParametrizacaoDaNfe;
    [Test]
    procedure DeveCalcularItemAposCorrecaoDaAliquota;
    [Test]
    procedure DeveNaoCalcularItemSemAtividade;
    [Test]
    procedure DeveInformarMotivoDeAtividadeDesconhecida;
    [Test]
    procedure DeveNaoCalcularAtividadeInadmissivelNoDocumento;
    [Test]
    procedure DevePriorizarRegimeSobreMotivoDaAtividade;
    [Test]
    procedure DeveAceitarAliquotasDeQuatroCasasDentroDoLimite;
    [Test]
    procedure DeveRejeitarAliquotaComQuatroDigitosInteiros;
    [Test]
    procedure DeveRejeitarAliquotaNegativa;
    [Test]
    procedure DeveCompletarCodigoDeAtividadeComUmDigito;
    [Test]
    procedure DeveRejeitarAliquotaComMaisDeTrintaEQuatroCasas;
    [Test]
    procedure DeveAplicarIndicadorDeImpostoSeletivoVigenteNaData;
    [Test]
    procedure DeveValidarCamposObrigatoriosDoItem;
    [Test]
    procedure DeveRejeitarBaseNegativaOuForaDoFormato;
    [Test]
    procedure DeveRejeitarValorNegativoForaDoFormato;
    [Test]
    procedure DeveRejeitarCurrencyMinimoComoForaDoFormato;
    [Test]
    procedure DeveRejeitarAliquotaNegativaForaDoFormato;
    [Test]
    procedure DeveTratarClassificacaoMaiorQueSeisCaracteresComoNaoEncontrada;
    [Test]
    procedure DeveRejeitarClassificacaoAusenteDesconhecidaOuIncompativel;
    [Test]
    procedure DeveRejeitarTipoReceitaSemParametrizacao;
    [Test]
    procedure DeveRejeitarAtividadeNaoTributavelComReceita;
    [Test]
    procedure DeveTotalizarValoresPublicadosDosItensCalculados;
    [Test]
    procedure DeveTotalizarOperacaoMistaSomandoValoresPublicados;
    [Test]
    procedure DeveOmitirTotalQuandoNenhumItemTemValores;
    [Test]
    procedure DeveOrdenarObjetosPorNumero;
    [Test]
    procedure DeveRejeitarTpEnteGovInvalido;
    [Test]
    procedure DeveValidarTpEnteGovNaOrdemEntreDataEItens;
    [Test]
    procedure DeveRejeitarCompraGovernamentalSemFatorVigente;
    [Test]
    procedure DeveDeslocarAliquotasNaCompraGovernamentalComCarga;
    [Test]
    procedure DeveAplicarFatorZeroDaCargaSemDeslocamento;
  end;

implementation

function DataPadrao: TDateTime;
begin
  Result := EncodeDate(2027, 3, 15);
end;

function TextoOuNulo(const ATexto: string): StringNullable;
begin
  if ATexto = '' then
    Result := StringNullable.NullInstance
  else
    Result := StringNullable.Create(ATexto);
end;

function Moeda(const ATexto: string): CurrencyNullable;
var
  Valor: DecimalCalculo;
begin
  if ATexto = '' then
    Result := CurrencyNullable.NullInstance
  else
  begin
    Valor := DecimalCalculo.DeTexto(ATexto);
    Result := CurrencyNullable.Create(Valor.ParaCurrency);
  end;
end;

function MoedaMinima: CurrencyNullable;
var
  Valor: Currency;
  Bruto: Int64;
begin
  Bruto := Low(Int64);
  Move(Bruto, Valor, SizeOf(Valor));
  Result := CurrencyNullable.Create(Valor);
end;

function Aliquota(const ATexto: string): DecimalCalculoNullable;
begin
  if ATexto = '' then
    Result := DecimalCalculoNullable.Nulo
  else
    Result := DecimalCalculoNullable.Create(DecimalCalculo.DeTexto(ATexto));
end;

function ParInput(const ACbs, AIbs: string): ParAliquotasInput;
begin
  Result := ParAliquotasInput.Create(Aliquota(ACbs), Aliquota(AIbs));
end;

function AnexoParUnico(const ACbs, AIbs: string): AnexoParUnicoInput;
begin
  Result := AnexoParUnicoInput.Create(Aliquota(ACbs), Aliquota(AIbs));
end;

function AnexoComIss(const ACbs, AIbs, ASemCbs,
  ASemIbs: string): AnexoComIssInput;
begin
  if (ASemCbs = '') and (ASemIbs = '') then
    Result := AnexoComIssInput.Create(Aliquota(ACbs), Aliquota(AIbs),
      ParAliquotasInput.NullInstance)
  else
    Result := AnexoComIssInput.Create(Aliquota(ACbs), Aliquota(AIbs),
      ParInput(ASemCbs, ASemIbs));
end;

function Item(ANumero: Integer; const ACAtivSN, ACClassTrib, ABase,
  AIs: string): ItemSimplesUnificadoInput;
begin
  Result := ItemSimplesUnificadoInput.Create(IntegerNullable.Create(ANumero),
    TextoOuNulo(ACAtivSN), TextoOuNulo(ACClassTrib), Moeda(ABase), Moeda(AIs));
end;

function ItemSemNumero(const ACAtivSN, ACClassTrib, ABase,
  AIs: string): ItemSimplesUnificadoInput;
begin
  Result := ItemSimplesUnificadoInput.Create(IntegerNullable.NullInstance,
    TextoOuNulo(ACAtivSN), TextoOuNulo(ACClassTrib), Moeda(ABase), Moeda(AIs));
end;

function Linha(const AAnexoI, AAnexoII: AnexoParUnicoInput;
  const AAnexoIII, AAnexoIV, AAnexoV: AnexoComIssInput): AliquotasEfetivasInput;
begin
  Result := AliquotasEfetivasInput.Create(BooleanNullable.Create(True),
    BooleanNullable.Create(False), AAnexoI, AAnexoII, AAnexoIII, AAnexoIV,
    AAnexoV);
end;

function LinhaPadrao: AliquotasEfetivasInput;
begin
  Result := Linha(AnexoParUnico('1.1612', '0.0129'),
    AnexoParUnico('1.1184', '0.0121'), AnexoComIssInput.NullInstance,
    AnexoComIssInput.NullInstance, AnexoComIssInput.NullInstance);
end;

function LinhaAnexoI(const ACbs, AIbs: string): AliquotasEfetivasInput;
begin
  Result := Linha(AnexoParUnico(ACbs, AIbs), AnexoParUnicoInput.NullInstance,
    AnexoComIssInput.NullInstance, AnexoComIssInput.NullInstance,
    AnexoComIssInput.NullInstance);
end;

function Operacao(const AData: DateNullable; ATpDoc, ACrt: Integer;
  const ATpRegime, ATpEnteGov: IntegerNullable;
  const AAliquotas: AliquotasEfetivasInput;
  const AItens: ItemSimplesUnificadoInputArray): OperacaoSimplesNaoAssistidaInput;
  overload;
begin
  Result := OperacaoSimplesNaoAssistidaInput.Create(AData,
    IntegerNullable.Create(ATpDoc), IntegerNullable.Create(ACrt), ATpRegime,
    ATpEnteGov, AAliquotas, AItens);
end;

function Operacao(AData: TDateTime; ATpDoc, ACrt: Integer;
  const ATpRegime: IntegerNullable; const AAliquotas: AliquotasEfetivasInput;
  const AItens: ItemSimplesUnificadoInputArray): OperacaoSimplesNaoAssistidaInput;
  overload;
begin
  Result := Operacao(DateNullable.Create(AData), ATpDoc, ACrt, ATpRegime,
    IntegerNullable.NullInstance, AAliquotas, AItens);
end;

function ParametrizacaoComIndicadorPorVigencia: ParametrizacaoSimplesNacional;
var
  Carga: ParametrizacaoSimplesNacional;
  Tipos: TipoReceitaBrutaSimplesArray;
  I, J: Integer;
begin
  Carga := CargaSimplesNacionalTeste;
  SetLength(Tipos, Length(Carga.TiposReceita) + 1);
  J := 0;
  for I := 0 to High(Carga.TiposReceita) do
    if (Carga.TiposReceita[I].Codigo = 1) and
      (not Carga.TiposReceita[I].VocabularioInformado) then
    begin
      Tipos[J] := TipoReceitaBrutaSimples.Create(1, vrsCrt, False,
        'Receita bruta - interna', True, DecimalCalculo.DeTexto('1.0'), False,
        True, True, False, EncodeDate(2027, 1, 1),
        DateNullable.Create(EncodeDate(2027, 12, 31)));
      Inc(J);
      Tipos[J] := TipoReceitaBrutaSimples.Create(1, vrsCrt, False,
        'Receita bruta - interna', True, DecimalCalculo.DeTexto('1.0'), False,
        True, True, True, EncodeDate(2028, 1, 1),
        DateNullable.NullInstance);
      Inc(J);
    end
    else
    begin
      Tipos[J] := Carga.TiposReceita[I];
      Inc(J);
    end;
  Result := ParametrizacaoSimplesNacional.Create(0, Tipos, Carga.Regimes,
    Carga.Enquadramentos, Carga.TiposDfeCalculo, Carga.Atividades,
    Carga.TiposDfeAtividade, Carga.Transicoes);
end;

function ParametrizacaoSemTransicoes: ParametrizacaoSimplesNacional;
var
  Carga: ParametrizacaoSimplesNacional;
begin
  Carga := CargaSimplesNacionalTeste;
  Result := ParametrizacaoSimplesNacional.Create(0, Carga.TiposReceita,
    Carga.Regimes, Carga.Enquadramentos, Carga.TiposDfeCalculo,
    Carga.Atividades, Carga.TiposDfeAtividade, nil);
end;

procedure AssertValor(const AEsperado: string;
  const AAtual: CurrencyNullable);
var
  Atual, Esperado: DecimalCalculo;
begin
  Assert.IsTrue(AAtual.HasValue, 'Valor ausente; esperado ' + AEsperado);
  Atual := DecimalCalculo.DeCurrency(AAtual.Value);
  Esperado := DecimalCalculo.DeTexto(AEsperado);
  Assert.AreEqual(0, Atual.Comparar(Esperado), 'Valor esperado ' + AEsperado);
end;

procedure AssertAusente(const AAtual: CurrencyNullable);
begin
  Assert.IsFalse(AAtual.HasValue);
end;

procedure AssertAliquota(const AEsperado: string;
  const AAtual: DecimalCalculoNullable);
var
  Atual: DecimalCalculo;
begin
  Assert.IsTrue(AAtual.HasValue, 'Alíquota ausente; esperado ' + AEsperado);
  Atual := AAtual.Value;
  Assert.AreEqual(0, Atual.Comparar(DecimalCalculo.DeTexto(AEsperado)),
    'Alíquota esperada ' + AEsperado);
end;

procedure AssertErro(const AErro: ErroDetalhe;
  ACodigo: CodigoValidacaoSimples; const APonteiro, ADetalhe: string);
begin
  Assert.AreEqual(Ord(ACodigo), Ord(AErro.Codigo));
  Assert.AreEqual(APonteiro, AErro.Ponteiro);
  if ADetalhe <> '' then
    Assert.AreEqual(ADetalhe, AErro.Detalhe);
end;

procedure AssertMotivo(const AObjeto: ObjetoSimplesDomain;
  ACodigo: MotivoNaoCalculoSimplesEnum; const ADescricao: string);
begin
  Assert.IsFalse(AObjeto.Motivo.IsNull);
  Assert.AreEqual(Ord(ACodigo), Ord(AObjeto.Motivo.Codigo));
  if ADescricao <> '' then
    Assert.AreEqual(ADescricao, AObjeto.Motivo.Descricao);
end;

procedure TTestSimplesNacionalNaoAssistidoService.Setup;
begin
  FClassificacao := StubClassificacaoTributariaSimplesRepository.Create;
  FCargaFake := FakeParametrizacaoSimplesNacionalRepository.Create(
    CargaSimplesNacionalTeste);
  FParametrizacao := FCargaFake;
  FService := SimplesNacionalNaoAssistidoService.Create(FParametrizacao,
    FClassificacao);
end;

procedure TTestSimplesNacionalNaoAssistidoService.TearDown;
begin
  FService := nil;
  FParametrizacao := nil;
  FClassificacao := nil;
  FCargaFake := nil;
end;

procedure TTestSimplesNacionalNaoAssistidoService.ConfigurarParametrizacao(
  const AParametrizacao: ParametrizacaoSimplesNacional);
begin
  FService := nil;
  FParametrizacao := nil;
  FCargaFake := FakeParametrizacaoSimplesNacionalRepository.Create(
    AParametrizacao);
  FParametrizacao := FCargaFake;
  FService := SimplesNacionalNaoAssistidoService.Create(FParametrizacao,
    FClassificacao);
end;

function TTestSimplesNacionalNaoAssistidoService.Processar(
  const AAliquotas: AliquotasEfetivasInput;
  const AItens: ItemSimplesUnificadoInputArray): ObservabilidadeSimplesDomain;
begin
  Result := FService.ProcessarOperacao(Operacao(DataPadrao, 55, 1,
    IntegerNullable.NullInstance, AAliquotas, AItens));
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveEscolherParUnicoDoAnexoPelaAtividade;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  Itens[1] := Item(2, '03', '000001', '500.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(2, Length(R.Objetos));
  Assert.AreEqual(2, Length(R.Resolucao.Itens));
  Assert.IsTrue(R.Oper.TpEnteGov.IsNull);
  Assert.IsTrue(R.Resolucao.FatorR.Value);
  Assert.IsFalse(R.Resolucao.IndSublimite);
  Assert.AreEqual(0, Length(R.Resolucao.Avisos));

  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.AreEqual('I', R.Resolucao.Itens[0].AnexoAplicado.Value);
  Assert.AreEqual(Ord(talParUnico), Ord(R.Resolucao.Itens[0].TipoAliquota));
  Assert.AreEqual(Ord(rgaAnexoSemIss), Ord(R.Resolucao.Itens[0].RegraAliquota));
  AssertAliquota('1.1612', R.Resolucao.Itens[0].PCBSSN);
  AssertValor('11.61', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('0.13', R.Objetos[0].TribCalc.VIBSSN);
  AssertValor('11.74', R.Objetos[0].TribCalc.TotalItem);

  Assert.AreEqual(eisCalculado, R.Objetos[1].Estado);
  Assert.AreEqual('II', R.Resolucao.Itens[1].AnexoAplicado.Value);
  AssertValor('5.59', R.Objetos[1].TribCalc.VCBSSN);
  AssertValor('0.06', R.Objetos[1].TribCalc.VIBSSN);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DevePreservarPrecisaoIntegralDaAliquota;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '01', '000001', '10000.00', '0.00');
  Itens[1] := Item(2, '01', '000001', '100000.00', '0.00');

  R := Processar(LinhaAnexoI('1.16123456789', '0.0129'), Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  AssertValor('116.12', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('1.1612', R.Objetos[0].TribCalc.PCBSSN);
  AssertAliquota('1.16123456789', R.Resolucao.Itens[0].PCBSSN);

  Assert.AreEqual(eisCalculado, R.Objetos[1].Estado);
  AssertValor('1161.23', R.Objetos[1].TribCalc.VCBSSN);
  AssertValor('1.1612', R.Objetos[1].TribCalc.PCBSSN);
  AssertAliquota('1.16123456789', R.Resolucao.Itens[1].PCBSSN);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveAvisarDivergenciaEntreRegimeEImpedimentoDoSublimite;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
  LinhaTeste: AliquotasEfetivasInput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');

  LinhaTeste := AliquotasEfetivasInput.Create(BooleanNullable.Create(True),
    BooleanNullable.Create(True), AnexoParUnico('1.1612', '0.0129'),
    AnexoParUnicoInput.NullInstance, AnexoComIssInput.NullInstance,
    AnexoComIssInput.NullInstance, AnexoComIssInput.NullInstance);
  R := Processar(LinhaTeste, Itens);
  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(1, Length(R.Resolucao.Avisos));
  Assert.IsTrue(Pos('SN_PLENO', R.Resolucao.Avisos[0]) > 0);
  Assert.IsTrue(Pos('(true)', R.Resolucao.Avisos[0]) > 0);

  LinhaTeste := AliquotasEfetivasInput.Create(BooleanNullable.Create(True),
    BooleanNullable.Create(False), AnexoParUnico('2.75', ''),
    AnexoParUnicoInput.NullInstance, AnexoComIssInput.NullInstance,
    AnexoComIssInput.NullInstance, AnexoComIssInput.NullInstance);
  R := FService.ProcessarOperacao(Operacao(DataPadrao, 55, 2,
    IntegerNullable.NullInstance, LinhaTeste, Itens));
  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(1, Length(R.Resolucao.Avisos));
  Assert.IsTrue(Pos('SN_SUBLIMITE', R.Resolucao.Avisos[0]) > 0);
  Assert.IsTrue(Pos('(false)', R.Resolucao.Avisos[0]) > 0);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveSuspenderExportacaoIndiretaNaOperacao;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '550001', '1000.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(4, R.Objetos[0].TribCalc.TpRBSN);
  AssertValor('0.00', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('11.61', R.Objetos[0].TribCalc.VCBSPendSusp);
  AssertValor('0.00', R.Objetos[0].TribCalc.VIBSSN);
  AssertValor('0.13', R.Objetos[0].TribCalc.VIBSPendSusp);
  AssertValor('0.00', R.Objetos[0].TribCalc.TotalItem);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveTratarAtividade90SemAliquota;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '90', '410001', '100.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.AreEqual(Ord(talSemAliquota), Ord(R.Resolucao.Itens[0].TipoAliquota));
  Assert.AreEqual(Ord(rgaAtividadeNaoTributada),
    Ord(R.Resolucao.Itens[0].RegraAliquota));
  Assert.IsTrue(R.Resolucao.Itens[0].AnexoAplicado.IsNull);
  AssertAliquota('0', R.Resolucao.Itens[0].PCBSSN);
  AssertAliquota('0', R.Resolucao.Itens[0].PIBSSN);
  AssertValor('0.00', R.Objetos[0].TribCalc.VCBSSN);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveNaoCalcularAtividadeDesconhecida;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '77', '000001', '100.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisNaoCalculado, R.Objetos[0].Estado);
  AssertMotivo(R.Objetos[0], mncCAtivSNDesconhecido,
    'O código de atividade ''77'' não existe ou não está vigente na data ' +
    'do fato gerador; o IBS e a CBS do item não são calculados.');
  Assert.AreEqual(Ord(mraAtividadeDesconhecida),
    Ord(R.Resolucao.Itens[0].Motivo));
  Assert.AreEqual(Ord(rgaUnassigned),
    Ord(R.Resolucao.Itens[0].RegraAliquota));
  Assert.IsTrue(R.Resolucao.Itens[0].AnexoAplicado.IsNull);
  Assert.IsFalse(R.Resolucao.Itens[0].PCBSSN.HasValue);
  AssertValor('100.00', R.Objetos[0].TribCalc.VRBSNitem);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveMarcarItemNaoImplementado;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '01', '620001', '100.00', '0.00');
  Itens[1] := Item(2, '01', '620001', '-1.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisNaoImplementado, R.Objetos[0].Estado);
  Assert.IsTrue(R.Objetos[0].TribCalc.IsNull);
  Assert.AreEqual(1, Length(R.Objetos[0].Erros));
  AssertErro(R.Objetos[0].Erros[0], cvsVsn027, '#/itens/0/cClassTrib', '');
  Assert.AreEqual(Ord(mraItemNaoImplementado),
    Ord(R.Resolucao.Itens[0].Motivo));
  Assert.AreEqual('01', R.Resolucao.Itens[0].CAtivSN.Value);
  Assert.AreEqual(eisNaoImplementado, R.Objetos[1].Estado);
  Assert.IsTrue(R.Objetos[1].TribCalc.IsNull);
  Assert.AreEqual(1, Length(R.Objetos[1].Erros));
  AssertErro(R.Objetos[1].Erros[0], cvsVsn027, '#/itens/1/cClassTrib', '');
  Assert.IsTrue(R.Total.IsNull);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveSomenteInformarReceitaQuandoOptanteRegular;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '', '000001', '1000.00', '0.00');
  Itens[1] := Item(2, '01', '410001', '500.00', '0.00');

  R := FService.ProcessarOperacao(Operacao(DataPadrao, 55, 1,
    IntegerNullable.Create(1), AliquotasEfetivasInput.NullInstance, Itens));

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(Ord(craSomenteReceita), Ord(R.Oper.RegimeApuracao));
  Assert.IsTrue(R.Resolucao.IsNull);
  Assert.AreEqual(eisNaoCalculado, R.Objetos[0].Estado);
  AssertMotivo(R.Objetos[0], mncRegimeSomenteReceita,
    'O optante apura o IBS e a CBS pelo regime regular, fora do Simples ' +
    'Nacional; o item leva ao Simples apenas a receita bruta.');
  AssertValor('1000.00', R.Objetos[0].TribCalc.VRBSNitem);
  AssertAusente(R.Objetos[0].TribCalc.VBC);
  Assert.AreEqual(1, R.Objetos[0].TribCalc.TpRBSN);
  Assert.AreEqual(eisNaoCalculado, R.Objetos[1].Estado);
  Assert.AreEqual(Ord(mncRegimeSomenteReceita),
    Ord(R.Objetos[1].Motivo.Codigo));
  AssertValor('0.00', R.Objetos[1].TribCalc.VRBSNitem);
  Assert.AreEqual(0, R.Objetos[1].TribCalc.TpRBSN);
  AssertValor('1000.00', R.Total.VRBSNtot);
  AssertAusente(R.Total.VCBSSNtot);
  AssertAusente(R.Total.TotalTributos);
  Assert.AreEqual(1, FCargaFake.ChamadasCarregar);

  R := FService.ProcessarOperacao(Operacao(DataPadrao, 55, 2,
    IntegerNullable.Create(1), AliquotasEfetivasInput.NullInstance, Itens));

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(Ord(craSomenteReceita), Ord(R.Oper.RegimeApuracao));
  Assert.IsTrue(R.Resolucao.IsNull);
  Assert.AreEqual(eisNaoCalculado, R.Objetos[0].Estado);
  Assert.AreEqual(Ord(mncRegimeSomenteReceita),
    Ord(R.Objetos[0].Motivo.Codigo));
  AssertValor('1000.00', R.Objetos[0].TribCalc.VRBSNitem);
  Assert.AreEqual(eisNaoCalculado, R.Objetos[1].Estado);
  Assert.AreEqual(Ord(mncRegimeSomenteReceita),
    Ord(R.Objetos[1].Motivo.Codigo));
  AssertValor('1000.00', R.Total.VRBSNtot);
  AssertAusente(R.Total.VCBSSNtot);
  Assert.AreEqual(2, FCargaFake.ChamadasCarregar);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarOperacaoSemLinhaDeAliquotas;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
  CarregarAntes: Integer;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  CarregarAntes := FCargaFake.ChamadasCarregar;

  R := FService.ProcessarOperacao(Operacao(DataPadrao, 55, 1,
    IntegerNullable.NullInstance, AliquotasEfetivasInput.NullInstance, Itens));
  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(1, Length(R.Erros));
  AssertErro(R.Erros[0], cvsVsn039, '#/aliquotasEfetivas',
    'A linha de alíquotas efetivas do contribuinte (aliquotasEfetivas) é ' +
    'obrigatória no cálculo não assistido quando o regime calcula tributos.');
  Assert.AreEqual(0, Length(R.Objetos));
  Assert.IsTrue(R.Resolucao.IsNull);
  Assert.IsTrue(R.Total.IsNull);
  Assert.AreEqual(CarregarAntes + 1, FCargaFake.ChamadasCarregar);

  R := FService.ProcessarOperacao(Operacao(DataPadrao, 55, 2,
    IntegerNullable.NullInstance, AliquotasEfetivasInput.NullInstance, Itens));
  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(1, Length(R.Erros));
  AssertErro(R.Erros[0], cvsVsn039, '#/aliquotasEfetivas', '');
  Assert.AreEqual(0, Length(R.Objetos));
  Assert.IsTrue(R.Resolucao.IsNull);
  Assert.IsTrue(R.Total.IsNull);
  Assert.AreEqual(CarregarAntes + 2, FCargaFake.ChamadasCarregar);

  R := FService.ProcessarOperacao(Operacao(DataPadrao, 55, 3,
    IntegerNullable.Create(2), AliquotasEfetivasInput.NullInstance, Itens));
  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(1, Length(R.Erros));
  AssertErro(R.Erros[0], cvsVsn039, '#/aliquotasEfetivas', '');
  Assert.AreEqual(0, Length(R.Objetos));
  Assert.IsTrue(R.Resolucao.IsNull);
  Assert.IsTrue(R.Total.IsNull);
  Assert.AreEqual(CarregarAntes + 3, FCargaFake.ChamadasCarregar);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveFalharItemQuandoCbsExigidaAusente;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
  LinhaTeste: AliquotasEfetivasInput;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '03', '000001', '500.00', '0.00');
  Itens[1] := Item(2, '01', '000001', '1000.00', '0.00');
  LinhaTeste := Linha(AnexoParUnico('', '0.0129'),
    AnexoParUnico('1.1184', '0.0121'), AnexoComIssInput.NullInstance,
    AnexoComIssInput.NullInstance, AnexoComIssInput.NullInstance);

  R := Processar(LinhaTeste, Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[1].Estado);
  Assert.IsTrue(R.Objetos[1].TribCalc.IsNull);
  Assert.AreEqual(1, Length(R.Objetos[1].Erros));
  AssertErro(R.Objetos[1].Erros[0], cvsVsn004,
    '#/aliquotasEfetivas/anexoI/pCBSSN',
    'A alíquota pCBSSN do anexo I é exigida para o cálculo do item e não ' +
    'está na linha de alíquotas.');
  Assert.AreEqual(Ord(mraAnexoSemAliquota),
    Ord(R.Resolucao.Itens[1].Motivo));

  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  LinhaTeste := LinhaAnexoI('', '');
  R := Processar(LinhaTeste, Itens);
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  Assert.AreEqual(2, Length(R.Objetos[0].Erros));
  AssertErro(R.Objetos[0].Erros[0], cvsVsn004,
    '#/aliquotasEfetivas/anexoI/pCBSSN', '');
  AssertErro(R.Objetos[0].Erros[1], cvsVsn006,
    '#/aliquotasEfetivas/anexoI/pIBSSN', '');
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveFalharItemQuandoIbsExigidaAusente;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');

  R := Processar(LinhaAnexoI('1.1612', ''), Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  Assert.IsTrue(R.Objetos[0].TribCalc.IsNull);
  Assert.AreEqual(1, Length(R.Objetos[0].Erros));
  AssertErro(R.Objetos[0].Erros[0], cvsVsn006,
    '#/aliquotasEfetivas/anexoI/pIBSSN',
    'A alíquota pIBSSN do anexo I é exigida para o cálculo do item e não ' +
    'está na linha de alíquotas.');
  Assert.AreEqual(Ord(mraResolvida), Ord(R.Resolucao.Itens[0].Motivo));
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveIgnorarIbsAusenteQuandoRegimeNaoGeraIbs;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');

  R := FService.ProcessarOperacao(Operacao(DataPadrao, 55, 2,
    IntegerNullable.NullInstance, LinhaAnexoI('2.75', ''), Itens));

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.AreEqual(0, Length(R.Objetos[0].Erros));
  AssertAusente(R.Objetos[0].TribCalc.PIBSSN);
  AssertAusente(R.Objetos[0].TribCalc.VIBSSN);
  AssertAusente(R.Objetos[0].TribCalc.VIBSPendSusp);
  AssertValor('27.50', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('27.50', R.Objetos[0].TribCalc.TotalItem);
  Assert.IsFalse(R.Resolucao.Itens[0].PIBSSN.HasValue);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveAceitarAnexoNaoUsadoAusente;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');

  R := Processar(LinhaAnexoI('1.1612', '0.0129'), Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  AssertValor('11.61', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('0.13', R.Objetos[0].TribCalc.VIBSSN);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarAliquotaInvalidaEmAnexoNaoUsado;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
  LinhaTeste: AliquotasEfetivasInput;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  LinhaTeste := Linha(AnexoParUnico('1.1612', '0.0129'),
    AnexoParUnicoInput.NullInstance, AnexoComIssInput.NullInstance,
    AnexoComIssInput.NullInstance, AnexoComIss('1000', '-0.03', '', ''));

  R := Processar(LinhaTeste, Itens);

  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(2, Length(R.Erros));
  AssertErro(R.Erros[0], cvsVsn005, '#/aliquotasEfetivas/anexoV/pCBSSN', '');
  AssertErro(R.Erros[1], cvsVsn007, '#/aliquotasEfetivas/anexoV/pIBSSN', '');
  Assert.IsTrue(Pos('não é um número decimal válido', R.Erros[0].Detalhe) > 0);
  Assert.IsTrue(Pos('negativo', R.Erros[1].Detalhe) > 0);
  Assert.AreEqual(0, Length(R.Objetos));
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveCalcularNfceComMesmaParametrizacaoDaNfe;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  Itens[1] := Item(2, '03', '000001', '500.00', '0.00');

  R := FService.ProcessarOperacao(Operacao(DataPadrao, 65, 1,
    IntegerNullable.NullInstance, LinhaPadrao, Itens));

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(65, R.Oper.TpDoc.Value);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.AreEqual('I', R.Resolucao.Itens[0].AnexoAplicado.Value);
  Assert.AreEqual(Ord(talParUnico), Ord(R.Resolucao.Itens[0].TipoAliquota));
  Assert.AreEqual(Ord(rgaAnexoSemIss), Ord(R.Resolucao.Itens[0].RegraAliquota));
  AssertAliquota('1.1612', R.Resolucao.Itens[0].PCBSSN);
  AssertValor('11.61', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('0.13', R.Objetos[0].TribCalc.VIBSSN);

  Assert.AreEqual(eisCalculado, R.Objetos[1].Estado);
  Assert.AreEqual('II', R.Resolucao.Itens[1].AnexoAplicado.Value);
  Assert.AreEqual(Ord(talParUnico), Ord(R.Resolucao.Itens[1].TipoAliquota));
  Assert.AreEqual(Ord(rgaAnexoSemIss), Ord(R.Resolucao.Itens[1].RegraAliquota));
  AssertAliquota('1.1184', R.Resolucao.Itens[1].PCBSSN);
  AssertValor('5.59', R.Objetos[1].TribCalc.VCBSSN);
  AssertValor('0.06', R.Objetos[1].TribCalc.VIBSSN);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveCalcularItemAposCorrecaoDaAliquota;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
  CarregarAntes: Integer;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  CarregarAntes := FCargaFake.ChamadasCarregar;

  R := Processar(LinhaAnexoI('', '0.0129'), Itens);
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  AssertErro(R.Objetos[0].Erros[0], cvsVsn004,
    '#/aliquotasEfetivas/anexoI/pCBSSN', '');

  R := Processar(LinhaAnexoI('1.1612', '0.0129'), Itens);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  AssertValor('11.61', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('0.13', R.Objetos[0].TribCalc.VIBSSN);
  Assert.AreEqual(CarregarAntes + 2, FCargaFake.ChamadasCarregar);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveNaoCalcularItemSemAtividade;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  Itens[1] := Item(2, '', '000001', '1000.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.IsTrue(R.Objetos[0].Motivo.IsNull);
  Assert.AreEqual(eisNaoCalculado, R.Objetos[1].Estado);
  AssertMotivo(R.Objetos[1], mncCAtivSNAusente,
    'O código de atividade do Simples Nacional (cAtivSN) não foi informado; ' +
    'sem ele o IBS e a CBS do item não são calculados (NT 2026.005, §5.3.3).');
  AssertValor('1000.00', R.Objetos[1].TribCalc.VRBSNitem);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveInformarMotivoDeAtividadeDesconhecida;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '99', '000001', '1000.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.AreEqual(eisNaoCalculado, R.Objetos[0].Estado);
  AssertMotivo(R.Objetos[0], mncCAtivSNDesconhecido,
    'O código de atividade ''99'' não existe ou não está vigente na data ' +
    'do fato gerador; o IBS e a CBS do item não são calculados.');
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveNaoCalcularAtividadeInadmissivelNoDocumento;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '07', '000001', '1000.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisNaoCalculado, R.Objetos[0].Estado);
  AssertMotivo(R.Objetos[0], mncCAtivSNInadmissivelNoDocumento,
    'A atividade ''07'' não é admitida no tipo de documento NF-e (tpDoc 55); ' +
    'o IBS e a CBS do item não são calculados.');
  Assert.AreEqual(Ord(rgaDocumento), Ord(R.Resolucao.Itens[0].RegraAliquota));
  Assert.AreEqual(Ord(mraAtividadeInadmissivelNoDocumento),
    Ord(R.Resolucao.Itens[0].Motivo));
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DevePriorizarRegimeSobreMotivoDaAtividade;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
  I: Integer;
begin
  SetLength(Itens, 3);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  Itens[1] := Item(2, '', '000001', '1000.00', '0.00');
  Itens[2] := Item(3, '99', '000001', '1000.00', '0.00');

  R := FService.ProcessarOperacao(Operacao(DataPadrao, 55, 1,
    IntegerNullable.Create(1), AliquotasEfetivasInput.NullInstance, Itens));

  Assert.AreEqual(Ord(craSomenteReceita), Ord(R.Oper.RegimeApuracao));
  Assert.IsTrue(R.Resolucao.IsNull);
  for I := 0 to High(R.Objetos) do
  begin
    Assert.AreEqual(eisNaoCalculado, R.Objetos[I].Estado);
    Assert.AreEqual(Ord(mncRegimeSomenteReceita),
      Ord(R.Objetos[I].Motivo.Codigo));
  end;
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveAceitarAliquotasDeQuatroCasasDentroDoLimite;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');

  R := Processar(LinhaAnexoI('0.0000', '0.0129'), Itens);
  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.IsTrue(R.Objetos[0].TribCalc.PCBSSN.HasValue);
  AssertValor('0.00', R.Objetos[0].TribCalc.PCBSSN);
  AssertValor('0.00', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('0.13', R.Objetos[0].TribCalc.VIBSSN);
  AssertAliquota('0', R.Resolucao.Itens[0].PCBSSN);

  R := Processar(LinhaAnexoI('999.9999', '0'), Itens);
  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  AssertValor('10000.00', R.Objetos[0].TribCalc.VCBSSN);
  AssertAliquota('999.9999', R.Resolucao.Itens[0].PCBSSN);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarAliquotaComQuatroDigitosInteiros;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');

  R := Processar(LinhaAnexoI('1000', '0.0129'), Itens);

  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(1, Length(R.Erros));
  AssertErro(R.Erros[0], cvsVsn005, '#/aliquotasEfetivas/anexoI/pCBSSN', '');
  Assert.IsTrue(Pos('não é um número decimal válido', R.Erros[0].Detalhe) > 0);
  Assert.AreEqual(0, Length(R.Objetos));
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarAliquotaNegativa;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');

  R := Processar(LinhaAnexoI('-0.0001', '0.0129'), Itens);

  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(1, Length(R.Erros));
  AssertErro(R.Erros[0], cvsVsn005, '#/aliquotasEfetivas/anexoI/pCBSSN', '');
  Assert.IsTrue(Pos('negativo', R.Erros[0].Detalhe) > 0);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveCompletarCodigoDeAtividadeComUmDigito;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '1', '000001', '1000.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.AreEqual('01', R.Resolucao.Itens[0].CAtivSN.Value);
  Assert.AreEqual('I', R.Resolucao.Itens[0].AnexoAplicado.Value);
  AssertValor('11.61', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('0.13', R.Objetos[0].TribCalc.VIBSSN);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarAliquotaComMaisDeTrintaEQuatroCasas;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
  AliquotaLonga: string;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  AliquotaLonga := '0.' + StringOfChar('0', 34) + '1';

  R := Processar(LinhaAnexoI(AliquotaLonga, '0.0129'), Itens);

  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(1, Length(R.Erros));
  AssertErro(R.Erros[0], cvsVsn005, '#/aliquotasEfetivas/anexoI/pCBSSN', '');
  Assert.IsTrue(Pos('não é um número decimal válido', R.Erros[0].Detalhe) > 0);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveAplicarIndicadorDeImpostoSeletivoVigenteNaData;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
  LinhaTeste: AliquotasEfetivasInput;
begin
  ConfigurarParametrizacao(ParametrizacaoComIndicadorPorVigencia);
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '950.00', '50.00');
  LinhaTeste := LinhaAnexoI('2.75', '1.25');

  R := FService.ProcessarOperacao(Operacao(DataPadrao, 55, 1,
    IntegerNullable.NullInstance, LinhaTeste, Itens));
  Assert.IsFalse(R.Rejeitada);
  AssertValor('950.00', R.Objetos[0].TribCalc.VRBSNitem);
  AssertValor('11.88', R.Objetos[0].TribCalc.VIBSSN);
  AssertValor('26.12', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('50.00', R.Objetos[0].TribCalc.ImpostoSeletivo.Valor);
  AssertValor('88.00', R.Objetos[0].TribCalc.TotalItem);

  R := FService.ProcessarOperacao(Operacao(EncodeDate(2028, 3, 15), 55, 1,
    IntegerNullable.NullInstance, LinhaTeste, Itens));
  Assert.IsFalse(R.Rejeitada);
  AssertValor('1000.00', R.Objetos[0].TribCalc.VRBSNitem);
  AssertValor('12.50', R.Objetos[0].TribCalc.VIBSSN);
  AssertValor('27.50', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('50.00', R.Objetos[0].TribCalc.ImpostoSeletivo.Valor);
  AssertValor('90.00', R.Objetos[0].TribCalc.TotalItem);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveValidarCamposObrigatoriosDoItem;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 3);
  Itens[0] := ItemSemNumero('01', '000001', '1000.00', '0.00');
  Itens[1] := Item(2, '01', '000001', '', '0.00');
  Itens[2] := Item(3, '01', '000001', '1000.00', '');

  R := Processar(LinhaPadrao, Itens);

  Assert.AreEqual(3, Length(R.Objetos));
  Assert.AreEqual(1, R.Objetos[0].NObj);
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  AssertErro(R.Objetos[0].Erros[0], cvsVsn010, '#/itens/0/numero',
    'O número do item é obrigatório.');
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[1].Estado);
  AssertErro(R.Objetos[1].Erros[0], cvsVsn001, '#/itens/1/baseCalculo',
    'O campo é obrigatório e não foi informado.');
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[2].Estado);
  AssertErro(R.Objetos[2].Erros[0], cvsVsn003,
    '#/itens/2/valorImpostoSeletivo',
    'O campo é obrigatório e não foi informado.');
  Assert.IsTrue(R.Objetos[0].TribCalc.IsNull);
  Assert.IsTrue(R.Objetos[1].TribCalc.IsNull);
  Assert.IsTrue(R.Objetos[2].TribCalc.IsNull);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarBaseNegativaOuForaDoFormato;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 4);
  Itens[0] := Item(1, '01', '000001', '-0.01', '0.00');
  Itens[1] := Item(2, '01', '000001', '1000.0001', '0.00');
  Itens[2] := Item(3, '01', '000001', '10000000000000', '0.00');
  Itens[3] := Item(4, '01', '000001', '0.001', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  AssertErro(R.Objetos[0].Erros[0], cvsVsn002, '#/itens/0/baseCalculo',
    'O valor não pode ser negativo, recebido: ''-0.01''.');
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[1].Estado);
  AssertErro(R.Objetos[1].Erros[0], cvsVsn002, '#/itens/1/baseCalculo',
    'O valor não é um número decimal válido, recebido: ''1000.0001''. ' +
    'Informe até 13 dígitos inteiros e até 2 casas decimais, sem notação ' +
    'científica (ex.: 1000.00).');
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[2].Estado);
  AssertErro(R.Objetos[2].Erros[0], cvsVsn002, '#/itens/2/baseCalculo', '');
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[3].Estado);
  AssertErro(R.Objetos[3].Erros[0], cvsVsn002, '#/itens/3/baseCalculo', '');
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarValorNegativoForaDoFormato;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '01', '000001', '-0.001', '0.00');
  Itens[1] := Item(2, '01', '000001', '1000.00', '-0.001');

  R := Processar(LinhaPadrao, Itens);

  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  AssertErro(R.Objetos[0].Erros[0], cvsVsn002, '#/itens/0/baseCalculo',
    'O valor não é um número decimal válido, recebido: ''-0.001''. Informe ' +
    'até 13 dígitos inteiros e até 2 casas decimais, sem notação científica ' +
    '(ex.: 1000.00).');
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[1].Estado);
  AssertErro(R.Objetos[1].Erros[0], cvsVsn003,
    '#/itens/1/valorImpostoSeletivo',
    'O valor não é um número decimal válido, recebido: ''-0.001''. Informe ' +
    'até 13 dígitos inteiros e até 2 casas decimais, sem notação científica ' +
    '(ex.: 1000.00).');
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarCurrencyMinimoComoForaDoFormato;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
  Detalhe: string;
begin
  SetLength(Itens, 3);
  Itens[0] := ItemSimplesUnificadoInput.Create(IntegerNullable.Create(1),
    StringNullable.Create('01'), StringNullable.Create('000001'), MoedaMinima,
    CurrencyNullable.Create(0));
  Itens[1] := ItemSimplesUnificadoInput.Create(IntegerNullable.Create(2),
    StringNullable.Create('01'), StringNullable.Create('000001'),
    CurrencyNullable.Create(1000), MoedaMinima);
  Itens[2] := Item(3, '01', '000001', '1000.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Detalhe := 'O valor não é um número decimal válido, recebido: ' +
    '''-922337203685477.5808''. Informe até 13 dígitos inteiros e até 2 ' +
    'casas decimais, sem notação científica (ex.: 1000.00).';
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  Assert.AreEqual(1, Length(R.Objetos[0].Erros));
  AssertErro(R.Objetos[0].Erros[0], cvsVsn002, '#/itens/0/baseCalculo',
    Detalhe);
  Assert.IsTrue(R.Objetos[0].TribCalc.IsNull);

  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[1].Estado);
  Assert.AreEqual(1, Length(R.Objetos[1].Erros));
  AssertErro(R.Objetos[1].Erros[0], cvsVsn003,
    '#/itens/1/valorImpostoSeletivo', Detalhe);
  Assert.IsTrue(R.Objetos[1].TribCalc.IsNull);

  Assert.AreEqual(eisCalculado, R.Objetos[2].Estado);
  Assert.AreEqual(0, Length(R.Objetos[2].Erros));
  AssertValor('11.61', R.Objetos[2].TribCalc.VCBSSN);
  AssertValor('0.13', R.Objetos[2].TribCalc.VIBSSN);
  AssertValor('1000.00', R.Total.VRBSNtot);
  AssertValor('11.61', R.Total.VCBSSNtot);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarAliquotaNegativaForaDoFormato;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
  Detalhe: string;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  Detalhe := 'O valor não é um número decimal válido, recebido: ''-1000''. ' +
    'Informe até 3 dígitos inteiros e até 34 casas decimais, sem notação ' +
    'científica (ex.: 1.6839).';

  R := Processar(LinhaAnexoI('-1000', '-1000'), Itens);

  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(2, Length(R.Erros));
  AssertErro(R.Erros[0], cvsVsn005, '#/aliquotasEfetivas/anexoI/pCBSSN',
    Detalhe);
  AssertErro(R.Erros[1], cvsVsn007, '#/aliquotasEfetivas/anexoI/pIBSSN',
    Detalhe);
  Assert.AreEqual(0, Length(R.Objetos));
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveTratarClassificacaoMaiorQueSeisCaracteresComoNaoEncontrada;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '01', '0000001', '1000.00', '0.00');
  Itens[1] := Item(2, '01', '000001', '1000.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  AssertErro(R.Objetos[0].Erros[0], cvsVsn021, '#/itens/0/cClassTrib',
    'O cClassTrib ''0000001'' não existe ou não está vigente na data ' +
    '''2027-03-15'': o tpRBSN não pôde ser determinado.');
  Assert.AreEqual(eisCalculado, R.Objetos[1].Estado);
  Assert.AreEqual(0, Length(R.Objetos[1].Erros));
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarClassificacaoAusenteDesconhecidaOuIncompativel;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 3);
  Itens[0] := Item(1, '01', '', '1000.00', '0.00');
  Itens[1] := Item(2, '01', '999999', '1000.00', '0.00');
  Itens[2] := Item(3, '01', '650001', '1000.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  AssertErro(R.Objetos[0].Erros[0], cvsVsn020, '#/itens/0/cClassTrib', '');
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[1].Estado);
  AssertErro(R.Objetos[1].Erros[0], cvsVsn021, '#/itens/1/cClassTrib',
    'O cClassTrib ''999999'' não existe ou não está vigente na data ' +
    '''2027-03-15'': o tpRBSN não pôde ser determinado.');
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[2].Estado);
  AssertErro(R.Objetos[2].Erros[0], cvsVsn022, '#/itens/2/cClassTrib',
    'O cClassTrib ''650001'' não é admissível para o tipo de documento ' +
    'fiscal 55.');
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarTipoReceitaSemParametrizacao;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '260001', '1000.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  AssertErro(R.Objetos[0].Erros[0], cvsVsn026, '#/itens/0/cClassTrib',
    'Não há parametrização de efeito vigente para o tipo de receita bruta ' +
    'tpRBSN=6 na data ''2027-03-15''.');
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarAtividadeNaoTributavelComReceita;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '90', '000001', '100.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  AssertErro(R.Objetos[0].Erros[0], cvsVsn023, '#/itens/0/cAtivSN',
    'O código de atividade ''90'' (Operações não Tributáveis) é ' +
    'incompatível com cClassTrib de tpRBSN=1.');
  Assert.IsTrue(R.Objetos[0].TribCalc.IsNull);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveTotalizarValoresPublicadosDosItensCalculados;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  Itens[1] := Item(2, '03', '000001', '500.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.IsFalse(R.Total.IsNull);
  AssertValor('1500.00', R.Total.VRBSNtot);
  AssertValor('1500.00', R.Total.VBC);
  AssertValor('17.20', R.Total.VCBSSNtot);
  AssertValor('0.00', R.Total.VCBSSNtotPendSusp);
  AssertValor('0.19', R.Total.VIBSSNtot);
  AssertValor('0.00', R.Total.VIBSSNtotPendSusp);
  AssertValor('17.39', R.Total.TotalTributos);
  AssertValor('0.00', R.Total.TotalIs);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveTotalizarOperacaoMistaSomandoValoresPublicados;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 5);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
  Itens[1] := Item(2, '01', '000001', '1000.00', '0.00');
  Itens[2] := Item(3, '', '000001', '100.00', '0.00');
  Itens[3] := Item(4, '01', '000001', '-1.00', '0.00');
  Itens[4] := Item(5, '01', '620001', '500.00', '0.00');

  R := Processar(LinhaAnexoI('1.1613', '0.0123'), Itens);

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(5, Length(R.Objetos));
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.AreEqual(eisCalculado, R.Objetos[1].Estado);
  Assert.AreEqual(eisNaoCalculado, R.Objetos[2].Estado);
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[3].Estado);
  Assert.AreEqual(eisNaoImplementado, R.Objetos[4].Estado);
  Assert.IsTrue(R.Objetos[3].TribCalc.IsNull);
  Assert.IsTrue(R.Objetos[4].TribCalc.IsNull);
  AssertValor('11.61', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('11.61', R.Objetos[1].TribCalc.VCBSSN);
  AssertValor('0.12', R.Objetos[0].TribCalc.VIBSSN);
  AssertValor('0.12', R.Objetos[1].TribCalc.VIBSSN);
  AssertValor('100.00', R.Objetos[2].TribCalc.VRBSNitem);
  AssertValor('2100.00', R.Total.VRBSNtot);
  AssertValor('2000.00', R.Total.VBC);
  AssertValor('23.22', R.Total.VCBSSNtot);
  AssertValor('0.24', R.Total.VIBSSNtot);
  AssertValor('0.00', R.Total.TotalIs);
  AssertValor('23.46', R.Total.TotalTributos);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveOmitirTotalQuandoNenhumItemTemValores;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(1, '01', '', '1000.00', '0.00');
  Itens[1] := Item(2, '01', '000001', '', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.AreEqual(2, Length(R.Objetos));
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[0].Estado);
  Assert.AreEqual(eisInconsistenciaEntrada, R.Objetos[1].Estado);
  Assert.IsTrue(R.Total.IsNull);
  Assert.IsFalse(R.Resolucao.IsNull);
  Assert.AreEqual(2, Length(R.Resolucao.Itens));
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveOrdenarObjetosPorNumero;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 2);
  Itens[0] := Item(2, '01', '000001', '1000.00', '0.00');
  Itens[1] := Item(1, '01', '000001', '1000.00', '0.00');

  R := Processar(LinhaPadrao, Itens);

  Assert.AreEqual(2, Length(R.Objetos));
  Assert.AreEqual(1, R.Objetos[0].NObj);
  Assert.AreEqual(2, R.Objetos[1].NObj);
  Assert.AreEqual(2, R.Resolucao.Itens[0].Numero.Value);
  Assert.AreEqual(1, R.Resolucao.Itens[1].Numero.Value);
end;

procedure TTestSimplesNacionalNaoAssistidoService.DeveRejeitarTpEnteGovInvalido;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;

  procedure Verificar(ATpEnteGov: Integer);
  begin
    SetLength(Itens, 1);
    Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');
    R := FService.ProcessarOperacao(Operacao(DateNullable.Create(DataPadrao),
      55, 1, IntegerNullable.NullInstance, IntegerNullable.Create(ATpEnteGov),
      LinhaPadrao, Itens));
    Assert.IsTrue(R.Rejeitada);
    Assert.AreEqual(1, Length(R.Erros));
    AssertErro(R.Erros[0], cvsVsn024, '#/tpEnteGov', Format(
      'Tipo de ente governamental inválido, recebido: ''%d'' ' +
      '(esperado 1, 2, 3 ou 4).', [ATpEnteGov]));
    Assert.AreEqual(0, Length(R.Objetos));
  end;

begin
  Verificar(0);
  Verificar(5);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveValidarTpEnteGovNaOrdemEntreDataEItens;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  Itens := nil;
  R := FService.ProcessarOperacao(Operacao(DateNullable.NullInstance, 55, 1,
    IntegerNullable.NullInstance, IntegerNullable.Create(0), LinhaPadrao,
    Itens));

  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(3, Length(R.Erros));
  Assert.AreEqual(Ord(cvsVsn012), Ord(R.Erros[0].Codigo));
  Assert.AreEqual(Ord(cvsVsn024), Ord(R.Erros[1].Codigo));
  Assert.AreEqual(Ord(cvsVsn011), Ord(R.Erros[2].Codigo));
  Assert.AreEqual(0, FCargaFake.ChamadasCarregar);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveRejeitarCompraGovernamentalSemFatorVigente;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  ConfigurarParametrizacao(ParametrizacaoSemTransicoes);
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');

  R := FService.ProcessarOperacao(Operacao(DateNullable.Create(DataPadrao),
    55, 1, IntegerNullable.NullInstance, IntegerNullable.Create(2),
    AliquotasEfetivasInput.NullInstance, Itens));

  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(1, Length(R.Erros));
  AssertErro(R.Erros[0], cvsVsn025, '#/tpEnteGov',
    'Não há parametrização de transição de compra governamental vigente ' +
    'para a data ''2027-03-15''.');
  Assert.AreEqual(0, Length(R.Objetos));
  Assert.IsTrue(R.Resolucao.IsNull);
  Assert.IsTrue(R.Total.IsNull);
  Assert.AreEqual(1, FCargaFake.ChamadasCarregar);

  R := FService.ProcessarOperacao(Operacao(DateNullable.Create(DataPadrao),
    55, 1, IntegerNullable.NullInstance, IntegerNullable.Create(2), LinhaPadrao,
    Itens));

  Assert.IsTrue(R.Rejeitada);
  Assert.AreEqual(1, Length(R.Erros));
  AssertErro(R.Erros[0], cvsVsn025, '#/tpEnteGov',
    'Não há parametrização de transição de compra governamental vigente ' +
    'para a data ''2027-03-15''.');
  Assert.AreEqual(0, Length(R.Objetos));
  Assert.IsTrue(R.Resolucao.IsNull);
  Assert.IsTrue(R.Total.IsNull);
  Assert.AreEqual(2, FCargaFake.ChamadasCarregar);

  R := FService.ProcessarOperacao(Operacao(DateNullable.Create(DataPadrao),
    55, 1, IntegerNullable.NullInstance, IntegerNullable.Create(1), LinhaPadrao,
    Itens));

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.AreEqual(1, R.Oper.TpEnteGov.Value);
  AssertValor('0.00', R.Objetos[0].TribCalc.PIBSSN);
  AssertValor('0.00', R.Objetos[0].TribCalc.VIBSSN);
  AssertValor('1.1741', R.Objetos[0].TribCalc.PCBSSN);
  AssertValor('11.74', R.Objetos[0].TribCalc.VCBSSN);
  Assert.AreEqual(3, FCargaFake.ChamadasCarregar);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveDeslocarAliquotasNaCompraGovernamentalComCarga;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');

  R := FService.ProcessarOperacao(Operacao(
    DateNullable.Create(EncodeDate(2029, 6, 1)), 55, 1,
    IntegerNullable.NullInstance, IntegerNullable.Create(2),
    LinhaAnexoI('2.75', '1.25'), Itens));

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.AreEqual(2, R.Oper.TpEnteGov.Value);
  AssertValor('1.525', R.Objetos[0].TribCalc.PIBSSN);
  AssertValor('15.25', R.Objetos[0].TribCalc.VIBSSN);
  AssertValor('2.475', R.Objetos[0].TribCalc.PCBSSN);
  AssertValor('24.75', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('40.00', R.Objetos[0].TribCalc.TotalItem);
end;

procedure TTestSimplesNacionalNaoAssistidoService.
  DeveAplicarFatorZeroDaCargaSemDeslocamento;
var
  Itens: ItemSimplesUnificadoInputArray;
  R: ObservabilidadeSimplesDomain;
begin
  SetLength(Itens, 1);
  Itens[0] := Item(1, '01', '000001', '1000.00', '0.00');

  R := FService.ProcessarOperacao(Operacao(DateNullable.Create(DataPadrao),
    55, 1, IntegerNullable.NullInstance, IntegerNullable.Create(4),
    LinhaAnexoI('2.75', '1.25'), Itens));

  Assert.IsFalse(R.Rejeitada);
  Assert.AreEqual(eisCalculado, R.Objetos[0].Estado);
  Assert.AreEqual(4, R.Oper.TpEnteGov.Value);
  AssertValor('1.25', R.Objetos[0].TribCalc.PIBSSN);
  AssertValor('12.50', R.Objetos[0].TribCalc.VIBSSN);
  AssertValor('2.75', R.Objetos[0].TribCalc.PCBSSN);
  AssertValor('27.50', R.Objetos[0].TribCalc.VCBSSN);
  AssertValor('40.00', R.Objetos[0].TribCalc.TotalItem);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSimplesNacionalNaoAssistidoService);

end.
