unit RegimeApuracaoSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/entity/RegimeApuracaoSimples.java

interface

uses
  DateAndTimeNullableUnit,
  BooleanNullableUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  DestinoValorSimplesNullableUnit;

type
  RegimeApuracaoSimples = record
  private
    FId: Integer;
    FCodigo: CodigoRegimeApuracaoSimplesEnum;
    FCalculaTributos: Boolean;
    FGeraIbs: BooleanNullable;
    FDestinoDevido: DestinoValorSimplesNullable;
    FDestinoPendenteSuspenso: DestinoValorSimplesNullable;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(AId: Integer; ACodigo: CodigoRegimeApuracaoSimplesEnum;
      ACalculaTributos: Boolean; const AGeraIbs: BooleanNullable;
      const ADestinoDevido: DestinoValorSimplesNullable;
      const ADestinoPendenteSuspenso: DestinoValorSimplesNullable;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): RegimeApuracaoSimples; static;
    property Id: Integer read FId;
    property Codigo: CodigoRegimeApuracaoSimplesEnum read FCodigo;
    property CalculaTributos: Boolean read FCalculaTributos;
    // Nulo = falso no consumo (Java: Boolean.TRUE.equals); o nulo permanece no tipo
    property GeraIbs: BooleanNullable read FGeraIbs;
    property DestinoDevido: DestinoValorSimplesNullable read FDestinoDevido;
    property DestinoPendenteSuspenso: DestinoValorSimplesNullable
      read FDestinoPendenteSuspenso;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  RegimeApuracaoSimplesArray = array of RegimeApuracaoSimples;

implementation

class function RegimeApuracaoSimples.Create(AId: Integer;
  ACodigo: CodigoRegimeApuracaoSimplesEnum; ACalculaTributos: Boolean;
  const AGeraIbs: BooleanNullable;
  const ADestinoDevido: DestinoValorSimplesNullable;
  const ADestinoPendenteSuspenso: DestinoValorSimplesNullable;
  AInicioVigencia: TDateTime; const AFimVigencia: DateNullable): RegimeApuracaoSimples;
begin
  Result.FId := AId;
  Result.FCodigo := ACodigo;
  Result.FCalculaTributos := ACalculaTributos;
  Result.FGeraIbs := AGeraIbs;
  Result.FDestinoDevido := ADestinoDevido;
  Result.FDestinoPendenteSuspenso := ADestinoPendenteSuspenso;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
