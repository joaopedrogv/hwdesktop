unit SincronizacaoRotinaRepositoryUnit;

interface

uses
  IDataBaseConnectionUnit,
  ISincronizacaoEstadoRepositoryUnit,
  ISincronizacaoLockServiceUnit,
  SincronizacaoTypesUnit;

type
  SincronizacaoRotinaRepository = class(TInterfacedObject,
    ISincronizacaoLockService, ISincronizacaoEstadoRepository)
  private
    FConnection: IDataBaseConnection;

    function LerPosseComBloqueio(const AChave: string;
      const AEmpresaId: Integer; out AToken: string;
      out AExpiraEm: TDateTime): Boolean;
  public
    constructor Create(const AConnection: IDataBaseConnection);

    function TryAcquire(const AChave: string; const AEmpresaId: Integer;
      const AAgora: TDateTime; const ATTLMinutos: Integer;
      out ALease: SincronizacaoLease): Boolean;
    procedure Release(const AChave: string; const AEmpresaId: Integer;
      const ALease: SincronizacaoLease; const AAgora: TDateTime);

    function ObterEstado(const AChave: string;
      const AEmpresaId: Integer): TSincronizacaoEstado;
    function GravarSucesso(const AChave: string; const AEmpresaId: Integer;
      const ALease: SincronizacaoLease; const ACursor: SmallInt;
      const AAgora: TDateTime; const AAgoraConfirmacao: TDateTime;
      const AResultado: string): Boolean;
    function GravarFalhaSeDono(const AChave: string; const AEmpresaId: Integer;
      const ALease: SincronizacaoLease;
      const AAgoraTentativa: TDateTime;
      const AAgoraConfirmacao: TDateTime;
      const AResultado: string): Boolean;
  end;

implementation

uses
  SysUtils,
  DateUtils,
  ParameterValueUnit,
  QueryResultUnit,
  GuidServiceUnit;

const
  SQL_SELECT_POSSE =
    'SELECT TOKEN, LEASE_EXPIRA_EM FROM SINCRONIZACAO_ROTINA ' +
    'WHERE CHAVE = :CHAVE AND COD_EMPRESA = :EMPRESA WITH LOCK';

  SQL_SELECT_ESTADO =
    'SELECT CURSOR_API, ULTIMA_SINCRONIZACAO, ULTIMA_TENTATIVA, RESULTADO ' +
    'FROM SINCRONIZACAO_ROTINA ' +
    'WHERE CHAVE = :CHAVE AND COD_EMPRESA = :EMPRESA';

  SQL_INSERCAO =
    'INSERT INTO SINCRONIZACAO_ROTINA ' +
    '(CHAVE, COD_EMPRESA, CURSOR_API, TOKEN, LEASE_EXPIRA_EM, ATUALIZADO_EM) ' +
    'VALUES (:CHAVE, :EMPRESA, 0, :TOKEN, :EXPIRA, :AGORA)';

  SQL_AQUISICAO =
    'UPDATE SINCRONIZACAO_ROTINA ' +
    'SET TOKEN = :TOKEN, LEASE_EXPIRA_EM = :EXPIRA, ATUALIZADO_EM = :AGORA ' +
    'WHERE CHAVE = :CHAVE AND COD_EMPRESA = :EMPRESA';

  SQL_SUCESSO =
    'UPDATE SINCRONIZACAO_ROTINA ' +
    'SET CURSOR_API = :CURSOR_API, ULTIMA_SINCRONIZACAO = :AGORA, ' +
    '    ULTIMA_TENTATIVA = :AGORA, RESULTADO = :RESULTADO, ' +
    '    ATUALIZADO_EM = :AGORA ' +
    'WHERE CHAVE = :CHAVE AND COD_EMPRESA = :EMPRESA';

  SQL_FALHA =
    'UPDATE SINCRONIZACAO_ROTINA ' +
    'SET ULTIMA_TENTATIVA = :AGORA, RESULTADO = :RESULTADO, ' +
    '    ATUALIZADO_EM = :AGORA_CONFIRMACAO ' +
    'WHERE CHAVE = :CHAVE AND COD_EMPRESA = :EMPRESA';

  SQL_LIBERACAO =
    'UPDATE SINCRONIZACAO_ROTINA ' +
    'SET LEASE_EXPIRA_EM = :AGORA ' +
    'WHERE CHAVE = :CHAVE AND COD_EMPRESA = :EMPRESA AND TOKEN = :TOKEN';

