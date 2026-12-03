unit RegimeApuracaoSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/entity/RegimeApuracaoSimples.java

interface

uses
  DateAndTimeNullableUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  DestinoValorSimplesEnumUnit;

type
  RegimeApuracaoSimples = record
  private
    FId: Integer;
    FCodigo: CodigoRegimeApuracaoSimplesEnum;
    FCalculaTributos: Boolean;
    FGeraIbs: Boolean;
    FDestinoDevido: DestinoValorSimplesEnum;
    FDestinoPendenteSuspenso: DestinoValorSimplesEnum;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(AId: Integer; ACodigo: CodigoRegimeApuracaoSimplesEnum;
      ACalculaTributos: Boolean; AGeraIbs: Boolean;
      ADestinoDevido: DestinoValorSimplesEnum;
      ADestinoPendenteSuspenso: DestinoValorSimplesEnum;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): RegimeApuracaoSimples; static;
    property Id: Integer read FId;
    property Codigo: CodigoRegimeApuracaoSimplesEnum read FCodigo;
    property CalculaTributos: Boolean read FCalculaTributos;
    property GeraIbs: Boolean read FGeraIbs;
    property DestinoDevido: DestinoValorSimplesEnum read FDestinoDevido;
    property DestinoPendenteSuspenso: DestinoValorSimplesEnum read FDestinoPendenteSuspenso;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  RegimeApuracaoSimplesArray = array of RegimeApuracaoSimples;

implementation

class function RegimeApuracaoSimples.Create(AId: Integer;
  ACodigo: CodigoRegimeApuracaoSimplesEnum; ACalculaTributos: Boolean;
  AGeraIbs: Boolean; ADestinoDevido: DestinoValorSimplesEnum;
  ADestinoPendenteSuspenso: DestinoValorSimplesEnum;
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
