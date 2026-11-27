unit Teste_ImpostoSeletivoAdRem;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  CalculoImpostoSeletivoServiceUnit,
  AvaliadorExpressaoAritmeticaServiceUnit,
  IAvaliadorExpressaoAritmeticaServiceUnit,
  ITratamentosTributariosRepositoryUnit,
  TratamentoTributarioEtdUnit,
  TratamentoClassificacaoModelUnit,
  AliquotaImpostoSeletivoModelUnit,
  ImpostoSeletivoModelUnit,
  ImpostoSeletivoInputUnit,
  ItemCalculoInputUnit,
  TributacaoRegularInputUnit,
  StringNullableUnit,
  CurrencyNullableUnit,
  DateAndTimeNullableUnit;

type
  TFakeTratamentosTributariosRepositoryAdRem = class(ITratamentosTributariosRepository)
  private
    FTratamento: TratamentoTributarioEtd;
  public
    constructor Create(const Tratamento: TratamentoTributarioEtd); reintroduce;
    function ObterTratamentoTributario(Id: Integer): TratamentoTributarioEtd; override;
  end;

  [TestFixture]
  TTeste_ImpostoSeletivoAdRem = class
  private
    FAvaliador: IAvaliadorExpressaoAritmeticaService;

    function CriarTratamento(
      const ExpressaoBaseCalculo, ExpressaoTributoCalculado, ExpressaoTributoDevido: string
    ): TratamentoTributarioEtd;

    function Calcular(
      const ABaseCalculo, AQuantidade: Currency;
      const AAdValorem, AAdRem: CurrencyNullable
    ): ImpostoSeletivoModel;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;

    [Test]
    procedure teste_AdRemIsolada_HabilitaCalculo;

    [Test]
    procedure teste_AdRemIsoladaComQuantidadeFracionaria;

    [Test]
    procedure teste_AdRemPublicada4Casas_ArredondaVisUmaVez;

    [Test]
    procedure teste_SoAdValorem_AdRemNula;

    [Test]
    procedure teste_AdValoremEAdRem_Vis47_30;

    [Test]
    procedure teste_BasePublicadaAlimentaConta;

    [Test]
    procedure teste_CreateLegado_EmbrulhaAliquotaAdRem;
  end;

implementation

{ TFakeTratamentosTributariosRepositoryAdRem }

constructor TFakeTratamentosTributariosRepositoryAdRem.Create(
  const Tratamento: TratamentoTributarioEtd);
begin
  inherited Create(nil);
  FTratamento := Tratamento;
end;

function TFakeTratamentosTributariosRepositoryAdRem.ObterTratamentoTributario(
  Id: Integer): TratamentoTributarioEtd;
begin
  Result := FTratamento;
end;

{ TTeste_ImpostoSeletivoAdRem }

procedure TTeste_ImpostoSeletivoAdRem.Setup;
begin
  FAvaliador := AvaliadorExpressaoAritmeticaService.Create();
end;

procedure TTeste_ImpostoSeletivoAdRem.TearDown;
begin
  FAvaliador := nil;
end;

function TTeste_ImpostoSeletivoAdRem.CriarTratamento(
  const ExpressaoBaseCalculo, ExpressaoTributoCalculado, ExpressaoTributoDevido: string
): TratamentoTributarioEtd;
var
  sn: StringNullable;
  dn: DateNullable;
begin
  sn := StringNullable.Create('');
  dn := DateNullable.NullInstance();
  Result := TratamentoTributarioEtd.Create(
    1, 'Tratamento de teste do ad rem',
    sn, sn,
    ExpressaoBaseCalculo,
    ExpressaoTributoCalculado,
    ExpressaoTributoDevido,
    sn, sn,
    False, False, False, False, False, False,
    0, dn
  );
end;

function TTeste_ImpostoSeletivoAdRem.Calcular(
  const ABaseCalculo, AQuantidade: Currency;
  const AAdValorem, AAdRem: CurrencyNullable
): ImpostoSeletivoModel;
var
  item: ItemCalculoInput;
  isInput: ImpostoSeletivoInput;
  tratamento: TratamentoClassificacaoModel;
  aliquota: AliquotaImpostoSeletivoModel;
  service: ICalculoImpostoSeletivoService;
  repo: TFakeTratamentosTributariosRepositoryAdRem;
