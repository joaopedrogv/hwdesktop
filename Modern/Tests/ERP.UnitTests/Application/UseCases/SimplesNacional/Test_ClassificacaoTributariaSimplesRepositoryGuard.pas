unit Test_ClassificacaoTributariaSimplesRepositoryGuard;

interface

uses
  DUnitX.TestFramework,
  IDataBaseConnectionUnit,
  IClassificacaoTributariaSimplesRepositoryUnit,
  FakeTransactionUnit;

type
  [TestFixture]
  TTestClassificacaoTributariaSimplesRepositoryGuard = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: IDataBaseConnection;
    FRepository: IClassificacaoTributariaSimplesRepository;
    function DataFatoGerador: TDateTime;
  public
    [Setup]
    procedure Setup;
    [TearDown]
    procedure TearDown;
    [Test]
    procedure DeveRetornarVazioSemConsultarBancoQuandoCodigoExcedeSeis;
    [Test]
    procedure DeveRetornarZeroSemConsultarBancoQuandoCodigoExcedeSeis;
  end;

implementation

uses
  SysUtils,
  FakeDatabaseConnectionUnit,
  ClassificacaoTributariaSimplesUnit,
  ClassificacaoTributariaSimplesRepositoryUnit;

function TTestClassificacaoTributariaSimplesRepositoryGuard.DataFatoGerador:
  TDateTime;
begin
  Result := EncodeDate(2027, 3, 15);
end;

procedure TTestClassificacaoTributariaSimplesRepositoryGuard.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeDatabaseConnection.Create(FTransactionState);
  FRepository := ClassificacaoTributariaSimplesRepository.Create(FConnection);
end;

procedure TTestClassificacaoTributariaSimplesRepositoryGuard.TearDown;
begin
  FRepository := nil;
  FConnection.Free;
  FTransactionState.Free;
end;

procedure TTestClassificacaoTributariaSimplesRepositoryGuard.
  DeveRetornarVazioSemConsultarBancoQuandoCodigoExcedeSeis;
var
  Vigentes: ClassificacaoTributariaSimplesArray;
begin
  Vigentes := FRepository.BuscarVigentes('1234567', DataFatoGerador);
  Assert.AreEqual(0, Length(Vigentes));
end;

procedure TTestClassificacaoTributariaSimplesRepositoryGuard.
  DeveRetornarZeroSemConsultarBancoQuandoCodigoExcedeSeis;
begin
  Assert.AreEqual(0, FRepository.ContarTratamentosNaoImplementados('1234567',
    DataFatoGerador));
end;

initialization
  TDUnitX.RegisterTestFixture(
    TTestClassificacaoTributariaSimplesRepositoryGuard);

end.