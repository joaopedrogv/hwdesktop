unit TipoDfeSimplesUnit;

// Java: sem classe correspondente; linha de RTC_TIPO_DFE usada pelo motor

interface

uses
  DateAndTimeNullableUnit;

type
  TipoDfeSimples = record
  private
    FId: Integer;
    FTipo: Integer;
    FSigla: string;
    FPossuiTratamentoCalculadora: Boolean;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(AId: Integer; ATipo: Integer; const ASigla: string;
      APossuiTratamentoCalculadora: Boolean; AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): TipoDfeSimples; static;
    // Java: TPDF_ID
    property Id: Integer read FId;
    // Java: TPDF_TIPO (tpDoc)
    property Tipo: Integer read FTipo;
    property Sigla: string read FSigla;
    // Java: TPDF_B_POSSUI_TRATAMENTO_CALCULADORA
    property PossuiTratamentoCalculadora: Boolean
      read FPossuiTratamentoCalculadora;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  TipoDfeSimplesArray = array of TipoDfeSimples;

implementation

class function TipoDfeSimples.Create(AId, ATipo: Integer;
  const ASigla: string; APossuiTratamentoCalculadora: Boolean;
  AInicioVigencia: TDateTime;
  const AFimVigencia: DateNullable): TipoDfeSimples;
begin
  Result.FId := AId;
  Result.FTipo := ATipo;
  Result.FSigla := ASigla;
  Result.FPossuiTratamentoCalculadora := APossuiTratamentoCalculadora;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
