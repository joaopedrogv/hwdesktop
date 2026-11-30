unit Test_SincronizacaoRotinaRepository;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DateUtils,
  System.Generics.Collections,
  Data.DB,
  FireDAC.Comp.Client,
  QueryResultUnit,
  ParameterValueUnit,
  SincronizacaoTypesUnit,
  SincronizacaoRotinaRepositoryUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit;

type
  TLinhaSincronizacaoRotina = class
  public
    Chave: string;
    EmpresaId: Integer;
    Cursor: Integer;
    CursorNulo: Boolean;
    Token: string;
    ExpiraEm: TDateTime;
    ExpiraNulo: Boolean;
    UltimaSincronizacao: TDateTime;
    UltimaSincronizacaoNula: Boolean;
    UltimaTentativa: TDateTime;
    UltimaTentativaNula: Boolean;
    Resultado: string;
    ResultadoNulo: Boolean;
    AtualizadoEm: TDateTime;

    constructor Create(const AChave: string; const AEmpresaId: Integer);
  end;

  TComandoSincronizacao = class
  public
    Sql: string;
    Parametros: ParametersValues;

    constructor Create(const ASql: string;
      const AParametros: ParametersValues);
  end;

  TFakeSincronizacaoRotinaConnection = class(TFakeDatabaseConnection)
  private
    FLinhas: TObjectList<TLinhaSincronizacaoRotina>;
    FComandos: TObjectList<TComandoSincronizacao>;
    FSimularColisaoDeInsert: Boolean;

    function CriarConsultaPosse(
      const ALinha: TLinhaSincronizacaoRotina): QueryResult;
    function CriarConsultaEstado(
      const ALinha: TLinhaSincronizacaoRotina): QueryResult;
    function Parametro(const AParametros: ParametersValues;
      const ANome: string): ParameterValue;
    procedure Registrar(const ASql: string;
      const AParametros: ParametersValues);
  public
    constructor Create(ATransactionState: TTransactionSpyState);
    destructor Destroy; override;

    function LinhaDe(const AChave: string;
      const AEmpresaId: Integer): TLinhaSincronizacaoRotina;
    function EncontrarLinha(const AChave: string;
      const AEmpresaId: Integer): TLinhaSincronizacaoRotina;
    function ComandoContendo(const ATrecho: string): string;
    function ComandosContendo(const ATrecho: string): Integer;
    function ParametroDe(const ATrecho, ANome: string): ParameterValue;

    function CreateQuery(const SQL: string;
      const Params: ParametersValues): QueryResult; overload; override;
    procedure ExecuteCommand(const SQL: string;
      const Params: ParametersValues); overload; override;

    property Comandos: TObjectList<TComandoSincronizacao> read FComandos;
    property SimularColisaoDeInsert: Boolean
      read FSimularColisaoDeInsert write FSimularColisaoDeInsert;
  end;

  [TestFixture]
  TTestSincronizacaoRotinaRepository = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeSincronizacaoRotinaConnection;
    FRepositorio: SincronizacaoRotinaRepository;

    function DataHora(const AHora, AMinuto: Word): TDateTime;
    function MesmoInstante(const A, B: TDateTime): Boolean;
    procedure SemearLinha(const AChave: string; const AEmpresaId: Integer;
      const AToken: string; const AExpiraEm: TDateTime;
      const ACursor: Integer;
      const AUltimaSincronizacao, AUltimaTentativa: TDateTime;
      const AResultado: string);
    procedure VerificarSemTransacao;
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    [Test]
    procedure DeveAdquirirLeaseQuandoLinhaAusente;

    [Test]
    procedure DeveAdquirirLeaseQuandoExpiradoPreservandoCursorEEstado;

    [Test]
    procedure DeveAdquirirLeaseQuandoExpiracaoIgualAoAgora;

    [Test]
    procedure NaoDeveAdquirirQuandoLeaseOcupado;

    [Test]
    procedure NaoDeveAdquirirQuandoInsertColide;

    [Test]
    procedure DeveUsarWithLockNaAquisicaoENasGravacoesCondicionais;

    [Test]
    procedure DeveObterEstadoDaLinha;

    [Test]
    procedure DeveObterEstadoVazioQuandoLinhaAusente;

    [Test]
    procedure DeveObterEstadoComCamposNulos;

    [Test]
    procedure DeveObterEstadoNosLimitesDoCursor;

    [Test]
    procedure DeveGravarSucessoQuandoDonoEValido;

    [Test]
    procedure NaoDeveGravarSucessoComTokenAlheio;

    [Test]
    procedure NaoDeveGravarSucessoComLeaseExpiradoNaConfirmacao;

    [Test]
    procedure NaoDeveGravarSucessoComLeaseNulo;

    [Test]
    procedure DeveGravarFalhaQuandoDonoEValido;

    [Test]
    procedure NaoDeveGravarFalhaComTokenAlheio;

    [Test]
    procedure NaoDeveGravarFalhaComLeaseExpiradoNaConfirmacao;

    [Test]
    procedure NaoDeveGravarFalhaComLeaseNulo;

    [Test]
    procedure DeveLiberarSomenteODonoAlterandoApenasLeaseExpiracao;

    [Test]
    procedure NaoDeveLiberarLinhaDeOutroDono;

    [Test]
    procedure NaoDeveLiberarLeaseNulo;

    [Test]
    procedure DeveManterChavesEEmpresasIndependentes;

    [Test]
    procedure NaoDeveUsarEstruturasDaConfigSistema;

    [Test]
    procedure NaoDeveGerenciarTransacao;
  end;

implementation

const
  CHAVE_MARCO_FISCAL = 'marco_fiscal_sincronizacao';
  CHAVE_OLAP = 'olap_sincronizacao_teste';
  EMPRESA_PADRAO = 0;
  EMPRESA_ALTERNATIVA = 7;
  TTL_MINUTOS = 10;
  TOKEN_PROPRIO = '3f2504e0-4f89-11d3-9a0c-0305e82c3301';
  TOKEN_TERCEIRO = '7c9e6679-7425-40de-944b-e07fc1f90ae7';
  RESULTADO_SINCRONIZADO = 'sincronizado';
  RESULTADO_FALHA = 'falha';

function Instante(const AHora, AMinuto: Word): TDateTime;
begin
  Result := EncodeDate(2026, 11, 28) + EncodeTime(AHora, AMinuto, 0, 0);
end;

{ TLinhaSincronizacaoRotina }

constructor TLinhaSincronizacaoRotina.Create(const AChave: string;
  const AEmpresaId: Integer);
begin
  inherited Create;
  Chave := AChave;
  EmpresaId := AEmpresaId;
  CursorNulo := True;
  ExpiraNulo := True;
  UltimaSincronizacaoNula := True;
  UltimaTentativaNula := True;
  ResultadoNulo := True;
end;

{ TComandoSincronizacao }

constructor TComandoSincronizacao.Create(const ASql: string;
  const AParametros: ParametersValues);
begin
  inherited Create;
  Sql := ASql;
  Parametros := AParametros;
end;

{ TFakeSincronizacaoRotinaConnection }

