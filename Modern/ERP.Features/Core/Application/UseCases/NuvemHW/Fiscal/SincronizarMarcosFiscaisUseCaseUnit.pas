unit SincronizarMarcosFiscaisUseCaseUnit;

interface

uses
  IDataBaseConnectionUnit,
  IConfiguracoesRepositoryUnit,
  IErrorLoggerUnit,
  IMarcoFiscalApiReaderUnit,
  IMarcoFiscalRepositoryUnit,
  ISincronizacaoEstadoRepositoryUnit,
  ISincronizacaoUnit,
  ITokenDecryptorUnit,
  MarcoFiscalEtdUnit,
  SincronizacaoTypesUnit;

type
  SincronizarMarcosFiscaisUseCase = class(TInterfacedObject, ISincronizacao)
  private
    FConnection: IDataBaseConnection;
    FConfigRepo: IConfiguracoesRepository;
    FReader: IMarcoFiscalApiReader;
    FRepository: IMarcoFiscalRepository;
    FEstado: ISincronizacaoEstadoRepository;
    FTokenDecryptor: ITokenDecryptor;
    FLogger: IErrorLogger;

    function LerValorString(const AChave: string): string;
    procedure ValidarLinhas(const AMarcos: MarcosFiscaisEtd;
      const ACursor: SmallInt);
    function AplicarSemNovidades(const AContexto: IContextoSincronizacao;
      const ACursor: SmallInt): TResultadoSincronizacao;
    function Aplicar(const AContexto: IContextoSincronizacao;
      const AMarcos: MarcosFiscaisEtd;
      const ACursor: SmallInt): TResultadoSincronizacao;
  public
    constructor Create(
      AConnection: IDataBaseConnection;
      AConfigRepo: IConfiguracoesRepository;
      AReader: IMarcoFiscalApiReader;
      ARepository: IMarcoFiscalRepository;
      AEstado: ISincronizacaoEstadoRepository;
      ATokenDecryptor: ITokenDecryptor;
      ALogger: IErrorLogger);

    function Executar(const AContexto: IContextoSincronizacao):
      TResultadoSincronizacao;
  end;

implementation

uses
  SysUtils,
  Classes,
  ConfiguracaoEtdUnit,
  ConfiguracaoRtcUnit,
  ITransactionUnit,
  MarcoFiscalConstantsUnit,
  MarcoFiscalTypesUnit,
  StringNullableUnit,
  StringServiceUnit;

{ SincronizarMarcosFiscaisUseCase }

constructor SincronizarMarcosFiscaisUseCase.Create(
  AConnection: IDataBaseConnection;
  AConfigRepo: IConfiguracoesRepository;
  AReader: IMarcoFiscalApiReader;
  ARepository: IMarcoFiscalRepository;
  AEstado: ISincronizacaoEstadoRepository;
  ATokenDecryptor: ITokenDecryptor;
  ALogger: IErrorLogger);
begin
  inherited Create;
  FConnection := AConnection;
  FConfigRepo := AConfigRepo;
  FReader := AReader;
  FRepository := ARepository;
  FEstado := AEstado;
  FTokenDecryptor := ATokenDecryptor;
  FLogger := ALogger;
end;

function SincronizarMarcosFiscaisUseCase.LerValorString(
  const AChave: string): string;
var
  Config: ConfiguracaoEtd;
begin
  Result := '';

  Config := FConfigRepo.GetByKey(AChave, MARCO_FISCAL_EMPRESA_ID);
  try
    if Assigned(Config) then
      Result := Trim(Config.ValorString.ToText(''));
  finally
    Config.Free;
  end;
end;

procedure SincronizarMarcosFiscaisUseCase.ValidarLinhas(
  const AMarcos: MarcosFiscaisEtd; const ACursor: SmallInt);
var
  Chaves: TStringList;
  I: Integer;
  Linha: MarcoFiscalEtd;
  Chave: string;
begin
  if (ACursor < MARCO_FISCAL_RELOGIO_MIN)
    or (ACursor > MARCO_FISCAL_RELOGIO_MAX) then
    raise ESincronizacaoEstadoInvalido.Create(
      Format('Cursor da API de marcos fiscais fora da faixa %d..%d: %d',
        [MARCO_FISCAL_RELOGIO_MIN, MARCO_FISCAL_RELOGIO_MAX, ACursor]));

  if not Assigned(AMarcos) then
    Exit;

  Chaves := TStringList.Create;
  try
    Chaves.CaseSensitive := True;

    for I := 0 to AMarcos.Count - 1 do
    begin
      if not (AMarcos.Items[I] is MarcoFiscalEtd) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Linha %d da resposta de marcos fiscais e invalida.', [I]));

      Linha := MarcoFiscalEtd(AMarcos.Items[I]);
      Chave := Trim(Linha.Chave);

      if Chave = '' then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Linha %d da resposta de marcos fiscais sem chave.', [I]));

      if Length(Chave) > 100 then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Chave de marco fiscal excede 100 caracteres: %s.', [Chave]));

      if (Linha.VigenciaProducao <= 0) or (Linha.VigenciaHomologacao <= 0) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Marco fiscal %s sem as duas datas de vigencia.', [Chave]));

      if (Linha.RelogioLogico < MARCO_FISCAL_RELOGIO_INICIAL)
        or (Linha.RelogioLogico > MARCO_FISCAL_RELOGIO_MAX) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Marco fiscal %s com relogio logico fora da faixa %d..%d: %d',
            [Chave, MARCO_FISCAL_RELOGIO_INICIAL, MARCO_FISCAL_RELOGIO_MAX,
             Linha.RelogioLogico]));

      if Chaves.IndexOf(Chave) >= 0 then
        raise ESincronizacaoEstadoInvalido.Create(
          'Chave de marco fiscal duplicada na resposta: ' + Chave + '.');

      Chaves.Add(Chave);
    end;
  finally
    Chaves.Free;
  end;
