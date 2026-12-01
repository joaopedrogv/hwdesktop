unit MarcoFiscalEtdUnit;

interface

uses
  Contnrs,
  EntityBaseUnit,
  TipoComunsUnit,
  DateAndTimeNullableUnit;

type
  MarcoFiscalEtd = class(EntityBase)
  private
    FChave: string;
    FVigenciaProducao: TDate;
    FVigenciaHomologacao: TDate;
    FRelogioLogico: SmallInt;
    FAtualizadoEm: DateTimeNullable;
  public
    constructor Create(
      const AChave: string;
      const AVigenciaProducao, AVigenciaHomologacao: TDate;
      const ARelogioLogico: SmallInt;
      const AAtualizadoEm: DateTimeNullable
    );

    function Clone: EntityBase; override;
    function GetAuditLabel(const Additional: string = ''): string; override;
    function GetAuditKey(): string; override;
    function ValidoParaGate: Boolean;

    property Chave: string read FChave;
    property VigenciaProducao: TDate read FVigenciaProducao;
    property VigenciaHomologacao: TDate read FVigenciaHomologacao;
    property RelogioLogico: SmallInt read FRelogioLogico;
    property AtualizadoEm: DateTimeNullable read FAtualizadoEm;
  end;

  MarcosFiscaisEtd = class(TObjectList);

implementation

uses
  SysUtils;

{ MarcoFiscalEtd }

constructor MarcoFiscalEtd.Create(
  const AChave: string;
  const AVigenciaProducao, AVigenciaHomologacao: TDate;
  const ARelogioLogico: SmallInt;
  const AAtualizadoEm: DateTimeNullable
);
begin
  inherited Create;
  FChave := AChave;
  FVigenciaProducao := AVigenciaProducao;
  FVigenciaHomologacao := AVigenciaHomologacao;
  FRelogioLogico := ARelogioLogico;
  FAtualizadoEm := AAtualizadoEm;
end;

function MarcoFiscalEtd.Clone: EntityBase;
begin
  Result := MarcoFiscalEtd.Create(
    FChave, FVigenciaProducao, FVigenciaHomologacao, FRelogioLogico, FAtualizadoEm
  );
end;

function MarcoFiscalEtd.GetAuditKey: string;
begin
  Result := FChave;
end;

function MarcoFiscalEtd.GetAuditLabel(const Additional: string): string;
begin
  Result := 'Marco fiscal ' + FChave;

  if Additional <> '' then
    Result := Result + ' ' + Additional;
end;

function MarcoFiscalEtd.ValidoParaGate: Boolean;
begin
  Result := (Trim(FChave) <> '') and (FVigenciaProducao > 0) and (FVigenciaHomologacao > 0);
end;

end.
