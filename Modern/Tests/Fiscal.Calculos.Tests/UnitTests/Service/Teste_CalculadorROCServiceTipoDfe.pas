unit Teste_CalculadorROCServiceTipoDfe;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  CalculadorROCServiceUnit,
  ICalculadorROCServiceUnit,
  CalcularTributoInputUnit,
  ItemCalculoInputUnit,
  ImpostoSeletivoInputUnit,
  TributacaoRegularInputUnit,
  CompraGovernamentalInputUnit,
  IntegerNullableUnit,
  TipoDfeEtdUnit,
  TipoDfeServiceUnit,
  IPreparacaoCalculoServiceUnit,
  PreparacaoResultadoUnit,
  IMunicipiosRepositoryUnit,
  MunicipioEtdUnit,
  EstadoEtdUnit,
  ValidacaoOutputUnit,
  ROCDomainUnit,
  ROCItemDomainUnit,
  TradutorErrosRtcUnit,
  EValidacaoRTCUnit,
  DateAndTimeNullableUnit;

type
  TFakeMunicipiosRepository = class(IMunicipiosRepository)
  public
    constructor Create; reintroduce;
    function ObterMunicipio(Codigo: Integer): MunicipioEtd; override;
    function ListarTodos(): MunicipiosEtd; override;
  end;

  TFakeTipoDfeService = class(TInterfacedObject, ITipoDfeService)
  public
    Chamadas: Integer;
    Resultado: TipoDfeEtd;
    CodigoErro: string;
    MensagemErro: string;
    constructor Create(const AResultado: TipoDfeEtd);
    function BuscarPorTipo(const Tipo: IntegerNullable; Data: TDate): TipoDfeEtd;
  end;

  TFakeProcessamentoItemService = class(TInterfacedObject, IProcessamentoItemService)
  public
    Chamadas: Integer;
    TipoDfeRecebido: TipoDfeEtd;
    function ProcessarItem(const Documento: CalcularTributoInput;
      const Item: ItemCalculoInput; Data: TDate): ProcessamentoItemResult; overload;
    function ProcessarItem(const Documento: CalcularTributoInput;
      const Item: ItemCalculoInput; Data: TDate;
      const TipoDocumento: IntegerNullable): ProcessamentoItemResult; overload;
    function ProcessarItem(const Documento: CalcularTributoInput;
      const Item: ItemCalculoInput; Data: TDate;
      const TipoDfe: TipoDfeEtd): ProcessamentoItemResult; overload;
  end;

  [TestFixture]
  TTeste_CalculadorROCServiceTipoDfe = class
  private
    function CriarDocumento(const ATpDoc: IntegerNullable): CalcularTributoInput;
    function CriarTipoTratado: TipoDfeEtd;
  public
    [Test]
    procedure teste_ResolveTipoDfeUmaVezAntesDosItens;
    [Test]
    procedure teste_ErroDeDocumento_ImpedeItens;
  end;

implementation

{ TFakeMunicipiosRepository }

constructor TFakeMunicipiosRepository.Create;
begin
  inherited Create(nil);
end;

function TFakeMunicipiosRepository.ObterMunicipio(Codigo: Integer): MunicipioEtd;
begin
  Result := MunicipioEtd.Create(Codigo, 'Curitiba',
    EstadoEtd.Create(43, 'RS', 'Rio Grande do Sul'));
end;

function TFakeMunicipiosRepository.ListarTodos: MunicipiosEtd;
begin
  Result := nil;
end;

{ TFakeTipoDfeService }

constructor TFakeTipoDfeService.Create(const AResultado: TipoDfeEtd);
begin
  inherited Create;
  Resultado := AResultado;
end;

function TFakeTipoDfeService.BuscarPorTipo(const Tipo: IntegerNullable;
  Data: TDate): TipoDfeEtd;
begin
  Inc(Chamadas);

  if CodigoErro <> '' then
    raise EValidacaoRTC.Create(CodigoErro, MensagemErro);

  Result := Resultado;
end;

{ TFakeProcessamentoItemService }

function TFakeProcessamentoItemService.ProcessarItem(const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput; Data: TDate): ProcessamentoItemResult;
begin
  Result := ProcessamentoItemResult.Create(nil, ValidacaoOutput.Create());
end;

function TFakeProcessamentoItemService.ProcessarItem(const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput; Data: TDate;
  const TipoDocumento: IntegerNullable): ProcessamentoItemResult;
begin
  Result := ProcessamentoItemResult.Create(nil, ValidacaoOutput.Create());
end;

function TFakeProcessamentoItemService.ProcessarItem(const Documento: CalcularTributoInput;
  const Item: ItemCalculoInput; Data: TDate;
  const TipoDfe: TipoDfeEtd): ProcessamentoItemResult;
begin
  Inc(Chamadas);
  TipoDfeRecebido := TipoDfe;
  Result := ProcessamentoItemResult.Create(nil, ValidacaoOutput.Create());