constructor TFakeSincronizacaoRotinaConnection.Create(
  ATransactionState: TTransactionSpyState);
begin
  inherited Create(ATransactionState);
  FLinhas := TObjectList<TLinhaSincronizacaoRotina>.Create(True);
  FComandos := TObjectList<TComandoSincronizacao>.Create(True);
end;

destructor TFakeSincronizacaoRotinaConnection.Destroy;
begin
  FLinhas.Free;
  FComandos.Free;
  inherited;
end;

function TFakeSincronizacaoRotinaConnection.EncontrarLinha(
  const AChave: string; const AEmpresaId: Integer): TLinhaSincronizacaoRotina;
var
  Indice: Integer;
begin
  for Indice := 0 to FLinhas.Count - 1 do
    if (FLinhas[Indice].Chave = AChave) and
      (FLinhas[Indice].EmpresaId = AEmpresaId) then
    begin
      Result := FLinhas[Indice];
      Exit;
    end;

  Result := nil;
end;

function TFakeSincronizacaoRotinaConnection.LinhaDe(const AChave: string;
  const AEmpresaId: Integer): TLinhaSincronizacaoRotina;
begin
  Result := EncontrarLinha(AChave, AEmpresaId);

  if Result = nil then
  begin
    Result := TLinhaSincronizacaoRotina.Create(AChave, AEmpresaId);
    FLinhas.Add(Result);
  end;
end;

function TFakeSincronizacaoRotinaConnection.Parametro(
  const AParametros: ParametersValues;
  const ANome: string): ParameterValue;
var
  Indice: Integer;
begin
  for Indice := 0 to Length(AParametros) - 1 do
    if SameText(AParametros[Indice].Name, ANome) then
    begin
      Result := AParametros[Indice];
      Exit;
    end;

  raise Exception.Create('Parametro ausente no fake: ' + ANome);
end;

procedure TFakeSincronizacaoRotinaConnection.Registrar(const ASql: string;
  const AParametros: ParametersValues);
begin
  FComandos.Add(TComandoSincronizacao.Create(ASql, AParametros));
end;

function TFakeSincronizacaoRotinaConnection.ComandoContendo(
  const ATrecho: string): string;
var
  Indice: Integer;
begin
  Result := '';

  for Indice := 0 to FComandos.Count - 1 do
    if Pos(ATrecho, FComandos[Indice].Sql) > 0 then
    begin
      Result := FComandos[Indice].Sql;
      Exit;
    end;
end;

function TFakeSincronizacaoRotinaConnection.ComandosContendo(
  const ATrecho: string): Integer;
var
  Indice: Integer;
begin
  Result := 0;

  for Indice := 0 to FComandos.Count - 1 do
    if Pos(ATrecho, FComandos[Indice].Sql) > 0 then
      Inc(Result);
end;

function TFakeSincronizacaoRotinaConnection.ParametroDe(const ATrecho,
  ANome: string): ParameterValue;
var
  Indice: Integer;
begin
  for Indice := 0 to FComandos.Count - 1 do
    if Pos(ATrecho, FComandos[Indice].Sql) > 0 then
    begin
      Result := Parametro(FComandos[Indice].Parametros, ANome);
      Exit;
    end;

  raise Exception.Create('Comando ausente no fake: ' + ATrecho);
end;

function TFakeSincronizacaoRotinaConnection.CriarConsultaPosse(
  const ALinha: TLinhaSincronizacaoRotina): QueryResult;
var
  Tabela: TFDMemTable;
begin
  Tabela := TFDMemTable.Create(nil);
  try
    Tabela.FieldDefs.Add('TOKEN', ftString, 36);
    Tabela.FieldDefs.Add('LEASE_EXPIRA_EM', ftDateTime, 0);
    Tabela.CreateDataSet;

    if ALinha <> nil then
    begin
      Tabela.Append;

      if ALinha.Token = '' then
        Tabela.FieldByName('TOKEN').Clear
      else
        Tabela.FieldByName('TOKEN').AsString := ALinha.Token;

      if ALinha.ExpiraNulo then
        Tabela.FieldByName('LEASE_EXPIRA_EM').Clear
      else
        Tabela.FieldByName('LEASE_EXPIRA_EM').AsDateTime := ALinha.ExpiraEm;

      Tabela.Post;
    end;

    Result := QueryResult.Create(Tabela, '', True);
  except
    Tabela.Free;
    raise;
  end;
end;

function TFakeSincronizacaoRotinaConnection.CriarConsultaEstado(
  const ALinha: TLinhaSincronizacaoRotina): QueryResult;
var
  Tabela: TFDMemTable;
begin
  Tabela := TFDMemTable.Create(nil);
  try
    Tabela.FieldDefs.Add('CURSOR_API', ftSmallint, 0);
    Tabela.FieldDefs.Add('ULTIMA_SINCRONIZACAO', ftDateTime, 0);
    Tabela.FieldDefs.Add('ULTIMA_TENTATIVA', ftDateTime, 0);
    Tabela.FieldDefs.Add('RESULTADO', ftString, 255);
    Tabela.CreateDataSet;

    if ALinha <> nil then
    begin
      Tabela.Append;

      if ALinha.CursorNulo then
        Tabela.FieldByName('CURSOR_API').Clear
      else
        Tabela.FieldByName('CURSOR_API').AsInteger := ALinha.Cursor;

      if ALinha.UltimaSincronizacaoNula then
        Tabela.FieldByName('ULTIMA_SINCRONIZACAO').Clear
      else
        Tabela.FieldByName('ULTIMA_SINCRONIZACAO').AsDateTime :=
          ALinha.UltimaSincronizacao;

      if ALinha.UltimaTentativaNula then
        Tabela.FieldByName('ULTIMA_TENTATIVA').Clear
      else
        Tabela.FieldByName('ULTIMA_TENTATIVA').AsDateTime :=
          ALinha.UltimaTentativa;

      if ALinha.ResultadoNulo then
        Tabela.FieldByName('RESULTADO').Clear
      else
        Tabela.FieldByName('RESULTADO').AsString := ALinha.Resultado;

      Tabela.Post;
    end;

    Result := QueryResult.Create(Tabela, '', True);
  except
    Tabela.Free;
    raise;
  end;
end;

function TFakeSincronizacaoRotinaConnection.CreateQuery(const SQL: string;
  const Params: ParametersValues): QueryResult;
var
  Chave: string;
  EmpresaId: Integer;
begin
  Registrar(SQL, Params);

  if Pos('SELECT TOKEN, LEASE_EXPIRA_EM', SQL) = 1 then
  begin
    Chave := Parametro(Params, 'CHAVE').AsString;
    EmpresaId := Parametro(Params, 'EMPRESA').AsInteger;
    Result := CriarConsultaPosse(EncontrarLinha(Chave, EmpresaId));
    Exit;
  end;

  if Pos('SELECT CURSOR_API, ULTIMA_SINCRONIZACAO', SQL) = 1 then
  begin
    Chave := Parametro(Params, 'CHAVE').AsString;
    EmpresaId := Parametro(Params, 'EMPRESA').AsInteger;
    Result := CriarConsultaEstado(EncontrarLinha(Chave, EmpresaId));
    Exit;
  end;

  raise Exception.Create('Consulta nao suportada pelo fake: ' + SQL);
