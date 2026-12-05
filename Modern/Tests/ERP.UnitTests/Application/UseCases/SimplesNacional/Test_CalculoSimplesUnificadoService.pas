unit Test_CalculoSimplesUnificadoService;

interface

uses
  SysUtils,
  DUnitX.TestFramework,
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  StringNullableUnit,
  CurrencyNullableUnit,
  BooleanNullableUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  CodigoValidacaoSimplesUnit,
  DecimalCalculoUnit,
  DecimalCalculoNullableUnit,
  ParAliquotasSimplesUnit,
  AliquotasAnexoSimplesUnit,
  AliquotasEfetivasInputUnit,
  OperacaoSimplesNaoAssistidaInputUnit,
  ErroDetalheUnit,
  ObservabilidadeSimplesDomainUnit,
  IParametrizacaoSimplesNacionalRepositoryUnit,
  IClassificacaoTributariaSimplesRepositoryUnit,
  CalculoSimplesUnificadoServiceUnit,
  FakeParametrizacaoSimplesNacionalRepositoryUnit,
  StubClassificacaoTributariaSimplesRepositoryUnit,
  CargaSimplesNacionalTesteUnit,
  FakeFonteRequisicaoSimplesUnit;

type
  [TestFixture]
  TTestCalculoSimplesUnificadoService = class
  private
    FParametrizacao: IParametrizacaoSimplesNacionalRepository;
    FClassificacao: IClassificacaoTributariaSimplesRepository;
    FService: CalculoSimplesUnificadoService;
    FFonte: IFonteRequisicaoSimples;
    FCargaFake: FakeParametrizacaoSimplesNacionalRepository;
    FFonteFake: FakeFonteRequisicaoSimples;
    procedure CriarFonte(ALinhaPresente: Boolean;
      const AErros: ErroDetalheArray);
    function OperacaoPadrao(const ATpDoc, ACrt,
      ATpRegime: IntegerNullable): OperacaoSimplesNaoAssistidaInput;
    procedure AssertRegime(const ACrt, ATpRegime: IntegerNullable;
      ACodigo: CodigoRegimeApuracaoSimplesEnum; AFonteConsultada: Boolean);
    procedure AssertRejeicaoEnquadramento(const ACrt, ATpRegime: IntegerNullable;
      ACodigo: CodigoValidacaoSimples; const APonteiro: string);
    procedure AssertUnicoErro(const AResultado: ObservabilidadeSimplesDomain;
      ACodigo: CodigoValidacaoSimples; const APonteiro: string);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure DeveEnquadrarRegimePorCrtETipoRegime;
    [Test]
    procedure DeveRejeitarEnquadramentoInvalido;
    [Test]
    procedure DeveRejeitarOperacaoSemLinhaDeAliquotas;
    [Test]
    procedure DeveRejeitarTpDocAusenteSemCarregar;
    [Test]
    procedure DeveRejeitarTpDocForaDoRecorteSemCarregar;
    [Test]
    procedure DeveValidarItensVaziosAntesDoTpDoc;
    [Test]
    procedure DeveRejeitarDataAusenteSemCarregar;
    [Test]
    procedure DeveCarregarParametrizacaoUmaVezComDocumentoValido;
    [Test]
    procedure DeveRejeitarDataAnteriorAVigenciaComVsn015;
    [Test]
    procedure DeveManterAliquotasNulasNoAnexoAusente;
    [Test]
    procedure DeveRejeitarQuandoFonteRetornaLinhaComErros;
    [Test]
    procedure DevePropagarFalhaTecnicaQuandoFonteNaoRetornaLinhaNemErro;
  end;

implementation

function DataPadrao: TDateTime;
begin
  Result := EncodeDate(2027, 3, 15);
end;

function ItemPadrao: ItemSimplesUnificadoInput;
begin
  Result := ItemSimplesUnificadoInput.Create(IntegerNullable.Create(1),
    StringNullable.Create('01'), StringNullable.Create('000001'),
    CurrencyNullable.Create(1000), CurrencyNullable.Create(0));
end;