end;

{ TTeste_CalculadorROCServiceTipoDfe }

function TTeste_CalculadorROCServiceTipoDfe.CriarTipoTratado: TipoDfeEtd;
begin
  Result := TipoDfeEtd.CreateEtd(
    1,
    IntegerNullable.Create(55),
    'NFE',
    'Nota Fiscal Eletronica',
    EncodeDate(2020, 1, 1),
    DateNullable.NullInstance(),
    False,
    True
  );
end;

function TTeste_CalculadorROCServiceTipoDfe.CriarDocumento(
  const ATpDoc: IntegerNullable): CalcularTributoInput;
var
  itens: ItensCalculoInput;
begin
  SetLength(itens, 2);
  itens[0] := ItemCalculoInput.Create(1, '', '', '',
    ImpostoSeletivoInput.NullInstance(), TributacaoRegularInput.NullInstance());
  itens[1] := ItemCalculoInput.Create(2, '', '', '',
    ImpostoSeletivoInput.NullInstance(), TributacaoRegularInput.NullInstance());

  Result := CalcularTributoInput.Create(
    EncodeDate(2026, 1, 1), 4314902, 'RS', itens,
    CompraGovernamentalInput.NullInstance(), 0, ATpDoc);
end;

procedure TTeste_CalculadorROCServiceTipoDfe.teste_ResolveTipoDfeUmaVezAntesDosItens;
var
  municipios: TFakeMunicipiosRepository;
  processamento: TFakeProcessamentoItemService;
  tipoDfeService: TFakeTipoDfeService;
  calculador: ICalculadorROCService;
  documento: CalcularTributoInput;
  resultado: ROCDomain;
begin
  municipios := TFakeMunicipiosRepository.Create;
  processamento := TFakeProcessamentoItemService.Create;
  tipoDfeService := TFakeTipoDfeService.Create(CriarTipoTratado);
  calculador := CalculadorROCService.Create(
    municipios,
    nil,
    processamento,
    nil,
    nil,
    TradutorErrosRtc.Create(),
    tipoDfeService);
  try
    documento := CriarDocumento(IntegerNullable.Create(55));

    resultado := calculador.Executar(documento);
    try
      Assert.AreEqual(1, tipoDfeService.Chamadas,
        'tipo de documento deve ser resolvido uma unica vez por Executar');
      Assert.AreEqual(2, processamento.Chamadas,
        'um processamento por item deve receber o tipo resolvido');
      Assert.IsFalse(processamento.TipoDfeRecebido.IsNull(),
        'o tipo resolvido deve chegar ao processamento do item');
      Assert.AreEqual('NFE', processamento.TipoDfeRecebido.Sigla);
      Assert.AreEqual(2, Length(resultado.Objetos));
      Assert.IsTrue(resultado.Validacoes.IsValid);
    finally
      resultado.Free();
    end;
  finally
    calculador := nil;
    municipios.Free();
  end;
end;

procedure TTeste_CalculadorROCServiceTipoDfe.teste_ErroDeDocumento_ImpedeItens;
var
  municipios: TFakeMunicipiosRepository;
  processamento: TFakeProcessamentoItemService;
  tipoDfeService: TFakeTipoDfeService;
  calculador: ICalculadorROCService;
  documento: CalcularTributoInput;
  resultado: ROCDomain;
begin
  municipios := TFakeMunicipiosRepository.Create;
  processamento := TFakeProcessamentoItemService.Create;
  tipoDfeService := TFakeTipoDfeService.Create(TipoDfeEtd.NullInstance());
  tipoDfeService.CodigoErro := 'REG-028';
  tipoDfeService.MensagemErro := 'tipo de documento nao encontrado';

  calculador := CalculadorROCService.Create(
    municipios,
    nil,
    processamento,
    nil,
    nil,
    TradutorErrosRtc.Create(),
    tipoDfeService);
  try
    documento := CriarDocumento(IntegerNullable.Create(99));

    resultado := calculador.Executar(documento);
    try
      Assert.AreEqual(1, tipoDfeService.Chamadas);
      Assert.AreEqual(0, processamento.Chamadas,
        'erro de documento deve impedir o processamento dos itens');
      Assert.AreEqual(0, Length(resultado.Objetos),
        'nenhum item deve ser publicado apos erro de documento');
      Assert.AreEqual(1, Length(resultado.Validacoes.Validacoes));
      Assert.AreEqual('REG-028', resultado.Validacoes.Validacoes[0].CodigoTexto);
      Assert.AreEqual('tipo de documento nao encontrado',
        resultado.Validacoes.Validacoes[0].Detalhe);
      Assert.IsFalse(resultado.Validacoes.IsValid);
    finally
      resultado.Free();
    end;
  finally
    calculador := nil;
    municipios.Free();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_CalculadorROCServiceTipoDfe);

end.