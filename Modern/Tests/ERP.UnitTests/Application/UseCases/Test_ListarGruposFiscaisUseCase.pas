unit Test_ListarGruposFiscaisUseCase;

interface

uses
  DUnitX.TestFramework,
  TipoTributoFiscalEnumUnit,
  GrupoFiscalEtdUnit,
  ListarGruposFiscaisUseCaseUnit,
  ListarGruposFiscaisIsUseCaseUnit,
  StubGruposFiscaisRepositoryUnit;

type
  [TestFixture]
  TTestListarGruposFiscaisUseCase = class
  private
    FRepo: TGruposFiscaisRepositoryStub;
    function CriarLista: GruposFiscaisEtd;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveRepassarRegistroAtualETributoIbsCbs;

    [Test]
    procedure DeveRepassarTributoIs;

    [Test]
    procedure DeveRepassarListaDoRepositorio;
  end;

implementation

uses
  SysUtils,
  TipoComunsUnit,
  StatusRegistroEnumUnit,
  StringNullableUnit;

{ TTestListarGruposFiscaisUseCase }

procedure TTestListarGruposFiscaisUseCase.Setup;
begin
  FRepo := TGruposFiscaisRepositoryStub.Create;
end;

procedure TTestListarGruposFiscaisUseCase.TearDown;
begin
  FRepo.Free;
end;

function TTestListarGruposFiscaisUseCase.CriarLista: GruposFiscaisEtd;
var
  EmpresasId: TArrayInteger;
begin
  SetLength(EmpresasId, 0);

  Result := GruposFiscaisEtd.Create;
  Result.Add(GrupoFiscalEtd.Create('GRUPO-1', 1, 'Grupo 1', tfIBSCBS, EncodeDate(2026, 1, 1),
    EncodeDate(2026, 1, 1), saAtivo, False, StringNullable.NullInstance(), EmpresasId));
  Result.Add(GrupoFiscalEtd.Create('GRUPO-2', 2, 'Grupo 2', tfIS, EncodeDate(2026, 1, 1),
    EncodeDate(2026, 1, 1), saAtivo, False, StringNullable.NullInstance(), EmpresasId));
end;

procedure TTestListarGruposFiscaisUseCase.DeveRepassarRegistroAtualETributoIbsCbs;
var
  Lista: GruposFiscaisEtd;
  UseCase: IListarAtualeTodosGruposFiscaisUseCase;
begin
  FRepo.ListRetorno := CriarLista;
  Lista := nil;
  UseCase := IListarAtualeTodosGruposFiscaisUseCase.Create(FRepo);
  try
    Lista := UseCase.Executar('atual', tfIBSCBS);

    Assert.IsTrue(FRepo.ListChamado);
    Assert.AreEqual('atual', FRepo.UltimoListCurrentId);
    Assert.IsTrue(FRepo.UltimoListTipoTributo = tfIBSCBS);
    Assert.IsNotNull(Lista);
  finally
    UseCase.Free;
    Lista.Free;
  end;
end;

procedure TTestListarGruposFiscaisUseCase.DeveRepassarTributoIs;
var
  Lista: GruposFiscaisEtd;
  UseCase: ListarGruposFiscaisIsUseCase;
begin
  FRepo.ListRetorno := CriarLista;
  Lista := nil;
  UseCase := ListarGruposFiscaisIsUseCase.Create(FRepo);
  try
    Lista := UseCase.Executar('atual');

    Assert.IsTrue(FRepo.ListChamado);
    Assert.AreEqual('atual', FRepo.UltimoListCurrentId);
    Assert.IsTrue(FRepo.UltimoListTipoTributo = tfIS);
    Assert.IsNotNull(Lista);
  finally
    UseCase.Free;
    Lista.Free;
  end;
end;

procedure TTestListarGruposFiscaisUseCase.DeveRepassarListaDoRepositorio;
var
  Lista: GruposFiscaisEtd;
  UseCase: IListarAtualeTodosGruposFiscaisUseCase;
begin
  FRepo.ListRetorno := CriarLista;
  Lista := nil;
  UseCase := IListarAtualeTodosGruposFiscaisUseCase.Create(FRepo);
  try
    Lista := UseCase.Executar('', tfIS);

    Assert.AreEqual(2, Lista.Count);
    Assert.AreEqual('GRUPO-1', GrupoFiscalEtd(Lista.Items[0]).Id);
    Assert.AreEqual('GRUPO-2', GrupoFiscalEtd(Lista.Items[1]).Id);
  finally
    UseCase.Free;
    Lista.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestListarGruposFiscaisUseCase);

end.
