// Delphi Rio
unit MarcoFiscalApiReaderUnit;

interface

uses
  System.SysUtils,
  IHttpJsonClientUnit,
  IMarcoFiscalApiReaderUnit,
  MarcoFiscalEtdUnit,
  MarcoFiscalTypesUnit;

type
  MarcoFiscalApiReader = class(TInterfacedObject, IMarcoFiscalApiReader)
  private
    FHttp: IHttpJsonClient;
    FBaseUrl: string;
    FToken: string;
    FDatabase: string;

    function RemoverBarraFinal(const AUrl: string): string;
    procedure ValidarConfiguracao;
    procedure ValidarOrigem(const AUrl: string);
    function MontarUrlInicial(const ACursor: RelogioLogico): string;
    procedure LerPagina(const AUrl: string; const ADestino: MarcosFiscaisEtd;
      out ANextUrl: string);
  public
    constructor Create(const AHttp: IHttpJsonClient);

    procedure Configurar(const ABaseUrl, AToken, ADatabase: string);
    function ObterMarcosFiscais(
      const AUltimoRelogioLogico: RelogioLogico): MarcosFiscaisEtd;
  end;

  // REST.Json localiza o DTO pelo nome RTTI: a classe precisa ser declarada na interface.
  TMarcoFiscalApiRow = class
  private
    Fchave: string;
    Fvigencia_producao: string;
    Fvigencia_homologacao: string;
    Frelogio_logico: Integer;
    Fatualizado_em: string;
  public
    property chave: string read Fchave write Fchave;
    property vigencia_producao: string read Fvigencia_producao write Fvigencia_producao;
    property vigencia_homologacao: string read Fvigencia_homologacao write Fvigencia_homologacao;
    property relogio_logico: Integer read Frelogio_logico write Frelogio_logico;
    property atualizado_em: string read Fatualizado_em write Fatualizado_em;
  end;

  TMarcoFiscalApiEnvelope = class
  private
    Fok: Boolean;
    Ftruncated: Boolean;
    Fnext_url: string;
    Frows: TArray<TMarcoFiscalApiRow>;
  public
    destructor Destroy; override;

    property ok: Boolean read Fok write Fok;
    property truncated: Boolean read Ftruncated write Ftruncated;
    property next_url: string read Fnext_url write Fnext_url;
    property rows: TArray<TMarcoFiscalApiRow> read Frows write Frows;
  end;

implementation

uses
  System.JSON,
  System.Net.URLClient,
  REST.Json,
  DateAndTimeNullableUnit,
  DateTimeServiceUnit,
  MarcoFiscalConstantsUnit;

function PortaEfetiva(const AUri: TURI): Integer;
begin
  Result := AUri.Port;

  if Result > 0 then
    Exit;

  if SameText(AUri.Scheme, 'https') then
    Result := 443
  else if SameText(AUri.Scheme, 'http') then
    Result := 80;
end;

function OrigemDiferente(const AUrlBase, AUrl: string): Boolean;
var
  BaseUri, Uri: TURI;
begin
  try
    BaseUri := TURI.Create(AUrlBase);
    Uri := TURI.Create(AUrl);
  except
    on E: Exception do
      raise Exception.Create('URL invalida na API de marcos fiscais: ' + E.Message);
  end;

  if not SameText(BaseUri.Scheme, 'https') then
    raise Exception.Create('URL base da API de marcos fiscais deve ser https.');

  Result := (not SameText(Uri.Scheme, 'https'))
    or (Uri.Host = '')
    or (not SameText(Uri.Host, BaseUri.Host))
    or (PortaEfetiva(Uri) <> PortaEfetiva(BaseUri));
end;

{ TMarcoFiscalApiEnvelope }

destructor TMarcoFiscalApiEnvelope.Destroy;
var
  I: Integer;
begin
  for I := Low(Frows) to High(Frows) do
    FreeAndNil(Frows[I]);

  SetLength(Frows, 0);

  inherited;
