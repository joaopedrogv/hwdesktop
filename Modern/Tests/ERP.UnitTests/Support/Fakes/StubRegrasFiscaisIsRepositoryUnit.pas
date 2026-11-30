unit StubRegrasFiscaisIsRepositoryUnit;

interface

uses
  IRegrasFiscaisIsRepositoryUnit,
  RegraFiscalIsEtdUnit;

type
  TRegrasFiscaisIsRepositoryStub = class(IRegrasFiscaisIsRepository)
  private
    FGetByIdRetorno: RegraFiscalIsEtd;
    FGetByIdChamado: Boolean;
    FUltimoGetById: string;
    FPostChamado: Boolean;
    FPutChamado: Boolean;
    FFalharNoPost: Boolean;
    FFalharNoPut: Boolean;
    FListChamado: Boolean;
    FUltimoListCurrentId: string;
  public
    constructor Create;
    destructor Destroy; override;

    function Post(Input: RegraFiscalIsEtd): RegraFiscalIsEtd; override;
    function Put(Input: RegraFiscalIsEtd): RegraFiscalIsEtd; override;
    function GetById(const Id: string): RegraFiscalIsEtd; override;
    function ListCurrentAndActives(const CurrentId: string): RegrasFiscaisIsEtd; override;

    property GetByIdRetorno: RegraFiscalIsEtd
      read FGetByIdRetorno write FGetByIdRetorno;
    property GetByIdChamado: Boolean read FGetByIdChamado;
    property UltimoGetById: string read FUltimoGetById;
    property PostChamado: Boolean read FPostChamado;
    property PutChamado: Boolean read FPutChamado;
    property FalharNoPost: Boolean read FFalharNoPost write FFalharNoPost;
    property FalharNoPut: Boolean read FFalharNoPut write FFalharNoPut;
    property ListChamado: Boolean read FListChamado;
    property UltimoListCurrentId: string read FUltimoListCurrentId;
  end;

implementation

uses
  SysUtils;

{ TRegrasFiscaisIsRepositoryStub }

constructor TRegrasFiscaisIsRepositoryStub.Create;
begin
  inherited Create(nil);
end;

destructor TRegrasFiscaisIsRepositoryStub.Destroy;
begin
  FGetByIdRetorno.Free;
  inherited;
end;

function TRegrasFiscaisIsRepositoryStub.Post(Input: RegraFiscalIsEtd): RegraFiscalIsEtd;
begin
  FPostChamado := True;

  if FFalharNoPost then
    raise Exception.Create('Falha simulada no Post do repositorio');

  Result := Input.Clone;
end;

function TRegrasFiscaisIsRepositoryStub.Put(Input: RegraFiscalIsEtd): RegraFiscalIsEtd;
begin
  FPutChamado := True;

  if FFalharNoPut then
    raise Exception.Create('Falha simulada no Put do repositorio');

  Result := Input.Clone;
end;

function TRegrasFiscaisIsRepositoryStub.GetById(const Id: string): RegraFiscalIsEtd;
begin
  FGetByIdChamado := True;
  FUltimoGetById := Id;

  if Assigned(FGetByIdRetorno) then
    Result := FGetByIdRetorno.Clone
  else
    Result := nil;
end;

function TRegrasFiscaisIsRepositoryStub.ListCurrentAndActives(
  const CurrentId: string): RegrasFiscaisIsEtd;
begin
  FListChamado := True;
  FUltimoListCurrentId := CurrentId;

  Result := RegrasFiscaisIsEtd.Create;
end;

end.