end;

procedure TFakeSincronizacaoRotinaConnection.ExecuteCommand(const SQL: string;
  const Params: ParametersValues);
var
  Linha: TLinhaSincronizacaoRotina;
  Chave: string;
  EmpresaId: Integer;
begin
  Registrar(SQL, Params);

  Chave := Parametro(Params, 'CHAVE').AsString;
  EmpresaId := Parametro(Params, 'EMPRESA').AsInteger;

  if Pos('INSERT INTO SINCRONIZACAO_ROTINA', SQL) > 0 then
  begin
    if FSimularColisaoDeInsert then
      raise Exception.Create('Colisao de insert simulada.');

    Linha := LinhaDe(Chave, EmpresaId);
    Linha.Cursor := 0;
    Linha.CursorNulo := False;
    Linha.Token := Parametro(Params, 'TOKEN').AsString;
    Linha.ExpiraEm := Parametro(Params, 'EXPIRA').AsDateTime;
    Linha.ExpiraNulo := False;
    Linha.UltimaSincronizacao := 0;
    Linha.UltimaSincronizacaoNula := True;
    Linha.UltimaTentativa := 0;
    Linha.UltimaTentativaNula := True;
    Linha.Resultado := '';
    Linha.ResultadoNulo := True;
    Linha.AtualizadoEm := Parametro(Params, 'AGORA').AsDateTime;
    Exit;
  end;

  if Pos('SET TOKEN = :TOKEN', SQL) > 0 then
  begin
    Linha := EncontrarLinha(Chave, EmpresaId);

    if Linha = nil then
      raise Exception.Create('Linha ausente na aquisicao.');

    Linha.Token := Parametro(Params, 'TOKEN').AsString;
    Linha.ExpiraEm := Parametro(Params, 'EXPIRA').AsDateTime;
    Linha.ExpiraNulo := False;
    Linha.AtualizadoEm := Parametro(Params, 'AGORA').AsDateTime;
    Exit;
  end;

  if Pos('SET CURSOR_API = :CURSOR_API', SQL) > 0 then
  begin
    Linha := EncontrarLinha(Chave, EmpresaId);

    if Linha = nil then
      raise Exception.Create('Linha ausente na gravacao de sucesso.');

    Linha.Cursor := Parametro(Params, 'CURSOR_API').AsInteger;
    Linha.CursorNulo := False;
    Linha.UltimaSincronizacao := Parametro(Params, 'AGORA').AsDateTime;
    Linha.UltimaSincronizacaoNula := False;
    Linha.UltimaTentativa := Parametro(Params, 'AGORA').AsDateTime;
    Linha.UltimaTentativaNula := False;
    Linha.Resultado := Parametro(Params, 'RESULTADO').AsString;
    Linha.ResultadoNulo := False;
    Linha.AtualizadoEm := Parametro(Params, 'AGORA').AsDateTime;
    Exit;
  end;

  if Pos('SET ULTIMA_TENTATIVA = :AGORA, RESULTADO', SQL) > 0 then
  begin
    Linha := EncontrarLinha(Chave, EmpresaId);

    if Linha = nil then
      raise Exception.Create('Linha ausente na gravacao de falha.');

    Linha.UltimaTentativa := Parametro(Params, 'AGORA').AsDateTime;
    Linha.UltimaTentativaNula := False;
    Linha.Resultado := Parametro(Params, 'RESULTADO').AsString;
    Linha.ResultadoNulo := False;
    Linha.AtualizadoEm :=
      Parametro(Params, 'AGORA_CONFIRMACAO').AsDateTime;
    Exit;
  end;

  if Pos('SET LEASE_EXPIRA_EM = :AGORA', SQL) > 0 then
  begin
    if Pos('TOKEN = :TOKEN', SQL) = 0 then
      raise Exception.Create('Liberacao sem filtro de token.');

    Linha := EncontrarLinha(Chave, EmpresaId);

    if (Linha <> nil) and
      (Linha.Token = Parametro(Params, 'TOKEN').AsString) then
    begin
      Linha.ExpiraEm := Parametro(Params, 'AGORA').AsDateTime;
      Linha.ExpiraNulo := False;
    end;

    Exit;
  end;

  raise Exception.Create('Comando nao suportado pelo fake: ' + SQL);
end;

{ TTestSincronizacaoRotinaRepository }

procedure TTestSincronizacaoRotinaRepository.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeSincronizacaoRotinaConnection.Create(FTransactionState);
  FRepositorio := SincronizacaoRotinaRepository.Create(FConnection);
end;

procedure TTestSincronizacaoRotinaRepository.TearDown;
begin
  FreeAndNil(FRepositorio);
  FreeAndNil(FConnection);
  FreeAndNil(FTransactionState);
end;

function TTestSincronizacaoRotinaRepository.DataHora(
  const AHora, AMinuto: Word): TDateTime;
begin
  Result := Instante(AHora, AMinuto);
end;

function TTestSincronizacaoRotinaRepository.MesmoInstante(
  const A, B: TDateTime): Boolean;
begin
  Result := Abs(A - B) < (1 / SecsPerDay);
end;

procedure TTestSincronizacaoRotinaRepository.SemearLinha(
  const AChave: string; const AEmpresaId: Integer; const AToken: string;
  const AExpiraEm: TDateTime; const ACursor: Integer;
  const AUltimaSincronizacao, AUltimaTentativa: TDateTime;
  const AResultado: string);
var
  Linha: TLinhaSincronizacaoRotina;
begin
  Linha := FConnection.LinhaDe(AChave, AEmpresaId);
  Linha.Token := AToken;
  Linha.ExpiraEm := AExpiraEm;
  Linha.ExpiraNulo := False;
  Linha.Cursor := ACursor;
  Linha.CursorNulo := False;
  Linha.UltimaSincronizacao := AUltimaSincronizacao;
  Linha.UltimaSincronizacaoNula := False;
  Linha.UltimaTentativa := AUltimaTentativa;
  Linha.UltimaTentativaNula := False;
  Linha.Resultado := AResultado;
  Linha.ResultadoNulo := AResultado = '';
  Linha.AtualizadoEm := AUltimaTentativa;
end;

procedure TTestSincronizacaoRotinaRepository.VerificarSemTransacao;
begin
  Assert.AreEqual(0, FTransactionState.Ocorrencias('BeginTransaction'));
  Assert.AreEqual(0, FTransactionState.Ocorrencias('Commit'));
  Assert.AreEqual(0, FTransactionState.Ocorrencias('Rollback'));
  Assert.AreEqual(0, FTransactionState.Ocorrencias('FreeTransaction'));
  Assert.AreEqual(0, FTransactionState.TransacoesAbertas);
  Assert.IsFalse(FConnection.BeginTransactionCalled);
end;

procedure TTestSincronizacaoRotinaRepository.DeveAdquirirLeaseQuandoLinhaAusente;
var
  Lease: SincronizacaoLease;
  Agora: TDateTime;
  Linha: TLinhaSincronizacaoRotina;
  Sql: string;