function ParametrosChave(const AChave: string;
  const AEmpresaId: Integer): ParametersValues;
begin
  Result := ParametersBuilder.Create(2)
    .ByName('CHAVE', AChave)
    .ByName('EMPRESA', AEmpresaId)
    .Build();
end;

{ SincronizacaoRotinaRepository }

constructor SincronizacaoRotinaRepository.Create(
  const AConnection: IDataBaseConnection);
begin
  inherited Create;
  FConnection := AConnection;
end;

function SincronizacaoRotinaRepository.LerPosseComBloqueio(
  const AChave: string; const AEmpresaId: Integer; out AToken: string;
  out AExpiraEm: TDateTime): Boolean;
var
  Consulta: QueryResult;
begin
  AToken := '';
  AExpiraEm := 0;

  Consulta := FConnection.CreateQuery(SQL_SELECT_POSSE,
    ParametrosChave(AChave, AEmpresaId));
  try
    Result := not Consulta.IsEmpty;

    if not Result then
      Exit;

    if not Consulta.FieldIsNull('TOKEN') then
      AToken := Consulta.FieldAsString('TOKEN');

    if not Consulta.FieldIsNull('LEASE_EXPIRA_EM') then
      AExpiraEm := Consulta.FieldAsDateTime('LEASE_EXPIRA_EM');
  finally
    Consulta.Free;
  end;
end;

function SincronizacaoRotinaRepository.TryAcquire(const AChave: string;
  const AEmpresaId: Integer; const AAgora: TDateTime;
  const ATTLMinutos: Integer; out ALease: SincronizacaoLease): Boolean;
var
  Existe: Boolean;
  TokenAtual, Token: string;
  ExpiraEmAtual, ExpiraEm: TDateTime;
begin
  ALease := SincronizacaoLease.NullInstance;
  Result := False;

  Existe := LerPosseComBloqueio(AChave, AEmpresaId, TokenAtual, ExpiraEmAtual);

  if Existe and (ExpiraEmAtual > AAgora) then
    Exit;

  Token := GuidService.New();
  ExpiraEm := IncMinute(AAgora, ATTLMinutos);

  if Existe then
    FConnection.ExecuteCommand(
      SQL_AQUISICAO,
      ParametersBuilder.Create(5)
        .ByName('TOKEN', Token)
        .ByName('EXPIRA', ExpiraEm)
        .ByName('AGORA', AAgora)
        .ByName('CHAVE', AChave)
        .ByName('EMPRESA', AEmpresaId)
        .Build()
    )
  else
  begin
    try
      FConnection.ExecuteCommand(
        SQL_INSERCAO,
        ParametersBuilder.Create(5)
          .ByName('CHAVE', AChave)
          .ByName('EMPRESA', AEmpresaId)
          .ByName('TOKEN', Token)
          .ByName('EXPIRA', ExpiraEm)
          .ByName('AGORA', AAgora)
          .Build()
      );
    except
      ALease := SincronizacaoLease.NullInstance;
      Exit;
    end;
  end;

  if not LerPosseComBloqueio(AChave, AEmpresaId, TokenAtual, ExpiraEmAtual) then
    Exit;

  if (TokenAtual <> Token) or (ExpiraEmAtual <= AAgora) then
    Exit;

  ALease := SincronizacaoLease.Create(Token, ExpiraEm);
  Result := True;
end;

procedure SincronizacaoRotinaRepository.Release(const AChave: string;
  const AEmpresaId: Integer; const ALease: SincronizacaoLease;
  const AAgora: TDateTime);
