unit ClassificacaoTributariaSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/entity/ClassificacaoTributariaSimples.java

interface

uses
  DateAndTimeNullableUnit;

type
  ClassificacaoTributariaSimples = record
  private
    FId: Integer;
    FCodigo: string;
    FTpRBSN: Integer;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(AId: Integer; const ACodigo: string;
      ATpRBSN: Integer; AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): ClassificacaoTributariaSimples; static;
    property Id: Integer read FId;
    // Java: codigo (CLTR_CD)
    property Codigo: string read FCodigo;
    property TpRBSN: Integer read FTpRBSN;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  ClassificacaoTributariaSimplesArray =
    array of ClassificacaoTributariaSimples;

implementation

class function ClassificacaoTributariaSimples.Create(AId: Integer;
  const ACodigo: string; ATpRBSN: Integer; AInicioVigencia: TDateTime;
  const AFimVigencia: DateNullable): ClassificacaoTributariaSimples;
begin
  Result.FId := AId;
  Result.FCodigo := ACodigo;
  Result.FTpRBSN := ATpRBSN;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