begin
  Agora := DataHora(10, 0);

  Assert.IsTrue(FRepositorio.TryAcquire(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Agora, TTL_MINUTOS, Lease));

  Assert.IsFalse(Lease.IsNull);
  Assert.AreEqual(36, Length(Lease.Token));
  Assert.IsTrue(MesmoInstante(IncMinute(Agora, TTL_MINUTOS), Lease.ExpiraEm));

  Linha := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.IsNotNull(Linha);
  Assert.AreEqual(CHAVE_MARCO_FISCAL, Linha.Chave);
  Assert.AreEqual(EMPRESA_PADRAO, Linha.EmpresaId);
  Assert.AreEqual(Lease.Token, Linha.Token);
  Assert.IsFalse(Linha.CursorNulo);
  Assert.AreEqual(0, Linha.Cursor);
  Assert.IsFalse(Linha.ExpiraNulo);
  Assert.IsTrue(MesmoInstante(Lease.ExpiraEm, Linha.ExpiraEm));
  Assert.IsTrue(MesmoInstante(Agora, Linha.AtualizadoEm));
  Assert.IsTrue(Linha.UltimaSincronizacaoNula);
  Assert.IsTrue(Linha.UltimaTentativaNula);
  Assert.IsTrue(Linha.ResultadoNulo);

  Assert.AreEqual(1,
    FConnection.ComandosContendo('INSERT INTO SINCRONIZACAO_ROTINA'));
  Assert.AreEqual(2, FConnection.ComandosContendo('WITH LOCK'));

  Sql := FConnection.ComandoContendo('INSERT INTO SINCRONIZACAO_ROTINA');
  Assert.IsTrue(Pos(
    '(CHAVE, COD_EMPRESA, CURSOR_API, TOKEN, LEASE_EXPIRA_EM, ATUALIZADO_EM)',
    Sql) > 0);
  Assert.IsTrue(Pos(
    'VALUES (:CHAVE, :EMPRESA, 0, :TOKEN, :EXPIRA, :AGORA)', Sql) > 0);
  Assert.IsTrue(MesmoInstante(Agora,
    FConnection.ParametroDe('INSERT INTO SINCRONIZACAO_ROTINA',
      'AGORA').AsDateTime));
  Assert.AreEqual(EMPRESA_PADRAO,
    FConnection.ParametroDe('INSERT INTO SINCRONIZACAO_ROTINA',
      'EMPRESA').AsInteger);

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.DeveAdquirirLeaseQuandoExpiradoPreservandoCursorEEstado;
var
  Lease: SincronizacaoLease;
  Agora, UltimaSincronizacao, UltimaTentativa: TDateTime;
  Linha: TLinhaSincronizacaoRotina;
  Sql: string;
begin
  Agora := DataHora(10, 0);
  UltimaSincronizacao := DataHora(9, 0);
  UltimaTentativa := DataHora(9, 30);
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_TERCEIRO,
    IncMinute(Agora, -1), 9, UltimaSincronizacao, UltimaTentativa,
    RESULTADO_SINCRONIZADO);

  Assert.IsTrue(FRepositorio.TryAcquire(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Agora, TTL_MINUTOS, Lease));

  Linha := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.IsTrue(Linha.Token <> TOKEN_TERCEIRO);
  Assert.AreEqual(Lease.Token, Linha.Token);
  Assert.IsTrue(MesmoInstante(IncMinute(Agora, TTL_MINUTOS), Linha.ExpiraEm));
  Assert.IsTrue(MesmoInstante(Agora, Linha.AtualizadoEm));
  Assert.AreEqual(9, Linha.Cursor);
  Assert.IsTrue(MesmoInstante(UltimaSincronizacao,
    Linha.UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(UltimaTentativa, Linha.UltimaTentativa));
  Assert.AreEqual(RESULTADO_SINCRONIZADO, Linha.Resultado);

  Assert.AreEqual(0,
    FConnection.ComandosContendo('INSERT INTO SINCRONIZACAO_ROTINA'));
  Assert.AreEqual(1,
    FConnection.ComandosContendo('UPDATE SINCRONIZACAO_ROTINA'));
  Assert.AreEqual(2, FConnection.ComandosContendo('WITH LOCK'));

  Sql := FConnection.ComandoContendo('UPDATE SINCRONIZACAO_ROTINA');
  Assert.IsTrue(Pos(
    'SET TOKEN = :TOKEN, LEASE_EXPIRA_EM = :EXPIRA, ATUALIZADO_EM = :AGORA',
    Sql) > 0);
  Assert.AreEqual(0, Pos('CURSOR_API', Sql));
  Assert.AreEqual(0, Pos('ULTIMA_SINCRONIZACAO', Sql));
  Assert.AreEqual(0, Pos('ULTIMA_TENTATIVA', Sql));
  Assert.AreEqual(0, Pos('RESULTADO', Sql));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.DeveAdquirirLeaseQuandoExpiracaoIgualAoAgora;
var
  Lease: SincronizacaoLease;
  Agora: TDateTime;
begin
  Agora := DataHora(10, 0);
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_TERCEIRO, Agora, 3,
    DataHora(9, 0), DataHora(9, 30), RESULTADO_SINCRONIZADO);

  Assert.IsTrue(FRepositorio.TryAcquire(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Agora, TTL_MINUTOS, Lease));

  Assert.IsFalse(Lease.IsNull);
  Assert.AreEqual(1,
    FConnection.ComandosContendo('UPDATE SINCRONIZACAO_ROTINA'));
  Assert.AreEqual(0,
    FConnection.ComandosContendo('INSERT INTO SINCRONIZACAO_ROTINA'));
  Assert.AreEqual(3,
    FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO).Cursor);

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveAdquirirQuandoLeaseOcupado;
var
  Lease: SincronizacaoLease;
  Agora: TDateTime;
  Linha: TLinhaSincronizacaoRotina;
begin
  Agora := DataHora(10, 0);
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_TERCEIRO,
    IncMinute(Agora, 10), 4, DataHora(9, 0), DataHora(9, 30),
    RESULTADO_SINCRONIZADO);

  Assert.IsFalse(FRepositorio.TryAcquire(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Agora, TTL_MINUTOS, Lease));

  Assert.IsTrue(Lease.IsNull);

  Linha := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.AreEqual(TOKEN_TERCEIRO, Linha.Token);
  Assert.IsTrue(MesmoInstante(IncMinute(Agora, 10), Linha.ExpiraEm));
  Assert.AreEqual(4, Linha.Cursor);

  Assert.AreEqual(0,
    FConnection.ComandosContendo('UPDATE SINCRONIZACAO_ROTINA'));
  Assert.AreEqual(0,
    FConnection.ComandosContendo('INSERT INTO SINCRONIZACAO_ROTINA'));
  Assert.AreEqual(1, FConnection.ComandosContendo('WITH LOCK'));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveAdquirirQuandoInsertColide;
var
  Lease: SincronizacaoLease;
  Agora: TDateTime;