begin
  if ALease.IsNull then
    Exit;

  FConnection.ExecuteCommand(
    SQL_LIBERACAO,
    ParametersBuilder.Create(4)
      .ByName('AGORA', AAgora)
      .ByName('CHAVE', AChave)
      .ByName('EMPRESA', AEmpresaId)
      .ByName('TOKEN', ALease.Token)
      .Build()
  );
end;

function SincronizacaoRotinaRepository.ObterEstado(const AChave: string;
  const AEmpresaId: Integer): TSincronizacaoEstado;
var
  Consulta: QueryResult;
  UltimaSincronizacao, UltimaTentativa: TDateTime;
begin
  Result := TSincronizacaoEstado.Vazio;

  Consulta := FConnection.CreateQuery(SQL_SELECT_ESTADO,
    ParametrosChave(AChave, AEmpresaId));
  try
    if Consulta.IsEmpty then
      Exit;

    if Consulta.FieldIsNull('ULTIMA_SINCRONIZACAO') then
      UltimaSincronizacao := 0
    else
      UltimaSincronizacao := Consulta.FieldAsDateTime('ULTIMA_SINCRONIZACAO');

    if Consulta.FieldIsNull('ULTIMA_TENTATIVA') then
      UltimaTentativa := 0
    else
      UltimaTentativa := Consulta.FieldAsDateTime('ULTIMA_TENTATIVA');

    Result := TSincronizacaoEstado.Create(
      SmallInt(Consulta.FieldAsInteger('CURSOR_API')),
      UltimaSincronizacao,
      UltimaTentativa,
      Consulta.FieldAsString('RESULTADO', False)
    );
  finally
    Consulta.Free;
  end;
end;

function SincronizacaoRotinaRepository.GravarSucesso(const AChave: string;
  const AEmpresaId: Integer; const ALease: SincronizacaoLease;
  const ACursor: SmallInt; const AAgora: TDateTime;
  const AAgoraConfirmacao: TDateTime; const AResultado: string): Boolean;
var
  TokenAtual: string;
  ExpiraEmAtual: TDateTime;
begin
  Result := False;

  if ALease.IsNull then
    Exit;

  if not LerPosseComBloqueio(AChave, AEmpresaId, TokenAtual, ExpiraEmAtual) then
    Exit;

  if (TokenAtual <> ALease.Token) or (ExpiraEmAtual <= AAgoraConfirmacao) then
    Exit;

  FConnection.ExecuteCommand(
    SQL_SUCESSO,
    ParametersBuilder.Create(5)
      .ByName('CURSOR_API', Integer(ACursor))
      .ByName('AGORA', AAgora)
      .ByName('RESULTADO', AResultado)
      .ByName('CHAVE', AChave)
      .ByName('EMPRESA', AEmpresaId)
      .Build()
  );

  Result := True;
end;

function SincronizacaoRotinaRepository.GravarFalhaSeDono(
  const AChave: string; const AEmpresaId: Integer;
  const ALease: SincronizacaoLease; const AAgoraTentativa: TDateTime;
  const AAgoraConfirmacao: TDateTime; const AResultado: string): Boolean;
var
  TokenAtual: string;
  ExpiraEmAtual: TDateTime;
begin
  Result := False;

  if ALease.IsNull then
    Exit;

  if not LerPosseComBloqueio(AChave, AEmpresaId, TokenAtual, ExpiraEmAtual) then
    Exit;

  if (TokenAtual <> ALease.Token) or (ExpiraEmAtual <= AAgoraConfirmacao) then
    Exit;

  FConnection.ExecuteCommand(
    SQL_FALHA,
    ParametersBuilder.Create(5)
      .ByName('AGORA', AAgoraTentativa)
      .ByName('RESULTADO', AResultado)
      .ByName('AGORA_CONFIRMACAO', AAgoraConfirmacao)
      .ByName('CHAVE', AChave)
      .ByName('EMPRESA', AEmpresaId)
      .Build()
  );

  Result := True;
end;

end.