end;

function CriarEnvelope(const AConteudo: string): TMarcoFiscalApiEnvelope;
var
  Valor: TJSONValue;
  Linhas: TJSONValue;
begin
  Valor := TJSONObject.ParseJSONValue(AConteudo);

  try
    if (Valor = nil) or (not (Valor is TJSONObject)) then
      raise Exception.Create('Resposta invalida da API de marcos fiscais: JSON objeto esperado.');

    Linhas := TJSONObject(Valor).GetValue('rows');

    if (Linhas = nil) or (not (Linhas is TJSONArray)) then
      raise Exception.Create('Envelope da API de marcos fiscais sem "rows" em formato de array.');

    try
      Result := TJson.JsonToObject<TMarcoFiscalApiEnvelope>(TJSONObject(Valor));
    except
      on E: Exception do
        raise Exception.Create(
          'Resposta da API de marcos fiscais invalida: ' + E.ClassName + '.');
    end;
  finally
    Valor.Free;
  end;
end;

procedure ValidarEnvelope(const AEnvelope: TMarcoFiscalApiEnvelope);
begin
  if not AEnvelope.ok then
    raise Exception.Create('API de marcos fiscais retornou "ok" falso; leitura abortada.');

  if AEnvelope.truncated then
    raise Exception.Create(
      'API de marcos fiscais retornou "truncated=true"; leitura abortada sem lista parcial.');
end;

function LerChave(const ARow: TMarcoFiscalApiRow; const AIndice: Integer): string;
begin
  Result := Trim(ARow.chave);

  if Result = '' then
    raise Exception.CreateFmt(
      'Linha %d da API de marcos fiscais com "chave" vazia.', [AIndice]);
end;

function LerDataObrigatoria(const AValor, ACampo: string;
  const AIndice: Integer): TDate;
var
  Texto: string;
begin
  Texto := Trim(AValor);

  if not DateService.IsISODate(Texto) or not DateService.TryISOToDate(Texto, Result) then
    raise Exception.CreateFmt(
      'Linha %d da API de marcos fiscais com "%s" invalida: %s.',
      [AIndice, ACampo, Texto]);
end;

function LerRelogioLogico(const AValor: Integer; const AIndice: Integer): SmallInt;
begin
  if (AValor < MARCO_FISCAL_RELOGIO_INICIAL) or (AValor > MARCO_FISCAL_RELOGIO_MAX) then
    raise Exception.CreateFmt(
      'Linha %d da API de marcos fiscais com "relogio_logico" fora da faixa %d..%d: %d.',
      [AIndice, MARCO_FISCAL_RELOGIO_INICIAL, MARCO_FISCAL_RELOGIO_MAX, AValor]);

  Result := SmallInt(AValor);
end;

function LerAtualizadoEm(const AValor: string;
  const AIndice: Integer): DateTimeNullable;
var
  Texto: string;
  Data: TDateTime;
  DataIso: TDate;
  Valido: Boolean;
begin
  Texto := Trim(AValor);

  if Texto = '' then
    Exit(DateTimeNullable.NullInstance);

  if DateService.IsISODate(Texto) then
  begin
    Valido := DateService.TryISOToDate(Texto, DataIso);

    if Valido then
      Data := DataIso;
  end
  else if DateService.IsISODateTime(Texto) then
    Valido := DateService.TryISOToDateTime(Texto, Data)
  else
    Valido := False;

  if not Valido then
    raise Exception.CreateFmt(
      'Linha %d da API de marcos fiscais com "atualizado_em" invalido: %s.',
      [AIndice, Texto]);

  Result := DateTimeNullable.Create(Data);
end;

procedure LerLinhas(const ARows: TArray<TMarcoFiscalApiRow>;
  const ADestino: MarcosFiscaisEtd);
var
  I: Integer;
  Linha: TMarcoFiscalApiRow;
