unit TotalSimplesDomainUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/output/TotalSimplesDomain.java

interface

uses
  TipoComunsUnit,
  CurrencyNullableUnit,
  ObjetoSimplesDomainUnit;

type
  TotalSimplesDomain = record
  private
    FVRBSNtot: CurrencyNullable;
    FVBC: CurrencyNullable;
    FVIBSSNtot: CurrencyNullable;
    FVIBSSNtotPendSusp: CurrencyNullable;
    FVCBSSNtot: CurrencyNullable;
    FVCBSSNtotPendSusp: CurrencyNullable;
    FTotalIs: CurrencyNullable;
    FTotalTributos: CurrencyNullable;
    FInstance: RecordInstance;
  public
    class function Create(const AVRBSNtot, AVBC, AVIBSSNtot,
      AVIBSSNtotPendSusp, AVCBSSNtot, AVCBSSNtotPendSusp, ATotalIs,
      ATotalTributos: CurrencyNullable): TotalSimplesDomain; static;
    class function NullInstance: TotalSimplesDomain; static;
    // Java: totalizar
    class function Totalizar(
      const AObjetos: ObjetoSimplesDomainArray): TotalSimplesDomain; static;
    function IsNull: Boolean;
    // Java: vRBSNtot
    property VRBSNtot: CurrencyNullable read FVRBSNtot;
    // Java: vBC
    property VBC: CurrencyNullable read FVBC;
    // Java: vIBSSNtot
    property VIBSSNtot: CurrencyNullable read FVIBSSNtot;
    // Java: vIBSSNtotPendSusp
    property VIBSSNtotPendSusp: CurrencyNullable read FVIBSSNtotPendSusp;
    // Java: vCBSSNtot
    property VCBSSNtot: CurrencyNullable read FVCBSSNtot;
    // Java: vCBSSNtotPendSusp
    property VCBSSNtotPendSusp: CurrencyNullable read FVCBSSNtotPendSusp;
    // Java: totalIs
    property TotalIs: CurrencyNullable read FTotalIs;
    property TotalTributos: CurrencyNullable read FTotalTributos;
  end;

implementation

uses
  DecimalCalculoUnit;

type
  TCampoTotal = (ctVRBSNitem, ctVBC, ctVIBSSN, ctVIBSPendSusp,
    ctVCBSSN, ctVCBSPendSusp, ctTotalIs);

function PossuiTribCalc(const AObjetos: ObjetoSimplesDomainArray): Boolean;
var
  I: Integer;
begin
  Result := False;
  for I := 0 to High(AObjetos) do
    if not AObjetos[I].TribCalc.IsNull then
    begin
      Result := True;
      Exit;
    end;
end;

function SomarPresentes(const AObjetos: ObjetoSimplesDomainArray;
  ACampo: TCampoTotal): CurrencyNullable;
var
  Soma: DecimalCalculo;
  Valor: CurrencyNullable;
  Encontrado: Boolean;
  I: Integer;
begin
  Soma := DecimalCalculo.Zero;
  Encontrado := False;
  for I := 0 to High(AObjetos) do
  begin
    if AObjetos[I].TribCalc.IsNull then
      Continue;
    case ACampo of
      ctVRBSNitem:
        Valor := AObjetos[I].TribCalc.VRBSNitem;
      ctVBC:
        Valor := AObjetos[I].TribCalc.VBC;
      ctVIBSSN:
        Valor := AObjetos[I].TribCalc.VIBSSN;
      ctVIBSPendSusp:
        Valor := AObjetos[I].TribCalc.VIBSPendSusp;
      ctVCBSSN:
        Valor := AObjetos[I].TribCalc.VCBSSN;
      ctVCBSPendSusp:
        Valor := AObjetos[I].TribCalc.VCBSPendSusp;
      ctTotalIs:
        if AObjetos[I].TribCalc.ImpostoSeletivo.IsNull then
          Valor := CurrencyNullable.NullInstance
        else
          Valor := AObjetos[I].TribCalc.ImpostoSeletivo.Valor;
    else
      Valor := CurrencyNullable.NullInstance;
    end;
    if Valor.HasValue then
    begin
      Soma := Soma.Somar(DecimalCalculo.DeCurrency(Valor.Value));
      Encontrado := True;
    end;
  end;
  if Encontrado then
    Result := CurrencyNullable.Create(Soma.ParaCurrency)
  else
    Result := CurrencyNullable.NullInstance;
