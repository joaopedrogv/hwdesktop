unit FakeMarcoFiscalVigenciaResolverUnit;

interface

uses
  IMarcoFiscalVigenciaResolverUnit,
  MarcoFiscalTypesUnit;

type
  TFakeMarcoFiscalVigenciaResolver = class(TInterfacedObject,
    IMarcoFiscalVigenciaResolver)
  private
    FResultado: ResultadoVigenciaFiscal;
    FChamadas: Integer;
    FUltimaChave: string;
    FUltimoAmbiente: AmbienteExecucao;
    FUltimaData: TDate;

    function GetUltimaData: TDate;
  public
    constructor Create;

    procedure ConfigurarResultado(const AResultado: ResultadoVigenciaFiscal);
    procedure ConfigurarAtivacao(const AAtiva: Boolean;
      const AFonte: TFonteMarcoFiscal = fmfPadraoFonte);

    function Resolver(
      const AChave: ChaveMarcoFiscal;
      const AAmbiente: AmbienteExecucao;
      const ADataExecucao: TDate
    ): ResultadoVigenciaFiscal;

    function EstaAtiva(
      const AChave: ChaveMarcoFiscal;
      const AAmbiente: AmbienteExecucao;
      const ADataExecucao: TDate
    ): Boolean;

    property Chamadas: Integer read FChamadas;
    property UltimaChave: string read FUltimaChave;
    property UltimoAmbiente: AmbienteExecucao read FUltimoAmbiente;
    property UltimaData: TDate read GetUltimaData;
  end;

implementation

uses
  SysUtils;

constructor TFakeMarcoFiscalVigenciaResolver.Create;
begin
  inherited Create;
  ConfigurarAtivacao(True, fmfPadraoFonte);
end;

function TFakeMarcoFiscalVigenciaResolver.GetUltimaData: TDate;
begin
  Result := FUltimaData;
end;

procedure TFakeMarcoFiscalVigenciaResolver.ConfigurarAtivacao(
  const AAtiva: Boolean; const AFonte: TFonteMarcoFiscal);
var
  Ativacao: TAtivacaoMarcoFiscal;
begin
  if AAtiva then
    Ativacao := amaAtiva
  else
    Ativacao := amaInativaAntesDoMarco;

  ConfigurarResultado(ResultadoVigenciaFiscal.Create(AFonte, Ativacao,
    DataVigencia.Create(EncodeDate(2026, 11, 28)), 'fake'));
end;

procedure TFakeMarcoFiscalVigenciaResolver.ConfigurarResultado(
  const AResultado: ResultadoVigenciaFiscal);
begin
  FResultado := AResultado;
end;

function TFakeMarcoFiscalVigenciaResolver.Resolver(
  const AChave: ChaveMarcoFiscal; const AAmbiente: AmbienteExecucao;
  const ADataExecucao: TDate): ResultadoVigenciaFiscal;
begin
  Inc(FChamadas);
  FUltimaChave := AChave.Valor;
  FUltimoAmbiente := AAmbiente;
  FUltimaData := ADataExecucao;
  Result := FResultado;
end;

function TFakeMarcoFiscalVigenciaResolver.EstaAtiva(
  const AChave: ChaveMarcoFiscal; const AAmbiente: AmbienteExecucao;
  const ADataExecucao: TDate): Boolean;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  Resultado := Resolver(AChave, AAmbiente, ADataExecucao);
  Result := Resultado.Ativa;
end;

end.