begin
  Agora := DataHora(10, 0);
  FConnection.SimularColisaoDeInsert := True;

  Assert.IsFalse(FRepositorio.TryAcquire(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Agora, TTL_MINUTOS, Lease));

  Assert.IsTrue(Lease.IsNull);
  Assert.IsNull(FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO));
  Assert.AreEqual(1,
    FConnection.ComandosContendo('INSERT INTO SINCRONIZACAO_ROTINA'));
  Assert.AreEqual(0,
    FConnection.ComandosContendo('UPDATE SINCRONIZACAO_ROTINA'));
  Assert.AreEqual(1, FConnection.ComandosContendo('WITH LOCK'));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.DeveUsarWithLockNaAquisicaoENasGravacoesCondicionais;
var
  Lease: SincronizacaoLease;
  Estado: TSincronizacaoEstado;
  Agora: TDateTime;
  Indice: Integer;
  Sql: string;
begin
  Agora := DataHora(10, 0);

  Assert.IsTrue(FRepositorio.TryAcquire(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Agora, TTL_MINUTOS, Lease));
  Assert.AreEqual(2, FConnection.ComandosContendo('WITH LOCK'));

  Assert.IsTrue(FRepositorio.GravarSucesso(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Lease, 5, Agora, Agora, RESULTADO_SINCRONIZADO));
  Assert.AreEqual(3, FConnection.ComandosContendo('WITH LOCK'));

  Assert.IsTrue(FRepositorio.GravarFalhaSeDono(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, Lease, Agora, Agora, RESULTADO_FALHA));
  Assert.AreEqual(4, FConnection.ComandosContendo('WITH LOCK'));

  Estado := FRepositorio.ObterEstado(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.AreEqual(4, FConnection.ComandosContendo('WITH LOCK'));
  Assert.AreEqual(5, Integer(Estado.Cursor));

  for Indice := 0 to FConnection.Comandos.Count - 1 do
  begin
    Sql := FConnection.Comandos[Indice].Sql;

    if Pos('WITH LOCK', Sql) > 0 then
    begin
      Assert.AreEqual(1, Pos('SELECT', Sql),
        'WITH LOCK so aparece em leitura de posse: ' + Sql);
      Assert.IsTrue(Pos('SINCRONIZACAO_ROTINA', Sql) > 0);
    end;
  end;

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.DeveObterEstadoDaLinha;
var
  Estado: TSincronizacaoEstado;
  UltimaSincronizacao, UltimaTentativa: TDateTime;
begin
  UltimaSincronizacao := DataHora(9, 0);
  UltimaTentativa := DataHora(9, 30);
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, '', 0, 12,
    UltimaSincronizacao, UltimaTentativa, RESULTADO_FALHA);

  Estado := FRepositorio.ObterEstado(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);

  Assert.AreEqual(12, Integer(Estado.Cursor));
  Assert.IsTrue(MesmoInstante(UltimaSincronizacao,
    Estado.UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(UltimaTentativa, Estado.UltimaTentativa));
  Assert.AreEqual(RESULTADO_FALHA, Estado.Resultado);

  Assert.AreEqual(1, FConnection.ComandosContendo('SELECT CURSOR_API'));
  Assert.AreEqual(0, FConnection.ComandosContendo('WITH LOCK'));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.DeveObterEstadoVazioQuandoLinhaAusente;
var
  Estado: TSincronizacaoEstado;
begin
  Estado := FRepositorio.ObterEstado(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);

  Assert.AreEqual(0, Integer(Estado.Cursor));
  Assert.IsTrue(Estado.UltimaSincronizacao = 0);
  Assert.IsTrue(Estado.UltimaTentativa = 0);
  Assert.AreEqual('', Estado.Resultado);

  Assert.AreEqual(1, FConnection.ComandosContendo('SELECT CURSOR_API'));
  Assert.AreEqual(0, FConnection.ComandosContendo('WITH LOCK'));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.DeveObterEstadoComCamposNulos;
var
  Estado: TSincronizacaoEstado;
  Linha: TLinhaSincronizacaoRotina;
begin
  Linha := FConnection.LinhaDe(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Linha.CursorNulo := True;
  Linha.UltimaSincronizacaoNula := True;
  Linha.UltimaTentativaNula := True;
  Linha.ResultadoNulo := True;

  Estado := FRepositorio.ObterEstado(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);

  Assert.AreEqual(0, Integer(Estado.Cursor));
  Assert.IsTrue(Estado.UltimaSincronizacao = 0);
  Assert.IsTrue(Estado.UltimaTentativa = 0);
  Assert.AreEqual('', Estado.Resultado);
end;

procedure TTestSincronizacaoRotinaRepository.DeveObterEstadoNosLimitesDoCursor;
var
  Estado: TSincronizacaoEstado;
begin
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, '', 0, 0,
    DataHora(9, 0), DataHora(9, 30), RESULTADO_SINCRONIZADO);
  SemearLinha(CHAVE_OLAP, EMPRESA_PADRAO, '', 0, 32767,
    DataHora(9, 0), DataHora(9, 30), RESULTADO_SINCRONIZADO);

  Estado := FRepositorio.ObterEstado(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.AreEqual(0, Integer(Estado.Cursor));

  Estado := FRepositorio.ObterEstado(CHAVE_OLAP, EMPRESA_PADRAO);
  Assert.AreEqual(32767, Integer(Estado.Cursor));
end;

procedure TTestSincronizacaoRotinaRepository.DeveGravarSucessoQuandoDonoEValido;
var
  Lease: SincronizacaoLease;
  Agora, Confirmacao, ExpiraEm: TDateTime;
  Linha: TLinhaSincronizacaoRotina;
  Sql: string;
begin
  Agora := DataHora(10, 0);
  Confirmacao := DataHora(10, 1);
  ExpiraEm := IncMinute(Confirmacao, 10);
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_PROPRIO, ExpiraEm,
    4, DataHora(9, 0), DataHora(9, 30), RESULTADO_FALHA);
  Lease := SincronizacaoLease.Create(TOKEN_PROPRIO, ExpiraEm);

  Assert.IsTrue(FRepositorio.GravarSucesso(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Lease, 12, Agora, Confirmacao, RESULTADO_SINCRONIZADO));

  Linha := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.AreEqual(12, Linha.Cursor);
  Assert.IsTrue(MesmoInstante(Agora, Linha.UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(Agora, Linha.UltimaTentativa));
  Assert.AreEqual(RESULTADO_SINCRONIZADO, Linha.Resultado);
  Assert.IsFalse(Linha.ResultadoNulo);
  Assert.IsTrue(MesmoInstante(Agora, Linha.AtualizadoEm));
  Assert.AreEqual(TOKEN_PROPRIO, Linha.Token);
  Assert.IsTrue(MesmoInstante(ExpiraEm, Linha.ExpiraEm));

  Sql := FConnection.ComandoContendo('SET CURSOR_API = :CURSOR_API');
  Assert.IsTrue(Pos('CURSOR_API = :CURSOR_API', Sql) > 0);
  Assert.IsTrue(Pos('ULTIMA_SINCRONIZACAO = :AGORA', Sql) > 0);
  Assert.IsTrue(Pos('ULTIMA_TENTATIVA = :AGORA', Sql) > 0);
  Assert.IsTrue(Pos('RESULTADO = :RESULTADO', Sql) > 0);
  Assert.IsTrue(Pos('ATUALIZADO_EM = :AGORA', Sql) > 0);
  Assert.AreEqual(0, Pos('TOKEN', Sql));
  Assert.AreEqual(0, Pos('LEASE_EXPIRA_EM', Sql));

  Assert.AreEqual(12,
    FConnection.ParametroDe('SET CURSOR_API = :CURSOR_API', 'CURSOR_API').AsInteger);
  Assert.IsTrue(MesmoInstante(Agora,
    FConnection.ParametroDe('SET CURSOR_API = :CURSOR_API', 'AGORA').AsDateTime));
  Assert.AreEqual(RESULTADO_SINCRONIZADO,
    FConnection.ParametroDe('SET CURSOR_API = :CURSOR_API', 'RESULTADO').AsString);
  Assert.AreEqual(1, FConnection.ComandosContendo('WITH LOCK'));
  Assert.AreEqual(0,
    FConnection.ComandosContendo('INSERT INTO SINCRONIZACAO_ROTINA'));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveGravarSucessoComTokenAlheio;
var
  Lease: SincronizacaoLease;
  Agora, Confirmacao, ExpiraEm: TDateTime;
  Linha: TLinhaSincronizacaoRotina;
begin
  Agora := DataHora(10, 0);
  Confirmacao := DataHora(10, 1);
  ExpiraEm := IncMinute(Confirmacao, 10);
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_TERCEIRO, ExpiraEm,
    4, DataHora(9, 0), DataHora(9, 30), RESULTADO_FALHA);
  Lease := SincronizacaoLease.Create(TOKEN_PROPRIO, ExpiraEm);

  Assert.IsFalse(FRepositorio.GravarSucesso(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, Lease, 12, Agora, Confirmacao,
    RESULTADO_SINCRONIZADO));

  Linha := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.AreEqual(TOKEN_TERCEIRO, Linha.Token);
  Assert.AreEqual(4, Linha.Cursor);
  Assert.IsTrue(MesmoInstante(DataHora(9, 0), Linha.UltimaSincronizacao));
  Assert.AreEqual(RESULTADO_FALHA, Linha.Resultado);
  Assert.IsTrue(MesmoInstante(DataHora(9, 30), Linha.AtualizadoEm));

  Assert.AreEqual(0,
    FConnection.ComandosContendo('SET CURSOR_API = :CURSOR_API'));
  Assert.AreEqual(1, FConnection.ComandosContendo('WITH LOCK'));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveGravarSucessoComLeaseExpiradoNaConfirmacao;
var
  Lease: SincronizacaoLease;
  Confirmacao: TDateTime;
begin
  Confirmacao := DataHora(10, 1);

  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_PROPRIO,
    Confirmacao, 4, DataHora(9, 0), DataHora(9, 30), RESULTADO_FALHA);
  Lease := SincronizacaoLease.Create(TOKEN_PROPRIO, Confirmacao);
  Assert.IsFalse(FRepositorio.GravarSucesso(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, Lease, 12, DataHora(10, 0), Confirmacao,
    RESULTADO_SINCRONIZADO));

  SemearLinha(CHAVE_OLAP, EMPRESA_ALTERNATIVA, TOKEN_PROPRIO,
    IncMinute(Confirmacao, -1), 6, DataHora(9, 0), DataHora(9, 30),
    RESULTADO_FALHA);
  Lease := SincronizacaoLease.Create(TOKEN_PROPRIO,
    IncMinute(Confirmacao, -1));
  Assert.IsFalse(FRepositorio.GravarSucesso(CHAVE_OLAP,
    EMPRESA_ALTERNATIVA, Lease, 13, DataHora(10, 0), Confirmacao,
    RESULTADO_SINCRONIZADO));

  Assert.AreEqual(0,
    FConnection.ComandosContendo('SET CURSOR_API = :CURSOR_API'));
  Assert.AreEqual(4, FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO).Cursor);
  Assert.AreEqual(6, FConnection.EncontrarLinha(CHAVE_OLAP,
    EMPRESA_ALTERNATIVA).Cursor);

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveGravarSucessoComLeaseNulo;
begin
  Assert.IsFalse(FRepositorio.GravarSucesso(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, SincronizacaoLease.NullInstance, 12, DataHora(10, 0),
    DataHora(10, 1), RESULTADO_SINCRONIZADO));

  Assert.AreEqual(0, FConnection.Comandos.Count);

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.DeveGravarFalhaQuandoDonoEValido;
var
  Lease: SincronizacaoLease;
  Tentativa, Confirmacao, ExpiraEm: TDateTime;
  Linha: TLinhaSincronizacaoRotina;
  Sql: string;
