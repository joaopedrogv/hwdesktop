unit MarcoFiscalTypesUnit;

interface

uses
  SysUtils,
  DateUtils,
  TipoComunsUnit,
  DateTimeServiceUnit,
  MarcoFiscalConstantsUnit;

type
  TAmbienteExecucao = (aeProducao, aeHomologacao);

  AmbienteExecucao = record
  private
    FTipo: TAmbienteExecucao;
  public
    class function Producao: AmbienteExecucao; static;
    class function Homologacao: AmbienteExecucao; static;
    class function DeProducao(AEmProducao: Boolean): AmbienteExecucao; static;

    function Nome: string;
    property Tipo: TAmbienteExecucao read FTipo;
  end;

  ChaveMarcoFiscal = record
  private
    FValor: string;
  public
    class function Create(const AValor: string): ChaveMarcoFiscal; static;
    function IsEmpty: Boolean;
    function IsEqual(const AOutra: ChaveMarcoFiscal): Boolean;
    property Valor: string read FValor;
  end;

  DataVigencia = record
  private
    FValor: TDate;
    FInstance: RecordInstance;
  public
    class function NullInstance: DataVigencia; static;
    class function Create(const AValor: TDate): DataVigencia; static;
    class function FromIso(const AValor: string): DataVigencia; static;

    function HasValue: Boolean;
    function ToIso: string;
    function AtivaEm(const ADataExecucao: TDate): Boolean;
    property Valor: TDate read FValor;
  end;

  RelogioLogico = record
  private
    FValor: SmallInt;
  public
    class function Zero: RelogioLogico; static;
    class function Create(const AValor: Integer): RelogioLogico; static;
    class function TryCreate(const AValor: Integer;
      out AResultado: RelogioLogico): Boolean; static;

    function MaiorQue(const AOutro: RelogioLogico): Boolean;
    function IsZero: Boolean;
    property Valor: SmallInt read FValor;
  end;

  TFonteMarcoFiscal = (fmfLocal, fmfPadraoFonte, fmfNenhuma);
  TAtivacaoMarcoFiscal = (amaAtiva, amaInativaAntesDoMarco);

  ResultadoVigenciaFiscal = record
  private
    FFonte: TFonteMarcoFiscal;
    FAtivacao: TAtivacaoMarcoFiscal;
    FDataMarco: DataVigencia;
    FDiagnostico: string;
  public
    class function Create(
      AFonte: TFonteMarcoFiscal;
      AAtivacao: TAtivacaoMarcoFiscal;
      const ADataMarco: DataVigencia;
      const ADiagnostico: string
    ): ResultadoVigenciaFiscal; static;

    function Ativa: Boolean;
    function UsouPadraoFonte: Boolean;
    function SemFonte: Boolean;

    property Fonte: TFonteMarcoFiscal read FFonte;
    property Ativacao: TAtivacaoMarcoFiscal read FAtivacao;
    property DataMarco: DataVigencia read FDataMarco;
    property Diagnostico: string read FDiagnostico;
  end;

  TResultadoSalvarMarcoFiscal = record
  private
    FAplicado: Boolean;
    FRelogioEfetivo: SmallInt;
    FRelogioAnterior: SmallInt;
    FVigenciaProducaoAnterior: TDate;
    FVigenciaHomologacaoAnterior: TDate;
    FMotivoIgnorado: string;
  public
    class function Aplicada(
      const ARelogioEfetivo: SmallInt;
      const ARelogioAnterior: SmallInt;
      const AVigenciaProducaoAnterior: TDate;
      const AVigenciaHomologacaoAnterior: TDate
    ): TResultadoSalvarMarcoFiscal; static;

    class function Ignorada(
      const ARelogioEfetivo: SmallInt;
      const ARelogioAnterior: SmallInt;
      const AVigenciaProducaoAnterior: TDate;
      const AVigenciaHomologacaoAnterior: TDate;
      const AMotivo: string
    ): TResultadoSalvarMarcoFiscal; static;

    property Aplicado: Boolean read FAplicado;
    property RelogioEfetivo: SmallInt read FRelogioEfetivo;
    property RelogioAnterior: SmallInt read FRelogioAnterior;
    property VigenciaProducaoAnterior: TDate read FVigenciaProducaoAnterior;
    property VigenciaHomologacaoAnterior: TDate read FVigenciaHomologacaoAnterior;
    property MotivoIgnorado: string read FMotivoIgnorado;
  end;

implementation

{ AmbienteExecucao }

class function AmbienteExecucao.Producao: AmbienteExecucao;
begin
  Result.FTipo := aeProducao;
end;

class function AmbienteExecucao.Homologacao: AmbienteExecucao;
begin
  Result.FTipo := aeHomologacao;
end;

class function AmbienteExecucao.DeProducao(AEmProducao: Boolean): AmbienteExecucao;
begin
  if AEmProducao then
    Result := AmbienteExecucao.Producao
  else
    Result := AmbienteExecucao.Homologacao;
end;

function AmbienteExecucao.Nome: string;
begin
  case FTipo of
    aeProducao: Result := 'producao';
    aeHomologacao: Result := 'homologacao';
  end;
end;

{ ChaveMarcoFiscal }

