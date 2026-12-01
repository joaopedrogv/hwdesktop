unit Teste_TipoDfeIntegracao;

interface

uses
  DUnitX.TestFramework,
  JsonResourceUnit,
  CalculoInputTestModel,
  CalcularTributoInputUnit,
  IntegerNullableUnit,
  ROCDomainUnit;

type
  [TestFixture]
  TTeste_TipoDfeIntegracao = class
  private
    FJsonReader: JsonResource;
    function CriarDocumento(ATpDoc: Integer; ADhFatoGerador: TDateTime = 0): CalcularTributoInput;
    procedure ExecutarComTipo(ATpDoc: Integer; const ACodigoEsperado: string;
      ADhFatoGerador: TDateTime = 0);
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_TpDocInexistente_Reg028;
    [Test]
    procedure teste_TpDocForaDeVigencia_Reg028;
    [Test]
    procedure teste_TpDoc77_NaoTratado_Reg038;
    [Test]
    procedure teste_TpDoc94_NaoTratado_Reg038;
    [Test]
    procedure teste_TpDoc95_NaoTratado_Reg038;
    [Test]
    procedure teste_TpDoc96_NaoTratado_Reg038;
    [Test]
    procedure teste_TpDoc55_Tratado_Calcula;
    [Test]
    procedure teste_TpDoc65_Tratado_Calcula;
    [Test]
    procedure teste_SemTpDoc_Calcula;
  end;

implementation

uses
  SysUtils,
  CalculaTributoUseCaseUnit,
  ContainerFiscalTestsUnit,
  SetupTestUnit;

{ TTeste_TipoDfeIntegracao }

procedure TTeste_TipoDfeIntegracao.Setup;
begin
  FJsonReader := JsonResource.Create;
  ModernInitialize();
end;

procedure TTeste_TipoDfeIntegracao.TearDown;
begin
  FJsonReader.Free;
  ModernShutDown();
end;

function TTeste_TipoDfeIntegracao.CriarDocumento(ATpDoc: Integer;
  ADhFatoGerador: TDateTime): CalcularTributoInput;
var
  json: CalcularTributoTestInput;
  base: CalcularTributoInput;
begin
  json := FJsonReader.DeserializeObject<CalcularTributoTestInput>(
    'entradas/calculoscorretos/Teste_000001_2.json');
  try
    base := TCalculoInputConverter.ToInput(json);
    Result := CalcularTributoInput.Create(
      base.DataHoraEmissao,
      base.Municipio,
      base.UF,
      base.Itens,
      base.GCompraGov,
      ADhFatoGerador,
      IntegerNullable.CreateOrNull(ATpDoc));
  finally
    json.Free;
  end;
end;

procedure TTeste_TipoDfeIntegracao.ExecutarComTipo(ATpDoc: Integer;
  const ACodigoEsperado: string; ADhFatoGerador: TDateTime);
var
  useCase: ICalculaTributoUseCase;
  documento: CalcularTributoInput;
  resultado: ROCDomain;
begin
  documento := CriarDocumento(ATpDoc, ADhFatoGerador);
  useCase := Container.GetInstance().FiscalCalculosFactory.CreateCalculaTributoUseCase();
  try
    resultado := useCase.Executar(documento);
    try
      Assert.IsFalse(resultado.Validacoes.IsValid,
        'tipo de documento invalido deve invalidar o documento');
      Assert.AreEqual(1, Length(resultado.Validacoes.Validacoes));
      Assert.AreEqual(ACodigoEsperado,
        resultado.Validacoes.Validacoes[0].CodigoTexto);
      Assert.AreEqual(0, Length(resultado.Objetos),
        'erro de documento nao deve publicar itens');
    finally
      resultado.Free;
    end;
  finally
    useCase.FreeSafe();
  end;
end;

procedure TTeste_TipoDfeIntegracao.teste_TpDocInexistente_Reg028;
var
  useCase: ICalculaTributoUseCase;
  documento: CalcularTributoInput;
  resultado: ROCDomain;
  detalhe: string;
