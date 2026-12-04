unit Test_MarcoFiscalRepositoryUnit;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  System.Generics.Collections,
  Data.DB,
  FireDAC.Comp.Client,
  QueryResultUnit,
  ParameterValueUnit,
  DateAndTimeNullableUnit,
  MarcoFiscalEtdUnit,
  MarcoFiscalTypesUnit,
  MarcoFiscalRepositoryUnit,
  FakeTransactionUnit,
  FakeDatabaseConnectionUnit;

type
  TLinhaMarcoFiscal = class
  public
    Chave: string;
    VigenciaProducao: TDateTime;
    VigenciaHomologacao: TDateTime;
    Relogio: Integer;
    AtualizadoEm: TDateTime;
    AtualizadoEmNulo: Boolean;

    constructor Create(const AChave: string);
  end;

  TComandoMarcoFiscal = class
  public
    Sql: string;
    Parametros: ParametersValues;

    constructor Create(const ASql: string;
      const AParametros: ParametersValues);
  end;

  TFakeMarcoFiscalConnection = class(TFakeDatabaseConnection)
  private
    FLinhas: TObjectList<TLinhaMarcoFiscal>;
    FComandos: TObjectList<TComandoMarcoFiscal>;

    function CriarConsulta(const ALinha: TLinhaMarcoFiscal): QueryResult;
    function Parametro(const AParametros: ParametersValues;
      const ANome: string): ParameterValue;
    procedure Registrar(const ASql: string;
      const AParametros: ParametersValues);
  public
    constructor Create(ATransactionState: TTransactionSpyState);
    destructor Destroy; override;

    function LinhaDe(const AChave: string): TLinhaMarcoFiscal;
    function EncontrarLinha(const AChave: string): TLinhaMarcoFiscal;
    function ComandoContendo(const ATrecho: string): string;
    function ComandosContendo(const ATrecho: string): Integer;
    function ParametroDe(const ATrecho, ANome: string): ParameterValue;

    function CreateQuery(const SQL: string;
      const Params: ParametersValues): QueryResult; overload; override;
    procedure ExecuteCommand(const SQL: string;
      const Params: ParametersValues); overload; override;

    property Linhas: TObjectList<TLinhaMarcoFiscal> read FLinhas;
    property Comandos: TObjectList<TComandoMarcoFiscal> read FComandos;
  end;

  [TestFixture]
  TTestMarcoFiscalRepositoryUnit = class
  private
    FTransactionState: TTransactionSpyState;
    FConnection: TFakeMarcoFiscalConnection;
    FRepositorio: MarcoFiscalRepository;

    function CriarMarco(const AChave: string;
      const AVigenciaProducao, AVigenciaHomologacao: TDate;
      const ARelogio: SmallInt): MarcoFiscalEtd;
    procedure SemearLinha(const AChave: string;
      const AVigenciaProducao, AVigenciaHomologacao: TDate;
      const ARelogio: SmallInt);
  public
    [Setup]
    procedure Setup;

    [TearDown]
    procedure TearDown;

    // Custo unico do singleton TFDManager do FireDAC; ver Modern/.ai/context/testing-strategy.md.
    [Test]
    [IgnoreMemoryLeaks]
    procedure DeveInserirMarcoInexistente;

    [Test]
    procedure DeveAtualizarComRelogioMaiorMesmoComDataMenor;

    [Test]
    procedure DeveIgnorarRelogioIgual;

    [Test]
    procedure DeveIgnorarRelogioMenor;

    [Test]
    procedure DeveSerIdempotenteAoReaplicarOMesmoMarco;

    [Test]
    procedure NaoDeveExcluirLinhaAusenteDoLote;

    [Test]
    procedure DeveAceitarRelogioNoTeto;
  end;

implementation

const
  CHAVE_NFSE = 'NFSE.NT009.CINDOP';
  CHAVE_OUTRA = 'OUTRA.CAPACIDADE';
  MOTIVO_IGNORADO = 'relogio_menor_ou_igual';

