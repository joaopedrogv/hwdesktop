unit AliquotasEfetivasInputUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/input/AliquotasEfetivasInput.java

interface

uses
  TipoComunsUnit,
  BooleanNullableUnit,
  DecimalCalculoNullableUnit;

type
  ParAliquotasInput = record
  private
    FPCBSSN: DecimalCalculoNullable;
    FPIBSSN: DecimalCalculoNullable;
    FInstance: RecordInstance;
  public
    class function Create(const APCBSSN,
      APIBSSN: DecimalCalculoNullable): ParAliquotasInput; static;
    class function NullInstance: ParAliquotasInput; static;
    function IsNull: Boolean;
    // Java: pCBSSN
    property PCBSSN: DecimalCalculoNullable read FPCBSSN;
    // Java: pIBSSN
    property PIBSSN: DecimalCalculoNullable read FPIBSSN;
  end;

  AnexoParUnicoInput = record
  private
    FPCBSSN: DecimalCalculoNullable;
    FPIBSSN: DecimalCalculoNullable;
    FInstance: RecordInstance;
  public
    class function Create(const APCBSSN,
      APIBSSN: DecimalCalculoNullable): AnexoParUnicoInput; static;
    class function NullInstance: AnexoParUnicoInput; static;
    function IsNull: Boolean;
    // Java: pCBSSN
    property PCBSSN: DecimalCalculoNullable read FPCBSSN;
    // Java: pIBSSN
    property PIBSSN: DecimalCalculoNullable read FPIBSSN;
  end;

  AnexoComIssInput = record
  private
    FPCBSSN: DecimalCalculoNullable;
    FPIBSSN: DecimalCalculoNullable;
    FSemRedistribuicaoISS: ParAliquotasInput;
    FInstance: RecordInstance;
  public
    class function Create(const APCBSSN, APIBSSN: DecimalCalculoNullable;
      const ASemRedistribuicaoISS: ParAliquotasInput): AnexoComIssInput; static;
    class function NullInstance: AnexoComIssInput; static;
    function IsNull: Boolean;
    // Java: pCBSSN
    property PCBSSN: DecimalCalculoNullable read FPCBSSN;
    // Java: pIBSSN
    property PIBSSN: DecimalCalculoNullable read FPIBSSN;
    // Java: semRedistribuicaoISS
    property SemRedistribuicaoISS: ParAliquotasInput read FSemRedistribuicaoISS;
  end;

  AliquotasEfetivasInput = record
  private
    FFatorR: BooleanNullable;
    FImpedimentoSublimite: BooleanNullable;
    FAnexoI: AnexoParUnicoInput;
    FAnexoII: AnexoParUnicoInput;
    FAnexoIII: AnexoComIssInput;
    FAnexoIV: AnexoComIssInput;
    FAnexoV: AnexoComIssInput;
    FInstance: RecordInstance;
  public
    class function Create(const AFatorR, AImpedimentoSublimite: BooleanNullable;
      const AAnexoI, AAnexoII: AnexoParUnicoInput;
      const AAnexoIII, AAnexoIV, AAnexoV: AnexoComIssInput): AliquotasEfetivasInput; static;
    class function NullInstance: AliquotasEfetivasInput; static;
    function IsNull: Boolean;
    property FatorR: BooleanNullable read FFatorR;
    property ImpedimentoSublimite: BooleanNullable read FImpedimentoSublimite;
    property AnexoI: AnexoParUnicoInput read FAnexoI;
    property AnexoII: AnexoParUnicoInput read FAnexoII;
    property AnexoIII: AnexoComIssInput read FAnexoIII;
    property AnexoIV: AnexoComIssInput read FAnexoIV;
    property AnexoV: AnexoComIssInput read FAnexoV;
  end;

implementation

{ ParAliquotasInput }

class function ParAliquotasInput.Create(const APCBSSN,
  APIBSSN: DecimalCalculoNullable): ParAliquotasInput;
begin
  Result.FPCBSSN := APCBSSN;
  Result.FPIBSSN := APIBSSN;
  Result.FInstance := riNotNull;
end;

class function ParAliquotasInput.NullInstance: ParAliquotasInput;
begin
  Result.FPCBSSN := DecimalCalculoNullable.Nulo;
  Result.FPIBSSN := DecimalCalculoNullable.Nulo;
  Result.FInstance := riNull;
end;

function ParAliquotasInput.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

{ AnexoParUnicoInput }

class function AnexoParUnicoInput.Create(const APCBSSN,
  APIBSSN: DecimalCalculoNullable): AnexoParUnicoInput;
begin
  Result.FPCBSSN := APCBSSN;
  Result.FPIBSSN := APIBSSN;
  Result.FInstance := riNotNull;
end;

class function AnexoParUnicoInput.NullInstance: AnexoParUnicoInput;
begin
  Result.FPCBSSN := DecimalCalculoNullable.Nulo;
  Result.FPIBSSN := DecimalCalculoNullable.Nulo;
  Result.FInstance := riNull;
end;

function AnexoParUnicoInput.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

{ AnexoComIssInput }

class function AnexoComIssInput.Create(const APCBSSN,
  APIBSSN: DecimalCalculoNullable;
  const ASemRedistribuicaoISS: ParAliquotasInput): AnexoComIssInput;
begin
  Result.FPCBSSN := APCBSSN;
  Result.FPIBSSN := APIBSSN;
  Result.FSemRedistribuicaoISS := ASemRedistribuicaoISS;
  Result.FInstance := riNotNull;
end;

class function AnexoComIssInput.NullInstance: AnexoComIssInput;
begin
  Result.FPCBSSN := DecimalCalculoNullable.Nulo;
  Result.FPIBSSN := DecimalCalculoNullable.Nulo;
  Result.FSemRedistribuicaoISS := ParAliquotasInput.NullInstance;
  Result.FInstance := riNull;
end;

function AnexoComIssInput.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

{ AliquotasEfetivasInput }

class function AliquotasEfetivasInput.Create(const AFatorR,
  AImpedimentoSublimite: BooleanNullable;
  const AAnexoI, AAnexoII: AnexoParUnicoInput;
  const AAnexoIII, AAnexoIV, AAnexoV: AnexoComIssInput): AliquotasEfetivasInput;
begin
  Result.FFatorR := AFatorR;
  Result.FImpedimentoSublimite := AImpedimentoSublimite;
  Result.FAnexoI := AAnexoI;
  Result.FAnexoII := AAnexoII;
  Result.FAnexoIII := AAnexoIII;
  Result.FAnexoIV := AAnexoIV;
  Result.FAnexoV := AAnexoV;
  Result.FInstance := riNotNull;
end;

class function AliquotasEfetivasInput.NullInstance: AliquotasEfetivasInput;
begin
  Result.FFatorR := BooleanNullable.NullInstance;
  Result.FImpedimentoSublimite := BooleanNullable.NullInstance;
  Result.FAnexoI := AnexoParUnicoInput.NullInstance;
  Result.FAnexoII := AnexoParUnicoInput.NullInstance;
  Result.FAnexoIII := AnexoComIssInput.NullInstance;
  Result.FAnexoIV := AnexoComIssInput.NullInstance;
  Result.FAnexoV := AnexoComIssInput.NullInstance;
  Result.FInstance := riNull;
end;

function AliquotasEfetivasInput.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

end.
