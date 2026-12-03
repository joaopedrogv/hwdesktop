unit TipoDfeAtividadeSimplesNacionalUnit;

// Java: sem classe correspondente; linha de TIPO_DFE_ATIVIDADE_SIMPLES_NACIONAL

interface

uses
  DateAndTimeNullableUnit;

type
  TipoDfeAtividadeSimplesNacional = record
  private
    FAtividadeId: Integer;
    FTipoDfeId: Integer;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(AAtividadeId, ATipoDfeId: Integer;
      AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): TipoDfeAtividadeSimplesNacional; static;
    // Java: TDAS_ATSN_ID
    property AtividadeId: Integer read FAtividadeId;
    // Java: TDAS_TPDF_ID
    property TipoDfeId: Integer read FTipoDfeId;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  TipoDfeAtividadeSimplesNacionalArray =
    array of TipoDfeAtividadeSimplesNacional;

implementation

class function TipoDfeAtividadeSimplesNacional.Create(
  AAtividadeId, ATipoDfeId: Integer; AInicioVigencia: TDateTime;
  const AFimVigencia: DateNullable): TipoDfeAtividadeSimplesNacional;
begin
  Result.FAtividadeId := AAtividadeId;
  Result.FTipoDfeId := ATipoDfeId;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