{ TLinhaMarcoFiscal }

constructor TLinhaMarcoFiscal.Create(const AChave: string);
begin
  inherited Create;
  Chave := AChave;
  AtualizadoEmNulo := True;
end;

{ TComandoMarcoFiscal }

constructor TComandoMarcoFiscal.Create(const ASql: string;
  const AParametros: ParametersValues);
begin
  inherited Create;
  Sql := ASql;
  Parametros := AParametros;
end;

{ TFakeMarcoFiscalConnection }

constructor TFakeMarcoFiscalConnection.Create(
  ATransactionState: TTransactionSpyState);
begin
  inherited Create(ATransactionState);
  FLinhas := TObjectList<TLinhaMarcoFiscal>.Create(True);
  FComandos := TObjectList<TComandoMarcoFiscal>.Create(True);
end;

destructor TFakeMarcoFiscalConnection.Destroy;
begin
  FLinhas.Free;
  FComandos.Free;
  inherited;
end;

function TFakeMarcoFiscalConnection.EncontrarLinha(
  const AChave: string): TLinhaMarcoFiscal;
var
  Indice: Integer;
begin
  for Indice := 0 to FLinhas.Count - 1 do
    if FLinhas[Indice].Chave = AChave then
    begin
      Result := FLinhas[Indice];
      Exit;
    end;

  Result := nil;
end;

function TFakeMarcoFiscalConnection.LinhaDe(
  const AChave: string): TLinhaMarcoFiscal;
begin
  Result := EncontrarLinha(AChave);

  if Result = nil then
  begin
    Result := TLinhaMarcoFiscal.Create(AChave);
    FLinhas.Add(Result);
  end;
end;

function TFakeMarcoFiscalConnection.Parametro(
  const AParametros: ParametersValues; const ANome: string): ParameterValue;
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

procedure TFakeMarcoFiscalConnection.Registrar(const ASql: string;
  const AParametros: ParametersValues);
begin
  FComandos.Add(TComandoMarcoFiscal.Create(ASql, AParametros));
end;

