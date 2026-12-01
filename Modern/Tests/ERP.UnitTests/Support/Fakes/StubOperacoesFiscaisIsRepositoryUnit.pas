unit StubOperacoesFiscaisIsRepositoryUnit;

interface

uses
  Contnrs,
  IOperacoesFiscaisIsRepositoryUnit,
  OperacaoFiscalIsEtdUnit,
  TipoComunsUnit;

type
  TOperacoesFiscaisIsRepositoryStub = class(IOperacoesFiscaisIsRepository)
  private
    FCandidatos: TObjectList;
    FGetByIdRetorno: OperacaoFiscalIsEtd;
    FGetByIdChamado: Boolean;
    FGetByOpInternaGrupoFiscalChamado: Boolean;
    FUltimoGetById: string;
    FPostChamado: Boolean;
    FPutChamado: Boolean;
    FFalharNoPost: Boolean;
    FFalharNoPut: Boolean;
    FUltimaOperacaoInternaId: string;
    FUltimoGrupoFiscalId: string;
    FUltimaEmpresaId: Integer;
    FUltimaData: TDate;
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

    procedure AdicionarCandidato(const Candidato: OperacaoFiscalIsEtd);
    procedure LimparCandidatos;

    property GetByIdRetorno: OperacaoFiscalIsEtd
      read FGetByIdRetorno write FGetByIdRetorno;
    property GetByIdChamado: Boolean read FGetByIdChamado;
    property GetByOpInternaGrupoFiscalChamado: Boolean
      read FGetByOpInternaGrupoFiscalChamado;
    property UltimoGetById: string read FUltimoGetById;
    property PostChamado: Boolean read FPostChamado;
    property PutChamado: Boolean read FPutChamado;
    property FalharNoPost: Boolean read FFalharNoPost write FFalharNoPost;
    property FalharNoPut: Boolean read FFalharNoPut write FFalharNoPut;
    property UltimaOperacaoInternaId: string read FUltimaOperacaoInternaId;
    property UltimoGrupoFiscalId: string read FUltimoGrupoFiscalId;
    property UltimaEmpresaId: Integer read FUltimaEmpresaId;
    property UltimaData: TDate read FUltimaData;
  end;

implementation

uses
  SysUtils,
  StatusRegistroEnumUnit;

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
  FCandidatos := TObjectList.Create(True);
end;

destructor TOperacoesFiscaisIsRepositoryStub.Destroy;
begin
  FGetByIdRetorno.Free;
  FCandidatos.Free;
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
var
  i: Integer;
  candidato: OperacaoFiscalIsEtd;
begin
  FGetByOpInternaGrupoFiscalChamado := True;
  FUltimaOperacaoInternaId := OpInternaId;
  FUltimoGrupoFiscalId := GrupoFiscalId;
  FUltimaEmpresaId := EmpresaId;
  FUltimaData := Data;

  // Permissivo: devolve todos os candidatos ativos, mesmo de grupo diferente;
  // o repositorio real entrega apenas o padrao quando o grupo e vazio.
  Result := OperacaoFiscalIsEtdList.Create;
  for i := 0 to FCandidatos.Count - 1 do
  begin
    candidato := OperacaoFiscalIsEtd(FCandidatos[i]);

    // Espelha o filtro de ATIVO do repositorio: a lixeira nao participa da selecao.
    if candidato.Ativo = saAtivo then
      Result.Add(Clonar(candidato));
  end;
end;

procedure TOperacoesFiscaisIsRepositoryStub.AdicionarCandidato(
  const Candidato: OperacaoFiscalIsEtd);
begin
  FCandidatos.Add(Candidato);
end;

procedure TOperacoesFiscaisIsRepositoryStub.LimparCandidatos;
begin
  FCandidatos.Clear;
end;

end.