function LinhaInformada: AliquotasEfetivasInput;
begin
  Result := AliquotasEfetivasInput.Create(BooleanNullable.NullInstance,
    BooleanNullable.NullInstance, AnexoParUnicoInput.NullInstance,
    AnexoParUnicoInput.NullInstance, AnexoComIssInput.NullInstance,
    AnexoComIssInput.NullInstance, AnexoComIssInput.NullInstance);
end;

function Operacao(const AData: DateNullable;
  const ATpDoc, ACrt, ATpRegime: IntegerNullable;
  const AItens: ItemSimplesUnificadoInputArray): OperacaoSimplesNaoAssistidaInput;
begin
  Result := OperacaoSimplesNaoAssistidaInput.Create(AData, ATpDoc, ACrt,
    ATpRegime, IntegerNullable.NullInstance, LinhaInformada, AItens);
end;

procedure TTestCalculoSimplesUnificadoService.Setup;
begin
  FCargaFake := FakeParametrizacaoSimplesNacionalRepository.Create(
    CargaSimplesNacionalTeste);
  FParametrizacao := FCargaFake;
  FClassificacao := StubClassificacaoTributariaSimplesRepository.Create;
  FService := CalculoSimplesUnificadoService.Create(FParametrizacao,
    FClassificacao);
  CriarFonte(True, nil);
end;

procedure TTestCalculoSimplesUnificadoService.TearDown;
begin
  FreeAndNil(FService);
  FFonte := nil;
  FFonteFake := nil;
  FParametrizacao := nil;
  FCargaFake := nil;
  FClassificacao := nil;
end;

procedure TTestCalculoSimplesUnificadoService.CriarFonte(ALinhaPresente: Boolean;
  const AErros: ErroDetalheArray);
begin
  FFonteFake := FakeFonteRequisicaoSimples.Create(ALinhaPresente, AErros);
  FFonte := FFonteFake;
end;

function TTestCalculoSimplesUnificadoService.OperacaoPadrao(const ATpDoc, ACrt,
  ATpRegime: IntegerNullable): OperacaoSimplesNaoAssistidaInput;
var
  Itens: ItemSimplesUnificadoInputArray;
begin
  SetLength(Itens, 1);
  Itens[0] := ItemPadrao;
  Result := Operacao(DateNullable.Create(DataPadrao), ATpDoc, ACrt, ATpRegime,
    Itens);
end;

procedure TTestCalculoSimplesUnificadoService.AssertRegime(
  const ACrt, ATpRegime: IntegerNullable;
  ACodigo: CodigoRegimeApuracaoSimplesEnum; AFonteConsultada: Boolean);
var
  Resultado: ObservabilidadeSimplesDomain;
  ChamadasAntes: Integer;
begin
  ChamadasAntes := FFonteFake.ChamadasObter;
  Resultado := FService.Processar(OperacaoPadrao(IntegerNullable.Create(55),
    ACrt, ATpRegime), FFonte);
  Assert.IsFalse(Resultado.Rejeitada);
  Assert.AreEqual(Ord(ACodigo), Ord(Resultado.Oper.RegimeApuracao));
  if AFonteConsultada then
    Assert.AreEqual(ChamadasAntes + 1, FFonteFake.ChamadasObter)
  else
    Assert.AreEqual(ChamadasAntes, FFonteFake.ChamadasObter);
end;

procedure TTestCalculoSimplesUnificadoService.AssertRejeicaoEnquadramento(
  const ACrt, ATpRegime: IntegerNullable; ACodigo: CodigoValidacaoSimples;
  const APonteiro: string);
var
  Resultado: ObservabilidadeSimplesDomain;
begin
  Resultado := FService.Processar(OperacaoPadrao(IntegerNullable.Create(55),
    ACrt, ATpRegime), FFonte);
  AssertUnicoErro(Resultado, ACodigo, APonteiro);
  Assert.IsTrue(Resultado.Resolucao.IsNull);
  Assert.IsTrue(Resultado.Total.IsNull);
  Assert.AreEqual(0, Length(Resultado.Objetos));
end;

procedure TTestCalculoSimplesUnificadoService.AssertUnicoErro(
  const AResultado: ObservabilidadeSimplesDomain;
  ACodigo: CodigoValidacaoSimples; const APonteiro: string);