begin
  Tentativa := DataHora(10, 5);
  Confirmacao := DataHora(10, 6);
  ExpiraEm := IncMinute(Confirmacao, 10);
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_PROPRIO, ExpiraEm,
    7, DataHora(9, 0), DataHora(9, 30), RESULTADO_SINCRONIZADO);
  Lease := SincronizacaoLease.Create(TOKEN_PROPRIO, ExpiraEm);

  Assert.IsTrue(FRepositorio.GravarFalhaSeDono(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, Lease, Tentativa, Confirmacao, RESULTADO_FALHA));

  Linha := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.AreEqual(7, Linha.Cursor);
  Assert.IsTrue(MesmoInstante(DataHora(9, 0), Linha.UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(Tentativa, Linha.UltimaTentativa));
  Assert.AreEqual(RESULTADO_FALHA, Linha.Resultado);
  Assert.IsTrue(MesmoInstante(Confirmacao, Linha.AtualizadoEm));
  Assert.AreEqual(TOKEN_PROPRIO, Linha.Token);
  Assert.IsTrue(MesmoInstante(ExpiraEm, Linha.ExpiraEm));

  Sql := FConnection.ComandoContendo('SET ULTIMA_TENTATIVA = :AGORA');
  Assert.IsTrue(Pos('ULTIMA_TENTATIVA = :AGORA', Sql) > 0);
  Assert.IsTrue(Pos('RESULTADO = :RESULTADO', Sql) > 0);
  Assert.IsTrue(Pos('ATUALIZADO_EM = :AGORA_CONFIRMACAO', Sql) > 0);
  Assert.AreEqual(0, Pos('CURSOR_API', Sql));
  Assert.AreEqual(0, Pos('ULTIMA_SINCRONIZACAO', Sql));
  Assert.AreEqual(0, Pos('TOKEN', Sql));
  Assert.AreEqual(0, Pos('LEASE_EXPIRA_EM', Sql));

  Assert.IsTrue(MesmoInstante(Tentativa,
    FConnection.ParametroDe('SET ULTIMA_TENTATIVA = :AGORA',
      'AGORA').AsDateTime));
  Assert.IsTrue(MesmoInstante(Confirmacao,
    FConnection.ParametroDe('SET ULTIMA_TENTATIVA = :AGORA',
      'AGORA_CONFIRMACAO').AsDateTime));
  Assert.AreEqual(RESULTADO_FALHA,
    FConnection.ParametroDe('SET ULTIMA_TENTATIVA = :AGORA',
      'RESULTADO').AsString);
  Assert.AreEqual(1, FConnection.ComandosContendo('WITH LOCK'));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveGravarFalhaComTokenAlheio;
var
  Lease: SincronizacaoLease;
  ExpiraEm, Tentativa, Confirmacao: TDateTime;
  Linha: TLinhaSincronizacaoRotina;
begin
  Tentativa := DataHora(10, 5);
  Confirmacao := DataHora(10, 6);
  ExpiraEm := IncMinute(Confirmacao, 10);
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_TERCEIRO, ExpiraEm,
    7, DataHora(9, 0), DataHora(9, 30), RESULTADO_SINCRONIZADO);
  Lease := SincronizacaoLease.Create(TOKEN_PROPRIO, ExpiraEm);

  Assert.IsFalse(FRepositorio.GravarFalhaSeDono(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, Lease, Tentativa, Confirmacao, RESULTADO_FALHA));

  Linha := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.AreEqual(TOKEN_TERCEIRO, Linha.Token);
  Assert.AreEqual(7, Linha.Cursor);
  Assert.IsTrue(MesmoInstante(DataHora(9, 0), Linha.UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(DataHora(9, 30), Linha.UltimaTentativa));
  Assert.AreEqual(RESULTADO_SINCRONIZADO, Linha.Resultado);
  Assert.IsTrue(MesmoInstante(DataHora(9, 30), Linha.AtualizadoEm));

  Assert.AreEqual(0,
    FConnection.ComandosContendo('SET ULTIMA_TENTATIVA = :AGORA'));
  Assert.AreEqual(1, FConnection.ComandosContendo('WITH LOCK'));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveGravarFalhaComLeaseExpiradoNaConfirmacao;
var
  Lease: SincronizacaoLease;
  Tentativa, Confirmacao: TDateTime;
begin
  Tentativa := DataHora(10, 5);
  Confirmacao := DataHora(10, 6);

  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_PROPRIO,
    Confirmacao, 7, DataHora(9, 0), DataHora(9, 30),
    RESULTADO_SINCRONIZADO);
  Lease := SincronizacaoLease.Create(TOKEN_PROPRIO, Confirmacao);
  Assert.IsFalse(FRepositorio.GravarFalhaSeDono(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, Lease, Tentativa, Confirmacao, RESULTADO_FALHA));

  SemearLinha(CHAVE_OLAP, EMPRESA_ALTERNATIVA, TOKEN_PROPRIO,
    IncMinute(Confirmacao, -1), 8, DataHora(9, 0), DataHora(9, 30),
    RESULTADO_SINCRONIZADO);
  Lease := SincronizacaoLease.Create(TOKEN_PROPRIO,
    IncMinute(Confirmacao, -1));
  Assert.IsFalse(FRepositorio.GravarFalhaSeDono(CHAVE_OLAP,
    EMPRESA_ALTERNATIVA, Lease, Tentativa, Confirmacao, RESULTADO_FALHA));

  Assert.AreEqual(0,
    FConnection.ComandosContendo('SET ULTIMA_TENTATIVA = :AGORA'));
  Assert.IsTrue(MesmoInstante(DataHora(9, 30),
    FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL,
      EMPRESA_PADRAO).UltimaTentativa));
  Assert.IsTrue(MesmoInstante(DataHora(9, 30),
    FConnection.EncontrarLinha(CHAVE_OLAP,
      EMPRESA_ALTERNATIVA).UltimaTentativa));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveGravarFalhaComLeaseNulo;
