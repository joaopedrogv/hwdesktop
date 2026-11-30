unit StubOperacoesFiscaisIsRepositoryUnit;

interface

uses
  IOperacoesFiscaisIsRepositoryUnit,
  OperacaoFiscalIsEtdUnit,
  TipoComunsUnit;

type
  TOperacoesFiscaisIsRepositoryStub = class(IOperacoesFiscaisIsRepository)
  private
    FGetByIdRetorno: OperacaoFiscalIsEtd;
    FGetByIdChamado: Boolean;
    FUltimoGetById: string;
    FPostChamado: Boolean;
    FPutChamado: Boolean;
    FFalharNoPost: Boolean;
    FFalharNoPut: Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    function Post(Input: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd; override;
    function Put(Input: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd; override;
    function GetById(const Id: string): OperacaoFiscalIsEtd; override;
    function GetByOpInternaGrupoFiscal(
      const OpInternaId, GrupoFiscalId: string;
      EmpresaId: Integer;
      Data: TDate
    ): OperacaoFiscalIsEtdList; override;

    property GetByIdRetorno: OperacaoFiscalIsEtd
      read FGetByIdRetorno write FGetByIdRetorno;
    property GetByIdChamado: Boolean read FGetByIdChamado;
    property UltimoGetById: string read FUltimoGetById;
    property PostChamado: Boolean read FPostChamado;
    property PutChamado: Boolean read FPutChamado;
    property FalharNoPost: Boolean read FFalharNoPost write FFalharNoPost;
    property FalharNoPut: Boolean read FFalharNoPut write FFalharNoPut;
  end;

implementation

uses
  SysUtils;

function Clonar(const Origem: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd;
begin
  Result := OperacaoFiscalIsEtd.Create(
    Origem.Id,
    Origem.OperacaoInternaId,
    Origem.RegraFiscalId,
    Origem.GrupoFiscalId,
    Origem.InicioVigencia,
    Origem.FimVigencia,
    Origem.DataCadastro,
    Origem.DataAlteracao,
    Origem.Ativo,
    Origem.EmpresasId
  );
  Result.Condicoes := Copy(Origem.Condicoes, 0, Length(Origem.Condicoes));
  Result.OperacaoInternaDescricao := Origem.OperacaoInternaDescricao;
  Result.GrupoFiscalDescricao := Origem.GrupoFiscalDescricao;
  Result.RegraFiscalDescricao := Origem.RegraFiscalDescricao;
end;

{ TOperacoesFiscaisIsRepositoryStub }

constructor TOperacoesFiscaisIsRepositoryStub.Create;
begin
  inherited Create(nil);
end;

destructor TOperacoesFiscaisIsRepositoryStub.Destroy;
begin
  FGetByIdRetorno.Free;
  inherited;
end;

function TOperacoesFiscaisIsRepositoryStub.Post(
  Input: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd;
begin
  FPostChamado := True;

  if FFalharNoPost then
    raise Exception.Create('Falha simulada no Post do repositorio');

  Result := Clonar(Input);
end;

function TOperacoesFiscaisIsRepositoryStub.Put(
  Input: OperacaoFiscalIsEtd): OperacaoFiscalIsEtd;
begin
  FPutChamado := True;

  if FFalharNoPut then
    raise Exception.Create('Falha simulada no Put do repositorio');

  Result := Clonar(Input);
end;

function TOperacoesFiscaisIsRepositoryStub.GetById(
  const Id: string): OperacaoFiscalIsEtd;
begin
  FGetByIdChamado := True;
  FUltimoGetById := Id;

  if Assigned(FGetByIdRetorno) then
    Result := Clonar(FGetByIdRetorno)
  else
    Result := nil;
end;

function TOperacoesFiscaisIsRepositoryStub.GetByOpInternaGrupoFiscal(
  const OpInternaId, GrupoFiscalId: string;
  EmpresaId: Integer;
  Data: TDate): OperacaoFiscalIsEtdList;
begin
  raise Exception.Create('GetByOpInternaGrupoFiscal nao usado no teste');
end;

end.