begin
  Assert.IsTrue(AResultado.Rejeitada);
  Assert.AreEqual(1, Length(AResultado.Erros));
  Assert.AreEqual(Ord(ACodigo), Ord(AResultado.Erros[0].Codigo));
  Assert.AreEqual(APonteiro, AResultado.Erros[0].Ponteiro);
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveEnquadrarRegimePorCrtETipoRegime;
begin
  AssertRegime(IntegerNullable.Create(1), IntegerNullable.NullInstance,
    craSnPleno, True);
  AssertRegime(IntegerNullable.Create(2), IntegerNullable.NullInstance,
    craSnSublimite, True);
  AssertRegime(IntegerNullable.Create(1), IntegerNullable.Create(1),
    craSomenteReceita, False);
  AssertRegime(IntegerNullable.Create(2), IntegerNullable.Create(1),
    craSomenteReceita, False);
  AssertRegime(IntegerNullable.Create(3), IntegerNullable.Create(2),
    craPendente, True);
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveRejeitarEnquadramentoInvalido;
begin
  AssertRejeicaoEnquadramento(IntegerNullable.Create(1),
    IntegerNullable.Create(2), cvsVsn018, '#/tpRegimeIBSCBS');
  AssertRejeicaoEnquadramento(IntegerNullable.Create(2),
    IntegerNullable.Create(2), cvsVsn018, '#/tpRegimeIBSCBS');
  AssertRejeicaoEnquadramento(IntegerNullable.Create(3),
    IntegerNullable.NullInstance, cvsVsn019, '#/CRT');
  AssertRejeicaoEnquadramento(IntegerNullable.Create(3),
    IntegerNullable.Create(1), cvsVsn018, '#/tpRegimeIBSCBS');
  AssertRejeicaoEnquadramento(IntegerNullable.Create(4),
    IntegerNullable.NullInstance, cvsVsn019, '#/CRT');
  AssertRejeicaoEnquadramento(IntegerNullable.Create(4),
    IntegerNullable.Create(1), cvsVsn018, '#/tpRegimeIBSCBS');
  AssertRejeicaoEnquadramento(IntegerNullable.Create(4),
    IntegerNullable.Create(2), cvsVsn018, '#/tpRegimeIBSCBS');
  AssertRejeicaoEnquadramento(IntegerNullable.NullInstance,
    IntegerNullable.NullInstance, cvsVsn016, '#/CRT');
  AssertRejeicaoEnquadramento(IntegerNullable.Create(5),
    IntegerNullable.NullInstance, cvsVsn016, '#/CRT');
  AssertRejeicaoEnquadramento(IntegerNullable.Create(1),
    IntegerNullable.Create(3), cvsVsn017, '#/tpRegimeIBSCBS');
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveRejeitarOperacaoSemLinhaDeAliquotas;
var
  Erros: ErroDetalheArray;
  Resultado: ObservabilidadeSimplesDomain;

  procedure Verificar(ACrt: Integer; const ATpRegime: IntegerNullable);
  begin
    Erros := nil;
    SetLength(Erros, 1);
    Erros[0] := ErroDetalhe.Create(cvsVsn039,
      TITULO_VALIDACAO_SIMPLES[cvsVsn039], '#/aliquotasEfetivas',
      'A linha de alíquotas efetivas do contribuinte (aliquotasEfetivas) é ' +
      'obrigatória no cálculo não assistido quando o regime calcula tributos.');
    CriarFonte(False, Erros);
    Resultado := FService.Processar(OperacaoPadrao(IntegerNullable.Create(55),
      IntegerNullable.Create(ACrt), ATpRegime), FFonte);
    AssertUnicoErro(Resultado, cvsVsn039, '#/aliquotasEfetivas');
    Assert.AreEqual(1, FFonteFake.ChamadasObter);
    Assert.IsTrue(Resultado.Resolucao.IsNull);
    Assert.IsTrue(Resultado.Total.IsNull);
    Assert.AreEqual(0, Length(Resultado.Objetos));
  end;