end;

class function TotalSimplesDomain.Create(const AVRBSNtot, AVBC, AVIBSSNtot,
  AVIBSSNtotPendSusp, AVCBSSNtot, AVCBSSNtotPendSusp, ATotalIs,
  ATotalTributos: CurrencyNullable): TotalSimplesDomain;
begin
  Result.FVRBSNtot := AVRBSNtot;
  Result.FVBC := AVBC;
  Result.FVIBSSNtot := AVIBSSNtot;
  Result.FVIBSSNtotPendSusp := AVIBSSNtotPendSusp;
  Result.FVCBSSNtot := AVCBSSNtot;
  Result.FVCBSSNtotPendSusp := AVCBSSNtotPendSusp;
  Result.FTotalIs := ATotalIs;
  Result.FTotalTributos := ATotalTributos;
  Result.FInstance := riNotNull;
end;

class function TotalSimplesDomain.NullInstance: TotalSimplesDomain;
begin
  Result.FVRBSNtot := CurrencyNullable.NullInstance;
  Result.FVBC := CurrencyNullable.NullInstance;
  Result.FVIBSSNtot := CurrencyNullable.NullInstance;
  Result.FVIBSSNtotPendSusp := CurrencyNullable.NullInstance;
  Result.FVCBSSNtot := CurrencyNullable.NullInstance;
  Result.FVCBSSNtotPendSusp := CurrencyNullable.NullInstance;
  Result.FTotalIs := CurrencyNullable.NullInstance;
  Result.FTotalTributos := CurrencyNullable.NullInstance;
  Result.FInstance := riNull;
end;

// Java: totalizar/create (soma apenas os valores presentes de cada campo)
class function TotalSimplesDomain.Totalizar(
  const AObjetos: ObjetoSimplesDomainArray): TotalSimplesDomain;
var
  VIBSSNtot, VCBSSNtot, TotalIs, TotalTributos: CurrencyNullable;
  Soma: DecimalCalculo;
begin
  if not PossuiTribCalc(AObjetos) then
  begin
    Result := NullInstance;
    Exit;
  end;

  VIBSSNtot := SomarPresentes(AObjetos, ctVIBSSN);
  VCBSSNtot := SomarPresentes(AObjetos, ctVCBSSN);
  TotalIs := SomarPresentes(AObjetos, ctTotalIs);
  TotalTributos := CurrencyNullable.NullInstance;
  if VIBSSNtot.HasValue or VCBSSNtot.HasValue or TotalIs.HasValue then
  begin
    Soma := DecimalCalculo.Zero;
    if VIBSSNtot.HasValue then
      Soma := Soma.Somar(DecimalCalculo.DeCurrency(VIBSSNtot.Value));
    if VCBSSNtot.HasValue then
      Soma := Soma.Somar(DecimalCalculo.DeCurrency(VCBSSNtot.Value));
    if TotalIs.HasValue then
      Soma := Soma.Somar(DecimalCalculo.DeCurrency(TotalIs.Value));
    TotalTributos := CurrencyNullable.Create(Soma.ParaCurrency);
  end;

  Result := Create(SomarPresentes(AObjetos, ctVRBSNitem),
    SomarPresentes(AObjetos, ctVBC), VIBSSNtot,
    SomarPresentes(AObjetos, ctVIBSPendSusp), VCBSSNtot,
    SomarPresentes(AObjetos, ctVCBSPendSusp), TotalIs, TotalTributos);
end;

function TotalSimplesDomain.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

end.