begin
  for I := 0 to Length(ARows) - 1 do
  begin
    Linha := ARows[I];

    if Linha = nil then
      raise Exception.CreateFmt(
        'Linha %d da API de marcos fiscais nao e um objeto JSON.', [I]);

    ADestino.Add(MarcoFiscalEtd.Create(
      LerChave(Linha, I),
      LerDataObrigatoria(Linha.vigencia_producao, 'vigencia_producao', I),
      LerDataObrigatoria(Linha.vigencia_homologacao, 'vigencia_homologacao', I),
      LerRelogioLogico(Linha.relogio_logico, I),
      LerAtualizadoEm(Linha.atualizado_em, I)
    ));
  end;
end;

{ MarcoFiscalApiReader }

constructor MarcoFiscalApiReader.Create(const AHttp: IHttpJsonClient);
begin
  inherited Create;
  FHttp := AHttp;
end;

procedure MarcoFiscalApiReader.Configurar(
  const ABaseUrl, AToken, ADatabase: string);
begin
  FBaseUrl := RemoverBarraFinal(Trim(ABaseUrl));
  FToken := AToken;
  FDatabase := Trim(ADatabase);
end;

function MarcoFiscalApiReader.RemoverBarraFinal(const AUrl: string): string;
begin
  Result := AUrl;

  while (Result <> '') and (Result[Length(Result)] = '/') do
    Delete(Result, Length(Result), 1);
end;

procedure MarcoFiscalApiReader.ValidarConfiguracao;
begin
  if FBaseUrl = '' then
    raise Exception.Create('URL da API de marcos fiscais nao configurada.');
  if FDatabase = '' then
    raise Exception.Create('Banco da API de marcos fiscais nao configurado.');
  if Trim(FToken) = '' then
    raise Exception.Create('Token da API de marcos fiscais nao configurado.');
end;

procedure MarcoFiscalApiReader.ValidarOrigem(const AUrl: string);
begin
  if OrigemDiferente(FBaseUrl, AUrl) then
    raise Exception.Create('URL da API de marcos fiscais fora da origem configurada: ' + AUrl);
end;

function MarcoFiscalApiReader.MontarUrlInicial(
  const ACursor: RelogioLogico): string;
begin
  Result := Format(
    '%s/%s/%s.json?relogio_logico__gt=%d&_sort=relogio_logico&_size=%d&_shape=objects',
    [FBaseUrl, FDatabase, MARCO_FISCAL_API_TABLE, Integer(ACursor.Valor),
     MARCO_FISCAL_TAMANHO_PAGINA]
  );
end;

procedure MarcoFiscalApiReader.LerPagina(const AUrl: string;
  const ADestino: MarcosFiscaisEtd; out ANextUrl: string);
var
  Resposta: THttpJsonResult;
  Envelope: TMarcoFiscalApiEnvelope;
begin
  Resposta := FHttp.Get(AUrl, FToken);

  if not Resposta.Success then
    raise Exception.Create(Format(
      'Falha ao ler a API de marcos fiscais (status=%d): %s',
      [Resposta.StatusCode, Resposta.ErrorMessage]
    ));

  Envelope := CriarEnvelope(Resposta.Content);

  try
    ValidarEnvelope(Envelope);
    LerLinhas(Envelope.rows, ADestino);
    ANextUrl := Trim(Envelope.next_url);
  finally
    Envelope.Free;
  end;
end;

function MarcoFiscalApiReader.ObterMarcosFiscais(
  const AUltimoRelogioLogico: RelogioLogico): MarcosFiscaisEtd;
var
  Url, NextUrl: string;
begin
  Result := nil;
  ValidarConfiguracao;
  Result := MarcosFiscaisEtd.Create;

  try
    Url := MontarUrlInicial(AUltimoRelogioLogico);

    while True do
    begin
      ValidarOrigem(Url);
      LerPagina(Url, Result, NextUrl);

      if NextUrl = '' then
        Break;

      Url := NextUrl;
    end;
  except
    Result.Free;
    raise;
  end;
end;

end.
