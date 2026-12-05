unit RegimeApuracaoSimplesNacionalEtdUnit;

// Fonte: REGIME_APURACAO_SIMPLES_NACIONAL

interface

uses
  SysUtils,
  TipoComunsUnit,
  StringNullableUnit,
  BooleanNullableUnit,
  DateAndTimeNullableUnit;

type
  RegimeApuracaoSimplesNacionalEtd = record
  private
    FInstance: RecordInstance;
    FId: Integer;
    FCd: string;
    FDescricao: string;
    FInCalculaTributos: Boolean;
    FInGeraIbs: BooleanNullable;
    FDestinoDevido: StringNullable;
    FDestinoPendenteSuspenso: StringNullable;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
  public
    class function NullInstance(): RegimeApuracaoSimplesNacionalEtd; static;

    class function CreateEtd(
      AId: Integer;
      const ACd: string;
      const ADescricao: string;
      AInCalculaTributos: Boolean;
      const AInGeraIbs: BooleanNullable;
      const ADestinoDevido: StringNullable;
      const ADestinoPendenteSuspenso: StringNullable;
      AInicioVigencia: TDate;
      const AFimVigencia: DateNullable
    ): RegimeApuracaoSimplesNacionalEtd; static;

    function IsNull(): Boolean;

    property Id: Integer read FId;
    property Cd: string read FCd;
    property Descricao: string read FDescricao;
    property InCalculaTributos: Boolean read FInCalculaTributos;
    property InGeraIbs: BooleanNullable read FInGeraIbs;
    property DestinoDevido: StringNullable read FDestinoDevido;
    property DestinoPendenteSuspenso: StringNullable read FDestinoPendenteSuspenso;
    property InicioVigencia: TDate read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  RegimesApuracaoSimplesNacionalEtd = array of RegimeApuracaoSimplesNacionalEtd;

implementation

{ RegimeApuracaoSimplesNacionalEtd }

class function RegimeApuracaoSimplesNacionalEtd.CreateEtd(
  AId: Integer;
  const ACd: string;
  const ADescricao: string;
  AInCalculaTributos: Boolean;
  const AInGeraIbs: BooleanNullable;
  const ADestinoDevido: StringNullable;
  const ADestinoPendenteSuspenso: StringNullable;
  AInicioVigencia: TDate;
  const AFimVigencia: DateNullable
): RegimeApuracaoSimplesNacionalEtd;
begin
  Result.FInstance := riNotNull;
  Result.FId := AId;
  Result.FCd := ACd;
  Result.FDescricao := ADescricao;
  Result.FInCalculaTributos := AInCalculaTributos;
  Result.FInGeraIbs := AInGeraIbs;
  Result.FDestinoDevido := ADestinoDevido;
  Result.FDestinoPendenteSuspenso := ADestinoPendenteSuspenso;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

function RegimeApuracaoSimplesNacionalEtd.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function RegimeApuracaoSimplesNacionalEtd.NullInstance: RegimeApuracaoSimplesNacionalEtd;
begin
  Result.FInstance := riNull;
end;

end.
