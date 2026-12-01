unit MarcoFiscalVigenciaResolverUnit;

interface

uses
  TipoComunsUnit,
  IMarcoFiscalVigenciaResolverUnit,
  IMarcoFiscalRepositoryUnit,
  IErrorLoggerUnit,
  MarcoFiscalTypesUnit;

type
  MarcoFiscalVigenciaResolver = class(TInterfacedObject, IMarcoFiscalVigenciaResolver)
  private
    FRepository: IMarcoFiscalRepository;
    FLogger: IErrorLogger;

    function CriarResultado(
      const AFonte: TFonteMarcoFiscal;
      const ADataMarco: TDate;
      const ADataExecucao: TDate;
      const ADiagnostico: string
    ): ResultadoVigenciaFiscal;
  public
    constructor Create(
      ARepository: IMarcoFiscalRepository;
      ALogger: IErrorLogger
    );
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
  end;

implementation

uses
  SysUtils,
  DateUtils,
  MarcoFiscalEtdUnit,
  MarcoFiscalConstantsUnit,
  MarcoFiscalPadraoRegistryUnit;

constructor MarcoFiscalVigenciaResolver.Create(
  ARepository: IMarcoFiscalRepository;
  ALogger: IErrorLogger
);
begin
  inherited Create;
  FRepository := ARepository;
  FLogger := ALogger;
end;

function MarcoFiscalVigenciaResolver.CriarResultado(
  const AFonte: TFonteMarcoFiscal;
  const ADataMarco: TDate;
  const ADataExecucao: TDate;
  const ADiagnostico: string
): ResultadoVigenciaFiscal;
var
  Ativacao: TAtivacaoMarcoFiscal;
begin
  if DateOf(ADataExecucao) >= DateOf(ADataMarco) then
    Ativacao := amaAtiva
  else
    Ativacao := amaInativaAntesDoMarco;

  Result := ResultadoVigenciaFiscal.Create(
    AFonte, Ativacao, DataVigencia.Create(ADataMarco), ADiagnostico
  );
end;

function MarcoFiscalVigenciaResolver.Resolver(
  const AChave: ChaveMarcoFiscal;
  const AAmbiente: AmbienteExecucao;
  const ADataExecucao: TDate
): ResultadoVigenciaFiscal;
var
  DataExecucao: TDate;
  DataMarco: TDate;
  Marco: MarcoFiscalEtd;
  Padrao: MarcoFiscalPadrao;
begin
  DataExecucao := ADataExecucao;

  if DataExecucao <= 0 then
    DataExecucao := Date;

  if DataExecucao <= 0 then
  begin
    Result := ResultadoVigenciaFiscal.Create(
      fmfNenhuma, amaInativaAntesDoMarco, DataVigencia.NullInstance,
      'Sem data de execucao para avaliar o marco fiscal.'
    );
    Exit;
  end;

  Marco := nil;

  try
    try
      Marco := FRepository.ObterPorChave(AChave.Valor);
    except
      on E: Exception do
      begin
        if Assigned(FLogger) then
          FLogger.LogError(Format('%s: falha ao ler o marco fiscal %s: %s',
            [MARCO_FISCAL_LOG_PREFIX, AChave.Valor, E.Message]));

        Marco := nil;
      end;
    end;

    if Assigned(Marco) and Marco.ValidoParaGate then
    begin
      if AAmbiente.Tipo = aeProducao then
        DataMarco := Marco.VigenciaProducao
      else
        DataMarco := Marco.VigenciaHomologacao;

      Result := CriarResultado(
        fmfLocal, DataMarco, DataExecucao, 'Marco fiscal local.'
      );
      Exit;
    end;

    if MarcoFiscalPadraoRegistry.TentarObter(AChave, Padrao) then
    begin
      if AAmbiente.Tipo = aeProducao then
        DataMarco := Padrao.VigenciaProducao
      else
        DataMarco := Padrao.VigenciaHomologacao;

      Result := CriarResultado(
        fmfPadraoFonte, DataMarco, DataExecucao, 'Padrao de fonte do marco fiscal.'
      );
      Exit;
    end;

    Result := ResultadoVigenciaFiscal.Create(
      fmfNenhuma, amaInativaAntesDoMarco, DataVigencia.NullInstance,
      'Sem marco fiscal local ou padrao de fonte para a chave informada.'
    );
  finally
    Marco.Free;
  end;
end;

function MarcoFiscalVigenciaResolver.EstaAtiva(
  const AChave: ChaveMarcoFiscal;
  const AAmbiente: AmbienteExecucao;
  const ADataExecucao: TDate
): Boolean;
var
  Resultado: ResultadoVigenciaFiscal;
begin
  Resultado := Resolver(AChave, AAmbiente, ADataExecucao);
  Result := Resultado.Ativa;
end;

end.
