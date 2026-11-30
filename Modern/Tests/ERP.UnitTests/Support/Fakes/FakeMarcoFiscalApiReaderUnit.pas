unit FakeMarcoFiscalApiReaderUnit;

interface

uses
  DateAndTimeNullableUnit,
  IMarcoFiscalApiReaderUnit,
  MarcoFiscalEtdUnit,
  MarcoFiscalTypesUnit;

type
  TFakeMarcoFiscalApiReader = class(TInterfacedObject, IMarcoFiscalApiReader)
  private
    FLinhas: MarcosFiscaisEtd;
    FBaseUrl: string;
    FToken: string;
    FDatabase: string;
    FConfigurado: Boolean;
    FCursorRecebido: SmallInt;
    FChamadas: Integer;
    FFalharLeitura: Boolean;
    FMensagemFalha: string;
  public
    constructor Create;
    destructor Destroy; override;

    procedure AdicionarMarco(const AChave: string;
      const AVigenciaProducao, AVigenciaHomologacao: TDate;
      const ARelogioLogico: SmallInt); overload;
    procedure AdicionarMarco(const AChave: string;
      const AVigenciaProducao, AVigenciaHomologacao: TDate;
      const ARelogioLogico: SmallInt;
      const AAtualizadoEm: DateTimeNullable); overload;

    procedure Configurar(const ABaseUrl, AToken, ADatabase: string);
    function ObterMarcosFiscais(
      const AUltimoRelogioLogico: RelogioLogico): MarcosFiscaisEtd;

    property Configurado: Boolean read FConfigurado;
    property BaseUrl: string read FBaseUrl;
    property Token: string read FToken;
    property Database: string read FDatabase;
    property CursorRecebido: SmallInt read FCursorRecebido;
    property Chamadas: Integer read FChamadas;
    property FalharLeitura: Boolean read FFalharLeitura write FFalharLeitura;
    property MensagemFalha: string read FMensagemFalha write FMensagemFalha;
  end;

implementation

uses
  SysUtils;

constructor TFakeMarcoFiscalApiReader.Create;
begin
  inherited Create;
  FLinhas := MarcosFiscaisEtd.Create;
end;

destructor TFakeMarcoFiscalApiReader.Destroy;
begin
  FLinhas.Free;
  inherited;
end;

procedure TFakeMarcoFiscalApiReader.AdicionarMarco(const AChave: string;
  const AVigenciaProducao, AVigenciaHomologacao: TDate;
  const ARelogioLogico: SmallInt);
begin
  AdicionarMarco(AChave, AVigenciaProducao, AVigenciaHomologacao,
    ARelogioLogico, DateTimeNullable.NullInstance);
end;

procedure TFakeMarcoFiscalApiReader.AdicionarMarco(const AChave: string;
  const AVigenciaProducao, AVigenciaHomologacao: TDate;
  const ARelogioLogico: SmallInt; const AAtualizadoEm: DateTimeNullable);
begin
  FLinhas.Add(MarcoFiscalEtd.Create(AChave, AVigenciaProducao,
    AVigenciaHomologacao, ARelogioLogico, AAtualizadoEm));
end;

procedure TFakeMarcoFiscalApiReader.Configurar(
  const ABaseUrl, AToken, ADatabase: string);
begin
  FBaseUrl := ABaseUrl;
  FToken := AToken;
  FDatabase := ADatabase;
  FConfigurado := True;
end;

function TFakeMarcoFiscalApiReader.ObterMarcosFiscais(
  const AUltimoRelogioLogico: RelogioLogico): MarcosFiscaisEtd;
var
  I: Integer;
begin
  Inc(FChamadas);
  FCursorRecebido := AUltimoRelogioLogico.Valor;

  if FFalharLeitura then
    raise Exception.Create(FMensagemFalha);

  Result := MarcosFiscaisEtd.Create;

  for I := 0 to FLinhas.Count - 1 do
    Result.Add(MarcoFiscalEtd(FLinhas.Items[I]).Clone);
end;

end.