begin
  Assert.IsFalse(FRepositorio.GravarFalhaSeDono(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, SincronizacaoLease.NullInstance, DataHora(10, 5),
    DataHora(10, 6), RESULTADO_FALHA));

  Assert.AreEqual(0, FConnection.Comandos.Count);

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.DeveLiberarSomenteODonoAlterandoApenasLeaseExpiracao;
var
  Lease: SincronizacaoLease;
  Liberacao, ExpiraEm: TDateTime;
  Linha: TLinhaSincronizacaoRotina;
  Sql: string;
begin
  ExpiraEm := DataHora(10, 10);
  Liberacao := DataHora(10, 15);
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_PROPRIO, ExpiraEm,
    11, DataHora(9, 0), DataHora(9, 30), RESULTADO_SINCRONIZADO);
  Linha := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Linha.AtualizadoEm := DataHora(9, 30);
  Lease := SincronizacaoLease.Create(TOKEN_PROPRIO, ExpiraEm);

  FRepositorio.Release(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, Lease, Liberacao);

  Assert.AreEqual(TOKEN_PROPRIO, Linha.Token);
  Assert.AreEqual(11, Linha.Cursor);
  Assert.IsTrue(MesmoInstante(DataHora(9, 0), Linha.UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(DataHora(9, 30), Linha.UltimaTentativa));
  Assert.AreEqual(RESULTADO_SINCRONIZADO, Linha.Resultado);
  Assert.IsTrue(MesmoInstante(DataHora(9, 30), Linha.AtualizadoEm));
  Assert.IsTrue(MesmoInstante(Liberacao, Linha.ExpiraEm));

  Sql := FConnection.ComandoContendo('SET LEASE_EXPIRA_EM = :AGORA');
  Assert.IsTrue(Pos('SET LEASE_EXPIRA_EM = :AGORA', Sql) > 0);
  Assert.IsTrue(Pos('AND TOKEN = :TOKEN', Sql) > 0);
  Assert.AreEqual(0, Pos('SET TOKEN', Sql));
  Assert.AreEqual(0, Pos('CURSOR_API', Sql));
  Assert.AreEqual(0, Pos('ULTIMA_SINCRONIZACAO', Sql));
  Assert.AreEqual(0, Pos('ULTIMA_TENTATIVA', Sql));
  Assert.AreEqual(0, Pos('RESULTADO', Sql));
  Assert.AreEqual(0, Pos('ATUALIZADO_EM', Sql));

  Assert.AreEqual(1,
    FConnection.ComandosContendo('SET LEASE_EXPIRA_EM = :AGORA'));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveLiberarLinhaDeOutroDono;
var
  Lease: SincronizacaoLease;
  ExpiraEm, Liberacao: TDateTime;
  Linha: TLinhaSincronizacaoRotina;
begin
  ExpiraEm := DataHora(10, 10);
  Liberacao := DataHora(10, 15);
  SemearLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, TOKEN_TERCEIRO, ExpiraEm,
    5, DataHora(9, 0), DataHora(9, 30), RESULTADO_SINCRONIZADO);
  Linha := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Linha.AtualizadoEm := DataHora(9, 30);
  Lease := SincronizacaoLease.Create(TOKEN_PROPRIO, ExpiraEm);

  FRepositorio.Release(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, Lease, Liberacao);

  Assert.AreEqual(TOKEN_TERCEIRO, Linha.Token);
  Assert.IsTrue(MesmoInstante(ExpiraEm, Linha.ExpiraEm));
  Assert.AreEqual(5, Linha.Cursor);
  Assert.IsTrue(MesmoInstante(DataHora(9, 0), Linha.UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(DataHora(9, 30), Linha.UltimaTentativa));
  Assert.AreEqual(RESULTADO_SINCRONIZADO, Linha.Resultado);
  Assert.IsTrue(MesmoInstante(DataHora(9, 30), Linha.AtualizadoEm));

  Assert.AreEqual(1,
    FConnection.ComandosContendo('SET LEASE_EXPIRA_EM = :AGORA'));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveLiberarLeaseNulo;
begin
  FRepositorio.Release(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    SincronizacaoLease.NullInstance, DataHora(10, 15));

  Assert.AreEqual(0, FConnection.Comandos.Count);

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.DeveManterChavesEEmpresasIndependentes;
var
  LeaseMarco, LeaseOlap, LeaseOutraEmpresa: SincronizacaoLease;
  Agora: TDateTime;
  LinhaMarco, LinhaOlap, LinhaOutraEmpresa: TLinhaSincronizacaoRotina;
begin
  Agora := DataHora(10, 0);

  Assert.IsTrue(FRepositorio.TryAcquire(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Agora, TTL_MINUTOS, LeaseMarco));
  Assert.IsTrue(FRepositorio.TryAcquire(CHAVE_OLAP, EMPRESA_PADRAO,
    Agora, TTL_MINUTOS, LeaseOlap));
  Assert.IsTrue(FRepositorio.TryAcquire(CHAVE_MARCO_FISCAL,
    EMPRESA_ALTERNATIVA, Agora, TTL_MINUTOS, LeaseOutraEmpresa));

  Assert.IsTrue(LeaseMarco.Token <> LeaseOlap.Token);
  Assert.IsTrue(LeaseMarco.Token <> LeaseOutraEmpresa.Token);
  Assert.IsTrue(LeaseOlap.Token <> LeaseOutraEmpresa.Token);

  Assert.IsTrue(FRepositorio.GravarSucesso(CHAVE_OLAP, EMPRESA_PADRAO,
    LeaseOlap, 5, Agora, Agora, RESULTADO_SINCRONIZADO));
  Assert.IsTrue(FRepositorio.GravarSucesso(CHAVE_MARCO_FISCAL,
    EMPRESA_ALTERNATIVA, LeaseOutraEmpresa, 8, Agora, Agora,
    RESULTADO_SINCRONIZADO));
  Assert.IsTrue(FRepositorio.GravarSucesso(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, LeaseMarco, 21, Agora, Agora, RESULTADO_SINCRONIZADO));

  LinhaMarco := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO);
  LinhaOlap := FConnection.EncontrarLinha(CHAVE_OLAP, EMPRESA_PADRAO);
  LinhaOutraEmpresa := FConnection.EncontrarLinha(CHAVE_MARCO_FISCAL,
    EMPRESA_ALTERNATIVA);

  Assert.AreEqual(21, LinhaMarco.Cursor);
  Assert.AreEqual(5, LinhaOlap.Cursor);
  Assert.AreEqual(8, LinhaOutraEmpresa.Cursor);
  Assert.AreEqual(LeaseMarco.Token, LinhaMarco.Token);
  Assert.AreEqual(LeaseOlap.Token, LinhaOlap.Token);
  Assert.AreEqual(LeaseOutraEmpresa.Token, LinhaOutraEmpresa.Token);
  Assert.IsTrue(MesmoInstante(Agora, LinhaMarco.UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(Agora, LinhaOlap.UltimaSincronizacao));
  Assert.IsTrue(MesmoInstante(Agora,
    LinhaOutraEmpresa.UltimaSincronizacao));

  Assert.AreEqual(0,
    FConnection.ComandosContendo(CHAVE_MARCO_FISCAL));
  Assert.AreEqual(0, FConnection.ComandosContendo(CHAVE_OLAP));

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveUsarEstruturasDaConfigSistema;
var
  Lease: SincronizacaoLease;
  Estado: TSincronizacaoEstado;
  Agora: TDateTime;
  Indice: Integer;
  Sql: string;
begin
  Agora := DataHora(10, 0);
  Assert.IsTrue(FRepositorio.TryAcquire(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Agora, TTL_MINUTOS, Lease));
  Estado := FRepositorio.ObterEstado(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.AreEqual(0, Integer(Estado.Cursor));
  Assert.IsTrue(FRepositorio.GravarSucesso(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, Lease, 6, Agora, Agora, RESULTADO_SINCRONIZADO));
  Assert.IsTrue(FRepositorio.GravarFalhaSeDono(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, Lease, Agora, Agora, RESULTADO_FALHA));
  FRepositorio.Release(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, Lease, Agora);

  Assert.IsTrue(FConnection.Comandos.Count > 0);
  Assert.AreEqual(FConnection.Comandos.Count,
    FConnection.ComandosContendo('SINCRONIZACAO_ROTINA'));

  for Indice := 0 to FConnection.Comandos.Count - 1 do
  begin
    Sql := FConnection.Comandos[Indice].Sql;

    Assert.AreEqual(0, Pos('CONFIG_SISTEMA', Sql),
      'Comando nao deve usar CONFIG_SISTEMA: ' + Sql);
    Assert.AreEqual(0, Pos('VALUE1_', Sql),
      'Comando nao deve usar VALUE1_: ' + Sql);
    Assert.AreEqual(0, Pos('ATIVO', Sql),
      'Comando nao deve usar ATIVO: ' + Sql);
    Assert.AreEqual(0, Pos('TAG', Sql),
      'Comando nao deve usar TAG: ' + Sql);
    Assert.AreEqual(0, Pos('DISPLAY_', Sql),
      'Comando nao deve usar DISPLAY_: ' + Sql);
    Assert.AreEqual(0, Pos('TYPE1_', Sql),
      'Comando nao deve usar TYPE1_: ' + Sql);
    Assert.AreEqual(0, Pos(CHAVE_MARCO_FISCAL, Sql),
      'Chave da rotina deve ser parametro: ' + Sql);
  end;

  VerificarSemTransacao;
end;

procedure TTestSincronizacaoRotinaRepository.NaoDeveGerenciarTransacao;
var
  Lease: SincronizacaoLease;
  Agora: TDateTime;
begin
  Agora := DataHora(10, 0);

  Assert.IsTrue(FRepositorio.TryAcquire(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO,
    Agora, TTL_MINUTOS, Lease));
  FRepositorio.ObterEstado(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO);
  Assert.IsTrue(FRepositorio.GravarSucesso(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, Lease, 6, Agora, Agora, RESULTADO_SINCRONIZADO));
  Assert.IsTrue(FRepositorio.GravarFalhaSeDono(CHAVE_MARCO_FISCAL,
    EMPRESA_PADRAO, Lease, Agora, Agora, RESULTADO_FALHA));
  FRepositorio.Release(CHAVE_MARCO_FISCAL, EMPRESA_PADRAO, Lease, Agora);

  VerificarSemTransacao;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSincronizacaoRotinaRepository);

end.