begin
  documento := CriarDocumento(99);
  useCase := Container.GetInstance().FiscalCalculosFactory.CreateCalculaTributoUseCase();
  try
    resultado := useCase.Executar(documento);
    try
      Assert.IsFalse(resultado.Validacoes.IsValid);
      Assert.AreEqual(1, Length(resultado.Validacoes.Validacoes));
      Assert.AreEqual('REG-028', resultado.Validacoes.Validacoes[0].CodigoTexto);
      detalhe := resultado.Validacoes.Validacoes[0].Detalhe;
      Assert.IsTrue(Pos('99', detalhe) > 0, 'mensagem deve citar o tpDoc 99');
      Assert.IsTrue(Pos('2027-01-01', detalhe) > 0,
        'mensagem deve citar a data do fato gerador');
      Assert.AreEqual(0, Length(resultado.Objetos));
    finally
      resultado.Free;
    end;
  finally
    useCase.FreeSafe();
  end;
end;

procedure TTeste_TipoDfeIntegracao.teste_TpDocForaDeVigencia_Reg028;
begin
  ExecutarComTipo(55, 'REG-028', EncodeDate(2024, 6, 1));
end;

procedure TTeste_TipoDfeIntegracao.teste_TpDoc77_NaoTratado_Reg038;
begin
  ExecutarComTipo(77, 'REG-038');
end;

procedure TTeste_TipoDfeIntegracao.teste_TpDoc94_NaoTratado_Reg038;
begin
  ExecutarComTipo(94, 'REG-038');
end;

procedure TTeste_TipoDfeIntegracao.teste_TpDoc95_NaoTratado_Reg038;
begin
  ExecutarComTipo(95, 'REG-038');
end;

procedure TTeste_TipoDfeIntegracao.teste_TpDoc96_NaoTratado_Reg038;
begin
  ExecutarComTipo(96, 'REG-038');
end;

procedure TTeste_TipoDfeIntegracao.teste_TpDoc55_Tratado_Calcula;
var
  useCase: ICalculaTributoUseCase;
  documento: CalcularTributoInput;
  resultado: ROCDomain;
begin
  documento := CriarDocumento(55);
  useCase := Container.GetInstance().FiscalCalculosFactory.CreateCalculaTributoUseCase();
  try
    resultado := useCase.Executar(documento);
    try
      Assert.IsTrue(resultado.Validacoes.IsValid,
        'NF-e tratada nao deve gerar erro de tipo de documento');
      Assert.IsTrue(Length(resultado.Objetos) > 0);
    finally
      resultado.Free;
    end;
  finally
    useCase.FreeSafe();
  end;
end;

procedure TTeste_TipoDfeIntegracao.teste_TpDoc65_Tratado_Calcula;
var
  useCase: ICalculaTributoUseCase;
  documento: CalcularTributoInput;
  resultado: ROCDomain;
begin
  documento := CriarDocumento(65);
  useCase := Container.GetInstance().FiscalCalculosFactory.CreateCalculaTributoUseCase();
  try
    resultado := useCase.Executar(documento);
    try
      Assert.IsTrue(resultado.Validacoes.IsValid,
        'NFC-e tratada nao deve gerar erro de tipo de documento');
      Assert.IsTrue(Length(resultado.Objetos) > 0);
    finally
      resultado.Free;
    end;
  finally
    useCase.FreeSafe();
  end;
end;

procedure TTeste_TipoDfeIntegracao.teste_SemTpDoc_Calcula;
var
  useCase: ICalculaTributoUseCase;
  documento: CalcularTributoInput;
  resultado: ROCDomain;
begin
  documento := CriarDocumento(0);
  useCase := Container.GetInstance().FiscalCalculosFactory.CreateCalculaTributoUseCase();
  try
    resultado := useCase.Executar(documento);
    try
      Assert.IsTrue(resultado.Validacoes.IsValid);
      Assert.IsTrue(Length(resultado.Objetos) > 0);
    finally
      resultado.Free;
    end;
  finally
    useCase.FreeSafe();
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_TipoDfeIntegracao);

end.
