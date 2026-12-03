unit EnquadramentoRegimeSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/entity/EnquadramentoRegimeSimples.java

interface

uses
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  VocabularioRegimeSimplesEnumUnit;

type
  EnquadramentoRegimeSimples = record
  private
    FId: Integer;
    FVocabulario: VocabularioRegimeSimplesEnum;
    FCrt: IntegerNullable;
    FTpRegimeIbsCbs: IntegerNullable;
    FOpSimpNac: IntegerNullable;
    FRegAp: IntegerNullable;
    FRegimeId: Integer;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(AId: Integer;
      AVocabulario: VocabularioRegimeSimplesEnum;
      const ACrt, ATpRegimeIbsCbs, AOpSimpNac, ARegAp: IntegerNullable;
      ARegimeId: Integer; AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): EnquadramentoRegimeSimples; static;
    property Id: Integer read FId;
    property Vocabulario: VocabularioRegimeSimplesEnum read FVocabulario;
    // Java: crt
    property Crt: IntegerNullable read FCrt;
    // Java: tpRegimeIBSCBS
    property TpRegimeIbsCbs: IntegerNullable read FTpRegimeIbsCbs;
    // Java: opSimpNac
    property OpSimpNac: IntegerNullable read FOpSimpNac;
    // Java: regApIBSCBSSN
    property RegAp: IntegerNullable read FRegAp;
    // Java: regime (identificador)
    property RegimeId: Integer read FRegimeId;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  EnquadramentoRegimeSimplesArray = array of EnquadramentoRegimeSimples;

implementation

class function EnquadramentoRegimeSimples.Create(AId: Integer;
  AVocabulario: VocabularioRegimeSimplesEnum;
  const ACrt, ATpRegimeIbsCbs, AOpSimpNac, ARegAp: IntegerNullable;
  ARegimeId: Integer; AInicioVigencia: TDateTime;
  const AFimVigencia: DateNullable): EnquadramentoRegimeSimples;
begin
  Result.FId := AId;
  Result.FVocabulario := AVocabulario;
  Result.FCrt := ACrt;
  Result.FTpRegimeIbsCbs := ATpRegimeIbsCbs;
  Result.FOpSimpNac := AOpSimpNac;
  Result.FRegAp := ARegAp;
  Result.FRegimeId := ARegimeId;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