begin
  Verificar(1, IntegerNullable.NullInstance);
  Verificar(2, IntegerNullable.NullInstance);
  Verificar(3, IntegerNullable.Create(2));
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveRejeitarTpDocAusenteSemCarregar;
var
  Resultado: ObservabilidadeSimplesDomain;
begin
  Resultado := FService.Processar(OperacaoPadrao(IntegerNullable.NullInstance,
    IntegerNullable.Create(9), IntegerNullable.NullInstance), FFonte);
  AssertUnicoErro(Resultado, cvsVsn014, '#/tpDoc');
  Assert.AreEqual(0, FCargaFake.ChamadasCarregar);
  Assert.AreEqual(0, FFonteFake.ChamadasObter);
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveRejeitarTpDocForaDoRecorteSemCarregar;
var
  Resultado: ObservabilidadeSimplesDomain;
begin
  Resultado := FService.Processar(OperacaoPadrao(IntegerNullable.Create(57),
    IntegerNullable.Create(9), IntegerNullable.NullInstance), FFonte);
  AssertUnicoErro(Resultado, cvsVsn015, '#/tpDoc');
  Assert.AreEqual(
    'Tipo de documento não suportado pelo cálculo do Simples Nacional, ' +
    'recebido: ''57''.', Resultado.Erros[0].Detalhe);
  Assert.AreEqual(0, FCargaFake.ChamadasCarregar);
  Assert.AreEqual(0, FFonteFake.ChamadasObter);

  Resultado := FService.Processar(OperacaoPadrao(IntegerNullable.Create(99),
    IntegerNullable.Create(9), IntegerNullable.NullInstance), FFonte);
  AssertUnicoErro(Resultado, cvsVsn015, '#/tpDoc');
  Assert.AreEqual(
    'Tipo de documento não suportado pelo cálculo do Simples Nacional, ' +
    'recebido: ''99''.', Resultado.Erros[0].Detalhe);
  Assert.AreEqual(0, FCargaFake.ChamadasCarregar);
  Assert.AreEqual(0, FFonteFake.ChamadasObter);
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveValidarItensVaziosAntesDoTpDoc;
var
  Resultado: ObservabilidadeSimplesDomain;
  Itens: ItemSimplesUnificadoInputArray;
begin
  Itens := nil;
  Resultado := FService.Processar(Operacao(DateNullable.Create(DataPadrao),
    IntegerNullable.NullInstance, IntegerNullable.Create(1),
    IntegerNullable.NullInstance, Itens), FFonte);
  Assert.IsTrue(Resultado.Rejeitada);
  Assert.AreEqual(2, Length(Resultado.Erros));
  Assert.AreEqual(Ord(cvsVsn011), Ord(Resultado.Erros[0].Codigo));
  Assert.AreEqual(Ord(cvsVsn014), Ord(Resultado.Erros[1].Codigo));
  Assert.AreEqual(0, FCargaFake.ChamadasCarregar);
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveRejeitarDataAusenteSemCarregar;
var
  Resultado: ObservabilidadeSimplesDomain;
  Itens: ItemSimplesUnificadoInputArray;
begin
  SetLength(Itens, 1);
  Itens[0] := ItemPadrao;
  Resultado := FService.Processar(Operacao(DateNullable.NullInstance,
    IntegerNullable.Create(55), IntegerNullable.Create(1),
    IntegerNullable.NullInstance, Itens), FFonte);
  AssertUnicoErro(Resultado, cvsVsn012, '#/data');
  Assert.AreEqual(0, FCargaFake.ChamadasCarregar);
  Assert.AreEqual(0, FFonteFake.ChamadasObter);
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveCarregarParametrizacaoUmaVezComDocumentoValido;
var
  Resultado: ObservabilidadeSimplesDomain;
