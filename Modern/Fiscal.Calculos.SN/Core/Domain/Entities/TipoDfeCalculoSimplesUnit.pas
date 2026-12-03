unit TipoDfeCalculoSimplesUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/entity/TipoDfeCalculoSimples.java

interface

uses
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  VocabularioRegimeSimplesEnumUnit;

type
  TipoDfeCalculoSimples = record
  private
    FTipoDfeId: Integer;
    FVocabulario: VocabularioRegimeSimplesEnum;
    FCasasAliquotaCalculo: IntegerNullable;
    FMaximoItens: IntegerNullable;
    FAdmiteImpostoSeletivo: Boolean;
    FInicioVigencia: TDateTime;
    FFimVigencia: DateNullable;
  public
    class function Create(ATipoDfeId: Integer;
      AVocabulario: VocabularioRegimeSimplesEnum;
      const ACasasAliquotaCalculo, AMaximoItens: IntegerNullable;
      AAdmiteImpostoSeletivo: Boolean; AInicioVigencia: TDateTime;
      const AFimVigencia: DateNullable): TipoDfeCalculoSimples; static;
    // Java: tipoDfeId (TDCS_TPDF_ID)
    property TipoDfeId: Integer read FTipoDfeId;
    // Java: vocabularioRegime
    property Vocabulario: VocabularioRegimeSimplesEnum read FVocabulario;
    property CasasAliquotaCalculo: IntegerNullable read FCasasAliquotaCalculo;
    property MaximoItens: IntegerNullable read FMaximoItens;
    // Java: admiteImpostoSeletivo
    property AdmiteImpostoSeletivo: Boolean read FAdmiteImpostoSeletivo;
    property InicioVigencia: TDateTime read FInicioVigencia;
    property FimVigencia: DateNullable read FFimVigencia;
  end;

  TipoDfeCalculoSimplesArray = array of TipoDfeCalculoSimples;

implementation

class function TipoDfeCalculoSimples.Create(ATipoDfeId: Integer;
  AVocabulario: VocabularioRegimeSimplesEnum;
  const ACasasAliquotaCalculo, AMaximoItens: IntegerNullable;
  AAdmiteImpostoSeletivo: Boolean; AInicioVigencia: TDateTime;
  const AFimVigencia: DateNullable): TipoDfeCalculoSimples;
begin
  Result.FTipoDfeId := ATipoDfeId;
  Result.FVocabulario := AVocabulario;
  Result.FCasasAliquotaCalculo := ACasasAliquotaCalculo;
  Result.FMaximoItens := AMaximoItens;
  Result.FAdmiteImpostoSeletivo := AAdmiteImpostoSeletivo;
  Result.FInicioVigencia := AInicioVigencia;
  Result.FFimVigencia := AFimVigencia;
end;

end.