function TFakeMarcoFiscalConnection.ComandoContendo(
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

function TFakeMarcoFiscalConnection.ComandosContendo(
  const ATrecho: string): Integer;
var
  Indice: Integer;
begin
  Result := 0;

  for Indice := 0 to FComandos.Count - 1 do
    if Pos(ATrecho, FComandos[Indice].Sql) > 0 then
      Inc(Result);
end;

function TFakeMarcoFiscalConnection.ParametroDe(const ATrecho,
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

function TFakeMarcoFiscalConnection.CriarConsulta(
  const ALinha: TLinhaMarcoFiscal): QueryResult;
var
  Tabela: TFDMemTable;
begin
  Tabela := TFDMemTable.Create(nil);
  try
    Tabela.FieldDefs.Add('CHAVE', ftString, 100);
    Tabela.FieldDefs.Add('VIGENCIA_PRODUCAO', ftDateTime, 0);
    Tabela.FieldDefs.Add('VIGENCIA_HOMOLOGACAO', ftDateTime, 0);
    Tabela.FieldDefs.Add('REL_LOGICO', ftSmallint, 0);
    Tabela.FieldDefs.Add('ATUALIZADO_EM', ftDateTime, 0);
    Tabela.CreateDataSet;

    if ALinha <> nil then
    begin
      Tabela.Append;
      Tabela.FieldByName('CHAVE').AsString := ALinha.Chave;
      Tabela.FieldByName('VIGENCIA_PRODUCAO').AsDateTime := ALinha.VigenciaProducao;
      Tabela.FieldByName('VIGENCIA_HOMOLOGACAO').AsDateTime := ALinha.VigenciaHomologacao;
      Tabela.FieldByName('REL_LOGICO').AsInteger := ALinha.Relogio;

      if ALinha.AtualizadoEmNulo then
        Tabela.FieldByName('ATUALIZADO_EM').Clear
      else
        Tabela.FieldByName('ATUALIZADO_EM').AsDateTime := ALinha.AtualizadoEm;

      Tabela.Post;
    end;

    Result := QueryResult.Create(Tabela, '', True);
  except
    Tabela.Free;
    raise;
  end;
end;

function TFakeMarcoFiscalConnection.CreateQuery(const SQL: string;
  const Params: ParametersValues): QueryResult;
begin
  Registrar(SQL, Params);

  if Pos('SELECT CHAVE, VIGENCIA_PRODUCAO, VIGENCIA_HOMOLOGACAO, ' +
    'REL_LOGICO, ATUALIZADO_EM FROM MARCO_FISCAL', SQL) = 1 then
  begin
    Result := CriarConsulta(EncontrarLinha(
      Parametro(Params, 'CHAVE').AsString));
    Exit;
  end;

  raise Exception.Create('Consulta nao suportada pelo fake: ' + SQL);
end;

procedure TFakeMarcoFiscalConnection.ExecuteCommand(const SQL: string;
  const Params: ParametersValues);
var
  Linha: TLinhaMarcoFiscal;
  RelogioCondicao: Integer;
begin
  Registrar(SQL, Params);

  if Pos('INSERT INTO MARCO_FISCAL', SQL) > 0 then
  begin
    if EncontrarLinha(Parametro(Params, 'CHAVE_FILTRO').AsString) = nil then
    begin
      Linha := LinhaDe(Parametro(Params, 'CHAVE').AsString);
      Linha.VigenciaProducao := Parametro(Params, 'VIGENCIA_PRODUCAO').AsDateTime;
      Linha.VigenciaHomologacao := Parametro(Params, 'VIGENCIA_HOMOLOGACAO').AsDateTime;
      Linha.Relogio := Parametro(Params, 'REL_LOGICO').AsInteger;
      Linha.AtualizadoEmNulo := Parametro(Params, 'ATUALIZADO_EM').ParamType = ptNull;
      Linha.AtualizadoEm := Parametro(Params, 'ATUALIZADO_EM').AsDateTime;
    end;

    Exit;
  end;

  if Pos('UPDATE MARCO_FISCAL', SQL) > 0 then
  begin
    Linha := EncontrarLinha(Parametro(Params, 'CHAVE').AsString);
    RelogioCondicao := Parametro(Params, 'REL_LOGICO_CONDICAO').AsInteger;

    if (Linha <> nil) and (Linha.Relogio < RelogioCondicao) then
    begin
      Linha.VigenciaProducao := Parametro(Params, 'VIGENCIA_PRODUCAO').AsDateTime;
      Linha.VigenciaHomologacao := Parametro(Params, 'VIGENCIA_HOMOLOGACAO').AsDateTime;
      Linha.Relogio := Parametro(Params, 'REL_LOGICO_NOVO').AsInteger;
      Linha.AtualizadoEmNulo := Parametro(Params, 'ATUALIZADO_EM').ParamType = ptNull;
      Linha.AtualizadoEm := Parametro(Params, 'ATUALIZADO_EM').AsDateTime;
    end;

    Exit;
  end;

  raise Exception.Create('Comando nao suportado pelo fake: ' + SQL);
end;

{ TTestMarcoFiscalRepositoryUnit }

procedure TTestMarcoFiscalRepositoryUnit.Setup;
begin
  FTransactionState := TTransactionSpyState.Create;
  FConnection := TFakeMarcoFiscalConnection.Create(FTransactionState);
  FRepositorio := MarcoFiscalRepository.Create(FConnection);
end;

procedure TTestMarcoFiscalRepositoryUnit.TearDown;
begin
  FreeAndNil(FRepositorio);
  FreeAndNil(FConnection);
  FreeAndNil(FTransactionState);
end;

function TTestMarcoFiscalRepositoryUnit.CriarMarco(const AChave: string;
  const AVigenciaProducao, AVigenciaHomologacao: TDate;
  const ARelogio: SmallInt): MarcoFiscalEtd;
begin
  Result := MarcoFiscalEtd.Create(AChave, AVigenciaProducao,
    AVigenciaHomologacao, ARelogio, DateTimeNullable.NullInstance);
end;

procedure TTestMarcoFiscalRepositoryUnit.SemearLinha(const AChave: string;
  const AVigenciaProducao, AVigenciaHomologacao: TDate;
  const ARelogio: SmallInt);
var
  Linha: TLinhaMarcoFiscal;
begin
  Linha := FConnection.LinhaDe(AChave);
  Linha.VigenciaProducao := AVigenciaProducao;
  Linha.VigenciaHomologacao := AVigenciaHomologacao;
  Linha.Relogio := ARelogio;
  Linha.AtualizadoEmNulo := True;
end;

procedure TTestMarcoFiscalRepositoryUnit.DeveInserirMarcoInexistente;
var
  Marco, Carregado: MarcoFiscalEtd;
  Resultado: TResultadoSalvarMarcoFiscal;
  Linha: TLinhaMarcoFiscal;
begin
  Marco := CriarMarco(CHAVE_NFSE, EncodeDate(2026, 12, 7),
    EncodeDate(2026, 11, 28), 10);

  try
    Resultado := FRepositorio.SalvarSeMaisRecente(Marco);
  finally
    Marco.Free;
  end;

  Assert.IsTrue(Resultado.Aplicado);
  Assert.IsTrue(Resultado.RelogioEfetivo = 10);

  Assert.AreEqual(1, FConnection.ComandosContendo('INSERT INTO MARCO_FISCAL'));
  Assert.AreEqual(0, FConnection.ComandosContendo('UPDATE MARCO_FISCAL'));
  Assert.AreEqual(10,
    FConnection.ParametroDe('INSERT INTO MARCO_FISCAL', 'REL_LOGICO').AsInteger);
  Assert.AreEqual(CHAVE_NFSE,
    FConnection.ParametroDe('INSERT INTO MARCO_FISCAL', 'CHAVE').AsString);

  Linha := FConnection.EncontrarLinha(CHAVE_NFSE);
  Assert.IsNotNull(Linha);
  Assert.AreEqual(10, Linha.Relogio);
  Assert.AreEqual(EncodeDate(2026, 12, 7), Linha.VigenciaProducao);
  Assert.AreEqual(EncodeDate(2026, 11, 28), Linha.VigenciaHomologacao);

  Carregado := FRepositorio.ObterPorChave(CHAVE_NFSE);

  try
    Assert.IsTrue(Assigned(Carregado));
    Assert.IsTrue(Carregado.RelogioLogico = 10);
    Assert.AreEqual(EncodeDate(2026, 12, 7), Carregado.VigenciaProducao);
    Assert.AreEqual(EncodeDate(2026, 11, 28), Carregado.VigenciaHomologacao);
    Assert.IsTrue(Carregado.AtualizadoEm.IsNull);
  finally
    Carregado.Free;
  end;
end;

procedure TTestMarcoFiscalRepositoryUnit.DeveAtualizarComRelogioMaiorMesmoComDataMenor;
var
  Marco: MarcoFiscalEtd;
  Resultado: TResultadoSalvarMarcoFiscal;
  Linha: TLinhaMarcoFiscal;
  Sql: string;
begin
  SemearLinha(CHAVE_NFSE, EncodeDate(2026, 12, 7),
    EncodeDate(2026, 11, 28), 10);

  Marco := CriarMarco(CHAVE_NFSE, EncodeDate(2026, 12, 1),
    EncodeDate(2026, 11, 20), 11);

  try
    Resultado := FRepositorio.SalvarSeMaisRecente(Marco);
  finally
    Marco.Free;
  end;

  Assert.IsTrue(Resultado.Aplicado);
  Assert.IsTrue(Resultado.RelogioEfetivo = 11);
  Assert.IsTrue(Resultado.RelogioAnterior = 10);
  Assert.AreEqual(EncodeDate(2026, 12, 7), Resultado.VigenciaProducaoAnterior);
  Assert.AreEqual(EncodeDate(2026, 11, 28), Resultado.VigenciaHomologacaoAnterior);

  Assert.AreEqual(0, FConnection.ComandosContendo('INSERT INTO MARCO_FISCAL'));
  Assert.AreEqual(1, FConnection.ComandosContendo('UPDATE MARCO_FISCAL'));

  Sql := FConnection.ComandoContendo('UPDATE MARCO_FISCAL');
  Assert.IsTrue(Pos('AND REL_LOGICO < :REL_LOGICO_CONDICAO', Sql) > 0);
  Assert.AreEqual(11,
    FConnection.ParametroDe('UPDATE MARCO_FISCAL', 'REL_LOGICO_NOVO').AsInteger);
  Assert.AreEqual(11,
    FConnection.ParametroDe('UPDATE MARCO_FISCAL', 'REL_LOGICO_CONDICAO').AsInteger);

  Linha := FConnection.EncontrarLinha(CHAVE_NFSE);
  Assert.AreEqual(11, Linha.Relogio);
  Assert.AreEqual(EncodeDate(2026, 12, 1), Linha.VigenciaProducao);
  Assert.AreEqual(EncodeDate(2026, 11, 20), Linha.VigenciaHomologacao);
end;

procedure TTestMarcoFiscalRepositoryUnit.DeveIgnorarRelogioIgual;
var
  Marco: MarcoFiscalEtd;
  Resultado: TResultadoSalvarMarcoFiscal;
  Linha: TLinhaMarcoFiscal;
begin
  SemearLinha(CHAVE_NFSE, EncodeDate(2026, 12, 7),
    EncodeDate(2026, 11, 28), 10);

  Marco := CriarMarco(CHAVE_NFSE, EncodeDate(2026, 12, 1),
    EncodeDate(2026, 11, 20), 10);

  try
    Resultado := FRepositorio.SalvarSeMaisRecente(Marco);
  finally
    Marco.Free;
  end;

  Assert.IsFalse(Resultado.Aplicado);
  Assert.IsTrue(Resultado.RelogioEfetivo = 10);
  Assert.AreEqual(MOTIVO_IGNORADO, Resultado.MotivoIgnorado);

  Assert.AreEqual(0, FConnection.ComandosContendo('INSERT INTO MARCO_FISCAL'));
  Assert.AreEqual(0, FConnection.ComandosContendo('UPDATE MARCO_FISCAL'));

  Linha := FConnection.EncontrarLinha(CHAVE_NFSE);
  Assert.AreEqual(10, Linha.Relogio);
  Assert.AreEqual(EncodeDate(2026, 12, 7), Linha.VigenciaProducao);
  Assert.AreEqual(EncodeDate(2026, 11, 28), Linha.VigenciaHomologacao);
end;

procedure TTestMarcoFiscalRepositoryUnit.DeveIgnorarRelogioMenor;
var
  Marco: MarcoFiscalEtd;
  Resultado: TResultadoSalvarMarcoFiscal;
  Linha: TLinhaMarcoFiscal;
begin
  SemearLinha(CHAVE_NFSE, EncodeDate(2026, 12, 7),
    EncodeDate(2026, 11, 28), 10);

  Marco := CriarMarco(CHAVE_NFSE, EncodeDate(2026, 12, 1),
    EncodeDate(2026, 11, 20), 9);

  try
    Resultado := FRepositorio.SalvarSeMaisRecente(Marco);
  finally
    Marco.Free;
  end;

  Assert.IsFalse(Resultado.Aplicado);
  Assert.IsTrue(Resultado.RelogioEfetivo = 10);
  Assert.AreEqual(MOTIVO_IGNORADO, Resultado.MotivoIgnorado);

  Assert.AreEqual(0, FConnection.ComandosContendo('INSERT INTO MARCO_FISCAL'));
  Assert.AreEqual(0, FConnection.ComandosContendo('UPDATE MARCO_FISCAL'));

  Linha := FConnection.EncontrarLinha(CHAVE_NFSE);
  Assert.AreEqual(10, Linha.Relogio);
  Assert.AreEqual(EncodeDate(2026, 12, 7), Linha.VigenciaProducao);
  Assert.AreEqual(EncodeDate(2026, 11, 28), Linha.VigenciaHomologacao);
end;

procedure TTestMarcoFiscalRepositoryUnit.DeveSerIdempotenteAoReaplicarOMesmoMarco;
var
  Marco: MarcoFiscalEtd;
  Primeiro, Segundo: TResultadoSalvarMarcoFiscal;
begin
  Marco := CriarMarco(CHAVE_NFSE, EncodeDate(2026, 12, 7),
    EncodeDate(2026, 11, 28), 10);

  try
    Primeiro := FRepositorio.SalvarSeMaisRecente(Marco);
    Segundo := FRepositorio.SalvarSeMaisRecente(Marco);
  finally
    Marco.Free;
  end;

  Assert.IsTrue(Primeiro.Aplicado);
  Assert.IsFalse(Segundo.Aplicado);

  Assert.AreEqual(1, FConnection.Linhas.Count);
  Assert.AreEqual(1, FConnection.ComandosContendo('INSERT INTO MARCO_FISCAL'));
  Assert.AreEqual(0, FConnection.ComandosContendo('UPDATE MARCO_FISCAL'));
  Assert.AreEqual(10, FConnection.EncontrarLinha(CHAVE_NFSE).Relogio);
end;

procedure TTestMarcoFiscalRepositoryUnit.NaoDeveExcluirLinhaAusenteDoLote;
var
  Marco: MarcoFiscalEtd;
  Indice: Integer;
  Sql: string;
begin
  Marco := CriarMarco(CHAVE_NFSE, EncodeDate(2026, 12, 7),
    EncodeDate(2026, 11, 28), 10);

  try
    Assert.IsTrue(FRepositorio.SalvarSeMaisRecente(Marco).Aplicado);
  finally
    Marco.Free;
  end;

  Marco := CriarMarco(CHAVE_OUTRA, EncodeDate(2026, 12, 7),
    EncodeDate(2026, 11, 28), 20);

  try
    Assert.IsTrue(FRepositorio.SalvarSeMaisRecente(Marco).Aplicado);
  finally
    Marco.Free;
  end;

  Assert.AreEqual(2, FConnection.Linhas.Count);
  Assert.AreEqual(10, FConnection.EncontrarLinha(CHAVE_NFSE).Relogio);
  Assert.AreEqual(20, FConnection.EncontrarLinha(CHAVE_OUTRA).Relogio);

  Assert.IsTrue(FConnection.Comandos.Count > 0);

  for Indice := 0 to FConnection.Comandos.Count - 1 do
  begin
    Sql := FConnection.Comandos[Indice].Sql;

    Assert.AreEqual(0, Pos('DELETE', Sql),
      'Gravacao nao deve excluir marcos: ' + Sql);
  end;
end;

procedure TTestMarcoFiscalRepositoryUnit.DeveAceitarRelogioNoTeto;
var
  Marco, Carregado: MarcoFiscalEtd;
  Resultado: TResultadoSalvarMarcoFiscal;
begin
  Marco := CriarMarco(CHAVE_NFSE, EncodeDate(2026, 12, 7),
    EncodeDate(2026, 11, 28), 32767);

  try
    Resultado := FRepositorio.SalvarSeMaisRecente(Marco);
  finally
    Marco.Free;
  end;

  Assert.IsTrue(Resultado.Aplicado);
  Assert.IsTrue(Resultado.RelogioEfetivo = 32767);
  Assert.AreEqual(32767, FConnection.EncontrarLinha(CHAVE_NFSE).Relogio);

  Carregado := FRepositorio.ObterPorChave(CHAVE_NFSE);

  try
    Assert.IsTrue(Assigned(Carregado));
    Assert.IsTrue(Carregado.RelogioLogico = 32767);
  finally
    Carregado.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestMarcoFiscalRepositoryUnit);

end.
