unit TipoDfeAtividadeSimplesNacionalEtdUnit;

// Fonte: TIPO_DFE_ATIVIDADE_SIMPLES_NACIONAL

interface

uses
  SysUtils,
  TipoComunsUnit,
  DateAndTimeNullableUnit;

type
  TipoDfeAtividadeSimplesNacionalEtd = record
  private
    FInstance: RecordInstance;
    FId: Integer;
    FAtividadeId: Integer;
    FTipoDfeId: Integer;
    FInicioVigencia: TDate;
    FFimVigencia: DateNullable;
  public
    class function NullInstance(): TipoDfeAtividadeSimplesNacionalEtd; static;

    class function CreateEtd(
      AId: Integer;
      AAtividadeId: Integer;
      ATipoDfeId: Integer;
      AInicioVigencia: TDate;
      const AFimVigencia: DateNullable
    ): TipoDfeAtividadeSimplesNacionalEtd; static;

    function IsNull(): Boolean;

    property Id: Integer read FId;
    property AtividadeId: Integer read FAtividadeId;
    property TipoDfeId: Integer read FTipoDfeId;
    property InicioVigencia: TDate read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  TiposDfeAtividadeSimplesNacionalEtd = array of TipoDfeAtividadeSimplesNacionalEtd;

implementation

{ TipoDfeAtividadeSimplesNacionalEtd }

class function TipoDfeAtividadeSimplesNacionalEtd.CreateEtd(
  AId: Integer;
  AAtividadeId: Integer;
  ATipoDfeId: Integer;
  AInicioVigencia: TDate;
  const AFimVigencia: DateNullable
): TipoDfeAtividadeSimplesNacionalEtd;
begin
  Result.FInstance := riNotNull;
  Result.FId := AId;
  Result.FAtividadeId := AAtividadeId;
  Result.FTipoDfeId := ATipoDfeId;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

function TipoDfeAtividadeSimplesNacionalEtd.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

class function TipoDfeAtividadeSimplesNacionalEtd.NullInstance: TipoDfeAtividadeSimplesNacionalEtd;
begin
  Result.FInstance := riNull;
end;

end.
