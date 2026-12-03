unit StubAliquotasEfetivasSimplesRepositoryUnit;

interface

uses
  Contnrs,
  IAliquotasEfetivasSimplesRepositoryUnit,
  AliquotasEfetivasSimplesEtdUnit;

type
  TAliquotasEfetivasSimplesRepositoryStub = class(IAliquotasEfetivasSimplesRepository)
  private
    FAliquotas: TObjectList;
    FProximoId: Integer;
    FObterPorIdChamadas: Integer;
    FObterPorPeriodoChamadas: Integer;
    FInserirChamadas: Integer;
    FAtualizarChamadas: Integer;
    FExcluirChamadas: Integer;
    FUltimaEmpresaObtida: Integer;
    FUltimoPeriodoObtido: string;
    FUltimoIdExcluido: string;
    FUltimaEmpresaExcluida: Integer;
    FFalharNaObtencao: Boolean;
    FFalharNoInserir: Boolean;
    FFalharNoAtualizar: Boolean;
    FRetornarFalsoNaExclusao: Boolean;
    FFalharNaExclusao: Boolean;
    function IndicePorId(const AId: string): Integer;
    function Copiar(const AOrigem: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
  public
    constructor Create;
    destructor Destroy; override;

    function ObterPorId(const AId: string; AEmpresaId: Integer): AliquotasEfetivasSimplesEtd; override;
    function ObterPorPeriodo(AEmpresaId: Integer; const APeriodo: string): AliquotasEfetivasSimplesEtd;
      override;
    function Inserir(const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd; override;
    function Atualizar(const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd; override;
    function Excluir(const AId: string; AEmpresaId: Integer): Boolean; override;

    procedure Semear(const AAliquotas: AliquotasEfetivasSimplesEtd);
    function Armazenada(const AId: string): AliquotasEfetivasSimplesEtd;
    function ArmazenadaPorPeriodo(AEmpresaId: Integer; const APeriodo: string): AliquotasEfetivasSimplesEtd;
    function Quantidade: Integer;

    property ObterPorIdChamadas: Integer read FObterPorIdChamadas;
    property ObterPorPeriodoChamadas: Integer read FObterPorPeriodoChamadas;
    property InserirChamadas: Integer read FInserirChamadas;
    property AtualizarChamadas: Integer read FAtualizarChamadas;
    property ExcluirChamadas: Integer read FExcluirChamadas;
    property UltimaEmpresaObtida: Integer read FUltimaEmpresaObtida;
    property UltimoPeriodoObtido: string read FUltimoPeriodoObtido;
    property UltimoIdExcluido: string read FUltimoIdExcluido;
    property UltimaEmpresaExcluida: Integer read FUltimaEmpresaExcluida;
    property FalharNaObtencao: Boolean read FFalharNaObtencao write FFalharNaObtencao;
    property FalharNoInserir: Boolean read FFalharNoInserir write FFalharNoInserir;
    property FalharNoAtualizar: Boolean read FFalharNoAtualizar write FFalharNoAtualizar;
    property RetornarFalsoNaExclusao: Boolean
      read FRetornarFalsoNaExclusao write FRetornarFalsoNaExclusao;
    property FalharNaExclusao: Boolean read FFalharNaExclusao write FFalharNaExclusao;
  end;

function NovaAliquotaDeTeste(const AId: string; AEmpresaId: Integer;
  const APeriodo: string): AliquotasEfetivasSimplesEtd;

implementation

uses
  SysUtils,
  BooleanNullableUnit,
  AliquotasSimplesTypesUnit;

function NovaAliquotaDeTeste(const AId: string; AEmpresaId: Integer;
  const APeriodo: string): AliquotasEfetivasSimplesEtd;
begin
  Result := AliquotasEfetivasSimplesEtd.Create(AId, AEmpresaId, APeriodo,
    BooleanNullable.NullInstance(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    ParAliquotasSimples.Vazio(),
    0, 0);
end;

{ TAliquotasEfetivasSimplesRepositoryStub }

constructor TAliquotasEfetivasSimplesRepositoryStub.Create;
begin
  inherited Create(nil);

  FAliquotas := TObjectList.Create(True);
end;

destructor TAliquotasEfetivasSimplesRepositoryStub.Destroy;
begin
  FAliquotas.Free;
  inherited;
end;

function TAliquotasEfetivasSimplesRepositoryStub.IndicePorId(const AId: string): Integer;
var
  indice: Integer;
begin
  for indice := 0 to FAliquotas.Count - 1 do
    if AliquotasEfetivasSimplesEtd(FAliquotas[indice]).Id = AId then
    begin
      Result := indice;
      Exit;
    end;

  Result := -1;
end;

function TAliquotasEfetivasSimplesRepositoryStub.Copiar(
  const AOrigem: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
begin
  Result := AliquotasEfetivasSimplesEtd.Create(AOrigem.Id, AOrigem.CodEmpresa, AOrigem.Periodo,
    AOrigem.FatorR, AOrigem.AnexoI, AOrigem.AnexoII, AOrigem.AnexoIII,
    AOrigem.AnexoIIISemRedistribuicao, AOrigem.AnexoIV, AOrigem.AnexoIVSemRedistribuicao,
    AOrigem.AnexoV, AOrigem.AnexoVSemRedistribuicao, AOrigem.DataCadastro, AOrigem.DataAlteracao);
end;

function TAliquotasEfetivasSimplesRepositoryStub.ObterPorId(const AId: string;
  AEmpresaId: Integer): AliquotasEfetivasSimplesEtd;
var
  indice: Integer;
begin
  Inc(FObterPorIdChamadas);
  FUltimaEmpresaObtida := AEmpresaId;

  if FFalharNaObtencao then
    raise Exception.Create('Falha simulada na obtencao de aliquotas');

  indice := IndicePorId(AId);

  if (indice < 0) or (AliquotasEfetivasSimplesEtd(FAliquotas[indice]).CodEmpresa <> AEmpresaId) then
    Result := nil
  else
    Result := Copiar(AliquotasEfetivasSimplesEtd(FAliquotas[indice]));
end;

function TAliquotasEfetivasSimplesRepositoryStub.ObterPorPeriodo(AEmpresaId: Integer;
  const APeriodo: string): AliquotasEfetivasSimplesEtd;
var
  indice: Integer;
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  Inc(FObterPorPeriodoChamadas);
  FUltimaEmpresaObtida := AEmpresaId;
  FUltimoPeriodoObtido := APeriodo;

  if FFalharNaObtencao then
    raise Exception.Create('Falha simulada na obtencao de aliquotas');

  Result := nil;

  for indice := 0 to FAliquotas.Count - 1 do
  begin
    aliquotas := AliquotasEfetivasSimplesEtd(FAliquotas[indice]);

    if (aliquotas.CodEmpresa = AEmpresaId) and (aliquotas.Periodo = APeriodo) then
    begin
      Result := Copiar(aliquotas);
      Exit;
    end;
  end;
end;

function TAliquotasEfetivasSimplesRepositoryStub.Inserir(
  const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
var
  gravada: AliquotasEfetivasSimplesEtd;
begin
  Inc(FInserirChamadas);

  if FFalharNoInserir then
    raise Exception.Create('Falha simulada no Inserir');

  Inc(FProximoId);
  gravada := AliquotasEfetivasSimplesEtd.Create('NOVO-' + IntToStr(FProximoId), AAliquotas.CodEmpresa,
    AAliquotas.Periodo, AAliquotas.FatorR, AAliquotas.AnexoI, AAliquotas.AnexoII,
    AAliquotas.AnexoIII, AAliquotas.AnexoIIISemRedistribuicao, AAliquotas.AnexoIV,
    AAliquotas.AnexoIVSemRedistribuicao, AAliquotas.AnexoV, AAliquotas.AnexoVSemRedistribuicao,
    Now, Now);
  FAliquotas.Add(gravada);
  Result := Copiar(gravada);
end;

function TAliquotasEfetivasSimplesRepositoryStub.Atualizar(
  const AAliquotas: AliquotasEfetivasSimplesEtd): AliquotasEfetivasSimplesEtd;
var
  indice: Integer;
  atual: AliquotasEfetivasSimplesEtd;
begin
  Inc(FAtualizarChamadas);

  if FFalharNoAtualizar then
    raise Exception.Create('Falha simulada no Atualizar');

  indice := IndicePorId(AAliquotas.Id);

  if indice < 0 then
    raise Exception.Create('TAliquotasEfetivasSimplesRepositoryStub.Atualizar: aliquotas inexistentes');

  atual := AliquotasEfetivasSimplesEtd(FAliquotas[indice]);
  atual.FatorR := AAliquotas.FatorR;
  atual.AnexoI := AAliquotas.AnexoI;
  atual.AnexoII := AAliquotas.AnexoII;
  atual.AnexoIII := AAliquotas.AnexoIII;
  atual.AnexoIIISemRedistribuicao := AAliquotas.AnexoIIISemRedistribuicao;
  atual.AnexoIV := AAliquotas.AnexoIV;
  atual.AnexoIVSemRedistribuicao := AAliquotas.AnexoIVSemRedistribuicao;
  atual.AnexoV := AAliquotas.AnexoV;
  atual.AnexoVSemRedistribuicao := AAliquotas.AnexoVSemRedistribuicao;
  Result := Copiar(atual);
end;

function TAliquotasEfetivasSimplesRepositoryStub.Excluir(const AId: string;
  AEmpresaId: Integer): Boolean;
var
  indice: Integer;
begin
  Inc(FExcluirChamadas);
  FUltimoIdExcluido := AId;
  FUltimaEmpresaExcluida := AEmpresaId;

  if FFalharNaExclusao then
    raise Exception.Create('Falha simulada na exclusao');

  if FRetornarFalsoNaExclusao then
  begin
    Result := False;
    Exit;
  end;

  indice := IndicePorId(AId);
  Result := (indice >= 0) and (AliquotasEfetivasSimplesEtd(FAliquotas[indice]).CodEmpresa = AEmpresaId);

  if Result then
    FAliquotas.Delete(indice);
end;

procedure TAliquotasEfetivasSimplesRepositoryStub.Semear(
  const AAliquotas: AliquotasEfetivasSimplesEtd);
begin
  FAliquotas.Add(Copiar(AAliquotas));
end;

function TAliquotasEfetivasSimplesRepositoryStub.Armazenada(
  const AId: string): AliquotasEfetivasSimplesEtd;
var
  indice: Integer;
begin
  indice := IndicePorId(AId);

  if indice < 0 then
    Result := nil
  else
    Result := AliquotasEfetivasSimplesEtd(FAliquotas[indice]);
end;

function TAliquotasEfetivasSimplesRepositoryStub.ArmazenadaPorPeriodo(AEmpresaId: Integer;
  const APeriodo: string): AliquotasEfetivasSimplesEtd;
var
  indice: Integer;
  aliquotas: AliquotasEfetivasSimplesEtd;
begin
  Result := nil;

  for indice := 0 to FAliquotas.Count - 1 do
  begin
    aliquotas := AliquotasEfetivasSimplesEtd(FAliquotas[indice]);

    if (aliquotas.CodEmpresa = AEmpresaId) and (aliquotas.Periodo = APeriodo) then
    begin
      Result := aliquotas;
      Exit;
    end;
  end;
end;

function TAliquotasEfetivasSimplesRepositoryStub.Quantidade: Integer;
begin
  Result := FAliquotas.Count;
end;

end.
