unit FakeMarcoFiscalRepositoryUnit;

interface

uses
  System.Generics.Collections,
  DateAndTimeNullableUnit,
  IMarcoFiscalRepositoryUnit,
  MarcoFiscalEtdUnit,
  MarcoFiscalTypesUnit;

type
  TFakeMarcoFiscalRepository = class(IMarcoFiscalRepository)
  private
    FMarcos: TObjectDictionary<string, MarcoFiscalEtd>;
    FChamadasLeitura: Integer;
    FChamadasSalvar: Integer;
    FFalharLeitura: Boolean;
    FFalharGravacao: Boolean;

    function Clonar(const AOrigem: MarcoFiscalEtd): MarcoFiscalEtd;
  public
    constructor Create;
    destructor Destroy; override;

    procedure ConfigurarMarco(const AChave: string;
      const AVigenciaProducao, AVigenciaHomologacao: TDate;
      const ARelogioLogico: SmallInt); overload;
    procedure ConfigurarMarco(const AChave: string;
      const AVigenciaProducao, AVigenciaHomologacao: TDate;
      const ARelogioLogico: SmallInt;
      const AAtualizadoEm: DateTimeNullable); overload;

    function ObterPorChave(const AChave: string): MarcoFiscalEtd; override;
    function SalvarSeMaisRecente(
      const AMarco: MarcoFiscalEtd): TResultadoSalvarMarcoFiscal; override;

    property ChamadasLeitura: Integer read FChamadasLeitura;
    property ChamadasSalvar: Integer read FChamadasSalvar;
    property FalharLeitura: Boolean read FFalharLeitura write FFalharLeitura;
    property FalharGravacao: Boolean read FFalharGravacao write FFalharGravacao;
  end;

implementation

uses
  SysUtils;

constructor TFakeMarcoFiscalRepository.Create;
begin
  inherited Create(nil);
  FMarcos := TObjectDictionary<string, MarcoFiscalEtd>.Create([doOwnsValues]);
end;

destructor TFakeMarcoFiscalRepository.Destroy;
begin
  FMarcos.Free;
  inherited;
end;

function TFakeMarcoFiscalRepository.Clonar(
  const AOrigem: MarcoFiscalEtd): MarcoFiscalEtd;
begin
  Result := nil;

  if Assigned(AOrigem) then
    Result := MarcoFiscalEtd(AOrigem.Clone);
end;

procedure TFakeMarcoFiscalRepository.ConfigurarMarco(const AChave: string;
  const AVigenciaProducao, AVigenciaHomologacao: TDate;
  const ARelogioLogico: SmallInt);
begin
  ConfigurarMarco(AChave, AVigenciaProducao, AVigenciaHomologacao,
    ARelogioLogico, DateTimeNullable.NullInstance);
end;

procedure TFakeMarcoFiscalRepository.ConfigurarMarco(const AChave: string;
  const AVigenciaProducao, AVigenciaHomologacao: TDate;
  const ARelogioLogico: SmallInt; const AAtualizadoEm: DateTimeNullable);
begin
  FMarcos.AddOrSetValue(AChave, MarcoFiscalEtd.Create(AChave,
    AVigenciaProducao, AVigenciaHomologacao, ARelogioLogico, AAtualizadoEm));
end;

function TFakeMarcoFiscalRepository.ObterPorChave(
  const AChave: string): MarcoFiscalEtd;
var
  Marco: MarcoFiscalEtd;
begin
  Inc(FChamadasLeitura);

  if FFalharLeitura then
    raise Exception.Create('FakeMarcoFiscalRepository: falha de leitura simulada.');

  if FMarcos.TryGetValue(AChave, Marco) then
    Result := Clonar(Marco)
  else
    Result := nil;
end;

function TFakeMarcoFiscalRepository.SalvarSeMaisRecente(
  const AMarco: MarcoFiscalEtd): TResultadoSalvarMarcoFiscal;
var
  Local: MarcoFiscalEtd;
begin
  Inc(FChamadasSalvar);

  if FFalharGravacao then
    raise Exception.Create('FakeMarcoFiscalRepository: falha de gravacao simulada.');

  if not FMarcos.TryGetValue(AMarco.Chave, Local) then
  begin
    ConfigurarMarco(AMarco.Chave, AMarco.VigenciaProducao,
      AMarco.VigenciaHomologacao, AMarco.RelogioLogico, AMarco.AtualizadoEm);
    Exit(TResultadoSalvarMarcoFiscal.Aplicada(
      AMarco.RelogioLogico, 0, 0, 0));
  end;

  if AMarco.RelogioLogico > Local.RelogioLogico then
  begin
    Result := TResultadoSalvarMarcoFiscal.Aplicada(
      AMarco.RelogioLogico,
      Local.RelogioLogico,
      Local.VigenciaProducao,
      Local.VigenciaHomologacao
    );

    ConfigurarMarco(AMarco.Chave, AMarco.VigenciaProducao,
      AMarco.VigenciaHomologacao, AMarco.RelogioLogico, AMarco.AtualizadoEm);
    Exit;
  end;

  Result := TResultadoSalvarMarcoFiscal.Ignorada(
    Local.RelogioLogico,
    Local.RelogioLogico,
    Local.VigenciaProducao,
    Local.VigenciaHomologacao,
    'relogio_menor_ou_igual'
  );
end;

end.