begin
  Resultado := FService.Processar(OperacaoPadrao(IntegerNullable.Create(55),
    IntegerNullable.Create(1), IntegerNullable.NullInstance), FFonte);
  Assert.IsFalse(Resultado.Rejeitada);
  Assert.AreEqual(1, FCargaFake.ChamadasCarregar);
  Assert.AreEqual(55, Resultado.Oper.TpDoc.Value);
  Assert.AreEqual(1, Resultado.Oper.Crt.Value);
  Assert.IsTrue(Resultado.Oper.TpRegimeIbsCbs.IsNull);
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveRejeitarDataAnteriorAVigenciaComVsn015;
var
  Resultado: ObservabilidadeSimplesDomain;
  Itens: ItemSimplesUnificadoInputArray;
begin
  SetLength(Itens, 1);
  Itens[0] := ItemPadrao;
  Resultado := FService.Processar(Operacao(
    DateNullable.Create(EncodeDate(2026, 12, 31)), IntegerNullable.Create(55),
    IntegerNullable.Create(1), IntegerNullable.NullInstance, Itens), FFonte);
  AssertUnicoErro(Resultado, cvsVsn015, '#/tpDoc');
  Assert.IsTrue(Pos('não suportado', Resultado.Erros[0].Detalhe) > 0);
  Assert.AreEqual(1, FCargaFake.ChamadasCarregar);
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveManterAliquotasNulasNoAnexoAusente;
var
  Anexo: AliquotasAnexoSimples;
  Zero: ParAliquotasSimples;
begin
  Anexo := AliquotasAnexoSimples.NullInstance;
  Assert.IsTrue(Anexo.IsNull);
  Assert.IsFalse(Anexo.Par.PCBSSN.HasValue);
  Assert.IsFalse(Anexo.Par.PIBSSN.HasValue);
  Assert.IsFalse(Anexo.SemRedistribuicaoISS.PCBSSN.HasValue);
  Assert.IsFalse(Anexo.SemRedistribuicaoISS.PIBSSN.HasValue);
  Assert.IsFalse(Anexo.TemSemRedistribuicaoISS);

  Zero := ParAliquotasSimples.Zero;
  Assert.IsTrue(Zero.PCBSSN.HasValue);
  Assert.IsTrue(Zero.PIBSSN.HasValue);
  Assert.IsTrue(Zero.PCBSSN.Value.EhZero);
  Assert.IsTrue(Zero.PIBSSN.Value.EhZero);
end;

procedure TTestCalculoSimplesUnificadoService.
  DeveRejeitarQuandoFonteRetornaLinhaComErros;
var
  Erros: ErroDetalheArray;
  Resultado: ObservabilidadeSimplesDomain;
begin
  Erros := nil;
  SetLength(Erros, 1);
  Erros[0] := ErroDetalhe.Create(cvsVsn039,
    TITULO_VALIDACAO_SIMPLES[cvsVsn039], '#/aliquotasEfetivas',
    'A linha de alíquotas efetivas do contribuinte (aliquotasEfetivas) é ' +
    'obrigatória no cálculo não assistido quando o regime calcula tributos.');
  CriarFonte(True, Erros);
  Resultado := FService.Processar(OperacaoPadrao(IntegerNullable.Create(55),
    IntegerNullable.Create(1), IntegerNullable.NullInstance), FFonte);
  AssertUnicoErro(Resultado, cvsVsn039, '#/aliquotasEfetivas');
  Assert.AreEqual(1, FFonteFake.ChamadasObter);
  Assert.AreEqual(0, Length(Resultado.Objetos));
end;

procedure TTestCalculoSimplesUnificadoService.
  DevePropagarFalhaTecnicaQuandoFonteNaoRetornaLinhaNemErro;
var
  Propaga: Boolean;
  Mensagem: string;
begin
  CriarFonte(False, nil);
  Propaga := False;
  Mensagem := '';
  try
    FService.Processar(OperacaoPadrao(IntegerNullable.Create(55),
      IntegerNullable.Create(1), IntegerNullable.NullInstance), FFonte);
  except
    on E: Exception do
    begin
      Propaga := True;
      Mensagem := E.Message;
    end;
  end;
  Assert.IsTrue(Propaga, 'a inconsistência da fonte deve propagar exceção');
  Assert.IsTrue(Pos('Fonte de requisição inconsistente', Mensagem) > 0);
end;
initialization
  TDUnitX.RegisterTestFixture(TTestCalculoSimplesUnificadoService);

end.