end;

function SincronizarMarcosFiscaisUseCase.AplicarSemNovidades(
  const AContexto: IContextoSincronizacao;
  const ACursor: SmallInt): TResultadoSincronizacao;
var
  Transaction: ITransaction;
begin
  Transaction := FConnection.BeginTransaction;
  try
    try
      if not FEstado.GravarSucesso(
        AContexto.ChaveEstado,
        AContexto.EmpresaId,
        AContexto.Lease,
        ACursor,
        AContexto.Agora,
        Now,
        TipoResultadoSincronizacaoToString(trsSemNovidades)
      ) then
        raise ESincronizacaoLeasePerdido.Create(
          'Lease da sincronizacao perdido antes da gravacao.');

      Transaction.Commit;

      Result := TResultadoSincronizacao.SemNovidades(ACursor, AContexto.Agora);
    except
      Transaction.Rollback;
      raise;
    end;
  finally
    Transaction.FreeTransaction;
  end;
end;

function SincronizarMarcosFiscaisUseCase.Aplicar(
  const AContexto: IContextoSincronizacao;
  const AMarcos: MarcosFiscaisEtd;
  const ACursor: SmallInt): TResultadoSincronizacao;
var
  Transaction: ITransaction;
  I, Aplicados: Integer;
  CursorRecebido, NovoCursor: SmallInt;
  Linha: MarcoFiscalEtd;
  ResultadoSalvar: TResultadoSalvarMarcoFiscal;
begin
  Transaction := FConnection.BeginTransaction;
  try
    try
      Aplicados := 0;
      CursorRecebido := ACursor;

      for I := 0 to AMarcos.Count - 1 do
      begin
        Linha := MarcoFiscalEtd(AMarcos.Items[I]);
        ResultadoSalvar := FRepository.SalvarSeMaisRecente(Linha);

        if ResultadoSalvar.Aplicado then
          Inc(Aplicados);

        if Linha.RelogioLogico > CursorRecebido then
          CursorRecebido := Linha.RelogioLogico;
      end;

      NovoCursor := ACursor;
      if CursorRecebido > NovoCursor then
        NovoCursor := CursorRecebido;

      if (NovoCursor < MARCO_FISCAL_RELOGIO_MIN)
        or (NovoCursor > MARCO_FISCAL_RELOGIO_MAX) then
        raise ESincronizacaoEstadoInvalido.Create(
          Format('Cursor da API de marcos fiscais fora da faixa %d..%d: %d',
            [MARCO_FISCAL_RELOGIO_MIN, MARCO_FISCAL_RELOGIO_MAX, NovoCursor]));

      if not FEstado.GravarSucesso(
        AContexto.ChaveEstado,
        AContexto.EmpresaId,
        AContexto.Lease,
        NovoCursor,
        AContexto.Agora,
        Now,
        TipoResultadoSincronizacaoToString(trsSincronizado)
      ) then
        raise ESincronizacaoLeasePerdido.Create(
          'Lease da sincronizacao perdido antes da gravacao.');

      Transaction.Commit;

      Result := TResultadoSincronizacao.Sincronizado(
        Aplicados, NovoCursor, AContexto.Agora);
    except
      Transaction.Rollback;
      raise;
    end;
  finally
    Transaction.FreeTransaction;
  end;
end;

function SincronizarMarcosFiscaisUseCase.Executar(
  const AContexto: IContextoSincronizacao): TResultadoSincronizacao;
var
  Url, Token: string;
  Cursor: SmallInt;
  Marcos: MarcosFiscaisEtd;
  Estado: TSincronizacaoEstado;
begin
  Marcos := nil;

  try
    try
      if not Assigned(AContexto) then
        raise ESincronizacaoEstadoInvalido.Create(
          'Contexto de sincronizacao ausente.');

      Url := StringService.Default(
        LerValorString(RTC_API_URL_KEY), RTC_API_URL_DEFAULT);
      Token := LerValorString(RTC_API_TOKEN_KEY);

      if (Url = '') or (Token = '') then
        raise ESincronizacaoEstadoInvalido.Create(
          'Configuracao da API de marcos fiscais ausente (rtc_api_url/rtc_api_token).');

      Estado := FEstado.ObterEstado(AContexto.ChaveEstado, AContexto.EmpresaId);
      Cursor := Estado.Cursor;

      FReader.Configurar(
        Url,
        FTokenDecryptor.Decrypt(Token),
        MARCO_FISCAL_API_DATABASE
      );

      Marcos := FReader.ObterMarcosFiscais(RelogioLogico.Create(Cursor));

      if not Assigned(Marcos) then
        Marcos := MarcosFiscaisEtd.Create;

      ValidarLinhas(Marcos, Cursor);

      if Marcos.Count = 0 then
        Result := AplicarSemNovidades(AContexto, Cursor)
      else
        Result := Aplicar(AContexto, Marcos, Cursor);
    except
      on E: Exception do
      begin
        if Assigned(FLogger) then
          FLogger.LogError(Format('marco fiscal: falha na sincronizacao: %s',
            [E.Message]));

        Result := TResultadoSincronizacao.Falha(
          'Falha na sincronizacao: ' + E.Message);
      end;
    end;
  finally
    Marcos.Free;
  end;
end;

end.