begin
  isInput := ImpostoSeletivoInput.Create(
    '000', '000002', CurrencyNullable.Create(ABaseCalculo),
    CurrencyNullable.Create(AQuantidade), 'UN', CurrencyNullable.NullInstance());
  item := ItemCalculoInput.Create(
    1, '000000000', '000002', '000', isInput, TributacaoRegularInput.NullInstance());
  tratamento := TratamentoClassificacaoModel.Create(1, 1, False, False);
  aliquota := AliquotaImpostoSeletivoModel.Create(AAdValorem, AAdRem, 'UN');

  repo := TFakeTratamentosTributariosRepositoryAdRem.Create(CriarTratamento(
    'baseCalculoInformada',
    'baseCalculo*aliquotaAdValorem+quantidade*aliquotaAdRem',
    'tributoCalculado'
  ));
  try
    service := CalculoImpostoSeletivoService.Create(repo, FAvaliador);
    Result := service.Calcular(item, tratamento, aliquota, 0);
  finally
    service := nil;
    repo.Free;
  end;
end;

procedure TTeste_ImpostoSeletivoAdRem.teste_AdRemIsolada_HabilitaCalculo;
var
  resultado: ImpostoSeletivoModel;
begin
  resultado := Calcular(200, 1, CurrencyNullable.NullInstance(), CurrencyNullable.Create(21.30));

  Assert.AreEqual(200.00, resultado.VBCIS, 0.0001);
  Assert.AreEqual(0.00, resultado.PIS, 0.0001);
  Assert.AreEqual(21.30, resultado.PISEspec.Value, 0.0001);
  Assert.AreEqual(21.30, resultado.AdRemIS.Value, 0.0001);
  Assert.AreEqual(21.30, resultado.VIS, 0.0001);
end;

procedure TTeste_ImpostoSeletivoAdRem.teste_AdRemIsoladaComQuantidadeFracionaria;
var
  resultado: ImpostoSeletivoModel;
begin
  resultado := Calcular(200, 2.5, CurrencyNullable.NullInstance(), CurrencyNullable.Create(21.30));

  Assert.AreEqual(21.30, resultado.AdRemIS.Value, 0.0001);
  Assert.AreEqual(53.25, resultado.VIS, 0.0001);
end;

procedure TTeste_ImpostoSeletivoAdRem.teste_AdRemPublicada4Casas_ArredondaVisUmaVez;
var
  resultado: ImpostoSeletivoModel;
begin
  resultado := Calcular(200, 1, CurrencyNullable.NullInstance(), CurrencyNullable.Create(21.3047));

  Assert.AreEqual(21.3047, resultado.AdRemIS.Value, 0.0001);
  Assert.AreEqual(21.30, resultado.VIS, 0.0001);
end;

procedure TTeste_ImpostoSeletivoAdRem.teste_SoAdValorem_AdRemNula;
var
  resultado: ImpostoSeletivoModel;
begin
  resultado := Calcular(200, 1, CurrencyNullable.Create(5.27), CurrencyNullable.NullInstance());

  Assert.AreEqual(200.00, resultado.VBCIS, 0.0001);
  Assert.AreEqual(5.27, resultado.PIS, 0.0001);
  Assert.IsTrue(resultado.PISEspec.IsNull);
  Assert.IsTrue(resultado.AdRemIS.IsNull);
  Assert.AreEqual(10.54, resultado.VIS, 0.0001);
end;

procedure TTeste_ImpostoSeletivoAdRem.teste_AdValoremEAdRem_Vis47_30;
var
  resultado: ImpostoSeletivoModel;
begin
  resultado := Calcular(200, 1, CurrencyNullable.Create(13), CurrencyNullable.Create(21.30));

  Assert.AreEqual(200.00, resultado.VBCIS, 0.0001);
  Assert.AreEqual(13.00, resultado.PIS, 0.0001);
  Assert.AreEqual(21.30, resultado.PISEspec.Value, 0.0001);
  Assert.AreEqual(21.30, resultado.AdRemIS.Value, 0.0001);
  Assert.AreEqual(47.30, resultado.VIS, 0.0001);
end;

procedure TTeste_ImpostoSeletivoAdRem.teste_BasePublicadaAlimentaConta;
var
  resultado: ImpostoSeletivoModel;
begin
  // vBCIS 100.115 -> 100.12; 100.12 * 13% = 13.0156 -> 13.02. A base exata daria 13.01.
  resultado := Calcular(100.115, 1, CurrencyNullable.Create(13), CurrencyNullable.NullInstance());

  Assert.AreEqual(100.12, resultado.VBCIS, 0.0001);
  Assert.AreEqual(13.02, resultado.VIS, 0.0001);
end;

procedure TTeste_ImpostoSeletivoAdRem.teste_CreateLegado_EmbrulhaAliquotaAdRem;
var
  resultado: ImpostoSeletivoModel;
begin
  resultado := ImpostoSeletivoModel.Create(0, '', 0, 0, 21.30, 'UN', 1, 47.30);

  Assert.AreEqual(21.30, resultado.PISEspec.Value, 0.0001);
  Assert.AreEqual(21.30, resultado.AdRemIS.Value, 0.0001);
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_ImpostoSeletivoAdRem);

end.
