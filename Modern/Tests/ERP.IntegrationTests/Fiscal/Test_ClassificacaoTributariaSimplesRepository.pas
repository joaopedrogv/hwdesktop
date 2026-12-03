unit Test_ClassificacaoTributariaSimplesRepository;

interface

uses
  DUnitX.TestFramework,
  IDataBaseConnectionUnit,
  IClassificacaoTributariaSimplesRepositoryUnit;

type
  [TestFixture]
  TTestClassificacaoTributariaSimplesRepository = class
  private
    FConnection: IDataBaseConnection;
    FRepository: IClassificacaoTributariaSimplesRepository;

    function DataFatoGerador: TDateTime;
    function ObterTpRBSN(const ACodigo: string): Integer;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveResolverTpRBSNDasClassificacoesVigentes;

    [Test]
    procedure DeveConsiderarClassificacaoCompativelComNFe;

    [Test]
    procedure DeveIdentificarClassificacaoSemTratamentoImplementado;

    [Test]
    procedure DeveRetornarVazioParaClassificacaoInexistente;

    [Test]
    procedure DeveIgnorarCodigoComMaisDeSeisCaracteres;

    [Test]
    procedure DeveIgnorarClassificacaoForaDeVigencia;

    [Test]
    procedure DeveRetornarTiposDfeDeNFeENFCe;
  end;

implementation

uses
  SysUtils,
  SetupTestUnit,
  SetupUnit,
  ClassificacaoTributariaSimplesUnit,
  TipoDfeSimplesUnit,
  ClassificacaoTributariaSimplesRepositoryUnit;

function TTestClassificacaoTributariaSimplesRepository.DataFatoGerador:
  TDateTime;
begin
  Result := EncodeDate(2027, 3, 15);
end;

function TTestClassificacaoTributariaSimplesRepository.ObterTpRBSN(
  const ACodigo: string): Integer;
var
  Vigentes: ClassificacaoTributariaSimplesArray;
begin
  Result := 0;
  Vigentes := FRepository.BuscarVigentes(ACodigo, DataFatoGerador);
  Assert.IsTrue(Length(Vigentes) > 0, 'Classificacao ' + ACodigo +
    ' sem linha vigente na data do fato gerador.');
  Result := Vigentes[0].TpRBSN;
end;

procedure TTestClassificacaoTributariaSimplesRepository.Setup;
begin
  ModernInitialize();
  FConnection := AppSetup.DatabaseConnection;
  FRepository := ClassificacaoTributariaSimplesRepository.Create(FConnection);
end;

procedure TTestClassificacaoTributariaSimplesRepository.TearDown;
begin
  FRepository := nil;
  FConnection := nil;
  ModernShutDown();
end;

procedure TTestClassificacaoTributariaSimplesRepository.
  DeveResolverTpRBSNDasClassificacoesVigentes;
begin
  Assert.AreEqual(1, ObterTpRBSN('000001'));
  Assert.AreEqual(4, ObterTpRBSN('550001'));
end;

procedure TTestClassificacaoTributariaSimplesRepository.
  DeveConsiderarClassificacaoCompativelComNFe;
var
  Vigentes: ClassificacaoTributariaSimplesArray;
begin
  Vigentes := FRepository.BuscarVigentes('410001', DataFatoGerador);
  Assert.IsTrue(Length(Vigentes) > 0,
    'Classificacao 410001 sem linha vigente na data do fato gerador.');
  Assert.IsTrue(FRepository.ContarVinculosComTpDoc(Vigentes[0].Id, 55,
    DataFatoGerador) > 0,
    'Classificacao 410001 deveria estar vinculada a NF-e.');
end;

procedure TTestClassificacaoTributariaSimplesRepository.
  DeveIdentificarClassificacaoSemTratamentoImplementado;
begin
  Assert.IsTrue(FRepository.ContarTratamentosNaoImplementados('620001',
    DataFatoGerador) > 0,
    'Classificacao 620001 deveria estar sem tratamento implementado.');
  Assert.AreEqual(0, FRepository.ContarTratamentosNaoImplementados('000001',
    DataFatoGerador));
end;

procedure TTestClassificacaoTributariaSimplesRepository.
  DeveRetornarVazioParaClassificacaoInexistente;
begin
  Assert.AreEqual(0, Length(FRepository.BuscarVigentes('999999',
    DataFatoGerador)));
end;

procedure TTestClassificacaoTributariaSimplesRepository.
  DeveIgnorarCodigoComMaisDeSeisCaracteres;
begin
  Assert.AreEqual(0, Length(FRepository.BuscarVigentes('0000001',
    DataFatoGerador)));
  Assert.AreEqual(0, FRepository.ContarTratamentosNaoImplementados('0000001',
    DataFatoGerador));
end;

procedure TTestClassificacaoTributariaSimplesRepository.
  DeveIgnorarClassificacaoForaDeVigencia;
begin
  Assert.AreEqual(0, Length(FRepository.BuscarVigentes('220001',
    DataFatoGerador)));
  Assert.AreEqual(0, FRepository.ContarTratamentosNaoImplementados('220001',
    DataFatoGerador));
end;

procedure TTestClassificacaoTributariaSimplesRepository.
  DeveRetornarTiposDfeDeNFeENFCe;
var
  Tipos: TipoDfeSimplesArray;
begin
  Tipos := FRepository.BuscarTiposDfeVigentes(55, DataFatoGerador);
  Assert.IsTrue(Length(Tipos) > 0,
    'Tipo de documento 55 sem linha vigente na data do fato gerador.');
  Assert.AreEqual(2, Tipos[0].Id);
  Assert.AreEqual(55, Tipos[0].Tipo);
  Assert.AreEqual('NF-e', Tipos[0].Sigla);
  Assert.IsTrue(Tipos[0].PossuiTratamentoCalculadora);

  Tipos := FRepository.BuscarTiposDfeVigentes(65, DataFatoGerador);
  Assert.IsTrue(Length(Tipos) > 0,
    'Tipo de documento 65 sem linha vigente na data do fato gerador.');
  Assert.AreEqual(3, Tipos[0].Id);
  Assert.AreEqual(65, Tipos[0].Tipo);
  Assert.AreEqual('NFC-e', Tipos[0].Sigla);
  Assert.IsTrue(Tipos[0].PossuiTratamentoCalculadora);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestClassificacaoTributariaSimplesRepository);

end.