class function ChaveMarcoFiscal.Create(const AValor: string): ChaveMarcoFiscal;
begin
  Result.FValor := Trim(AValor);
end;

function ChaveMarcoFiscal.IsEmpty: Boolean;
begin
  Result := FValor = '';
end;

function ChaveMarcoFiscal.IsEqual(const AOutra: ChaveMarcoFiscal): Boolean;
begin
  Result := FValor = AOutra.Valor;
end;

{ DataVigencia }

class function DataVigencia.NullInstance: DataVigencia;
begin
  Result.FValor := 0;
  Result.FInstance := riNull;
end;

class function DataVigencia.Create(const AValor: TDate): DataVigencia;
begin
  Result.FValor := DateOf(AValor);
  Result.FInstance := riNotNull;
end;

class function DataVigencia.FromIso(const AValor: string): DataVigencia;
var
  Data: TDate;
begin
  if not DateService.IsISODate(AValor) then
    raise EConvertError.Create('Data de vigencia invalida: ' + AValor);

  Data := DateService.ISOToDate(AValor);
  Result := DataVigencia.Create(Data);
end;

function DataVigencia.HasValue: Boolean;
begin
  Result := FInstance = riNotNull;
end;

function DataVigencia.ToIso: string;
begin
  if HasValue then
    Result := FormatDateTime('yyyy"-"mm"-"dd', FValor)
  else
    Result := '';
end;

function DataVigencia.AtivaEm(const ADataExecucao: TDate): Boolean;
begin
  Result := HasValue and (FValor > 0) and (ADataExecucao > 0)
    and (DateOf(ADataExecucao) >= FValor);
end;

{ RelogioLogico }

class function RelogioLogico.Zero: RelogioLogico;
begin
  Result.FValor := 0;
end;

class function RelogioLogico.Create(const AValor: Integer): RelogioLogico;
begin
  if not RelogioLogico.TryCreate(AValor, Result) then
    raise ERangeError.CreateFmt(
      'Relogio logico fora da faixa %d..%d: %d',
      [MARCO_FISCAL_RELOGIO_MIN, MARCO_FISCAL_RELOGIO_MAX, AValor]
    );
end;

class function RelogioLogico.TryCreate(const AValor: Integer;
  out AResultado: RelogioLogico): Boolean;
begin
  Result := (AValor >= MARCO_FISCAL_RELOGIO_MIN) and (AValor <= MARCO_FISCAL_RELOGIO_MAX);

  if Result then
    AResultado.FValor := SmallInt(AValor)
  else
    AResultado := RelogioLogico.Zero;
end;

function RelogioLogico.MaiorQue(const AOutro: RelogioLogico): Boolean;
begin
  Result := FValor > AOutro.Valor;
end;

function RelogioLogico.IsZero: Boolean;
begin
  Result := FValor = 0;
end;

{ ResultadoVigenciaFiscal }

class function ResultadoVigenciaFiscal.Create(
  AFonte: TFonteMarcoFiscal;
  AAtivacao: TAtivacaoMarcoFiscal;
  const ADataMarco: DataVigencia;
  const ADiagnostico: string
): ResultadoVigenciaFiscal;
begin
  Result.FFonte := AFonte;
  Result.FAtivacao := AAtivacao;
  Result.FDataMarco := ADataMarco;
  Result.FDiagnostico := ADiagnostico;
end;

function ResultadoVigenciaFiscal.Ativa: Boolean;
begin
  Result := FAtivacao = amaAtiva;
end;

function ResultadoVigenciaFiscal.UsouPadraoFonte: Boolean;
begin
  Result := FFonte = fmfPadraoFonte;
end;

function ResultadoVigenciaFiscal.SemFonte: Boolean;
begin
  Result := FFonte = fmfNenhuma;
end;

{ TResultadoSalvarMarcoFiscal }

class function TResultadoSalvarMarcoFiscal.Aplicada(
  const ARelogioEfetivo: SmallInt;
  const ARelogioAnterior: SmallInt;
  const AVigenciaProducaoAnterior: TDate;
  const AVigenciaHomologacaoAnterior: TDate
): TResultadoSalvarMarcoFiscal;
begin
  Result.FAplicado := True;
  Result.FRelogioEfetivo := ARelogioEfetivo;
  Result.FRelogioAnterior := ARelogioAnterior;
  Result.FVigenciaProducaoAnterior := AVigenciaProducaoAnterior;
  Result.FVigenciaHomologacaoAnterior := AVigenciaHomologacaoAnterior;
  Result.FMotivoIgnorado := '';
end;

class function TResultadoSalvarMarcoFiscal.Ignorada(
  const ARelogioEfetivo: SmallInt;
  const ARelogioAnterior: SmallInt;
  const AVigenciaProducaoAnterior: TDate;
  const AVigenciaHomologacaoAnterior: TDate;
  const AMotivo: string
): TResultadoSalvarMarcoFiscal;
begin
  Result.FAplicado := False;
  Result.FRelogioEfetivo := ARelogioEfetivo;
  Result.FRelogioAnterior := ARelogioAnterior;
  Result.FVigenciaProducaoAnterior := AVigenciaProducaoAnterior;
  Result.FVigenciaHomologacaoAnterior := AVigenciaHomologacaoAnterior;
  Result.FMotivoIgnorado := AMotivo;
end;

end.
