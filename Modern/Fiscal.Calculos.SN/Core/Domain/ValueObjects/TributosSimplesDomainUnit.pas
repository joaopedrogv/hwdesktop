unit TributosSimplesDomainUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/output/TributosSimplesDomain.java
// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/model/output/ImpostoSeletivoSimplesDomain.java

interface

uses
  TipoComunsUnit,
  CurrencyNullableUnit;

type
  ImpostoSeletivoSimplesDomain = record
  private
    FValor: CurrencyNullable;
    FInstance: RecordInstance;
  public
    class function Create(const AValor: CurrencyNullable): ImpostoSeletivoSimplesDomain; static;
    class function NullInstance: ImpostoSeletivoSimplesDomain; static;
    function IsNull: Boolean;
    property Valor: CurrencyNullable read FValor;
  end;

  TributosSimplesDomain = record
  private
    FVRBSNitem: CurrencyNullable;
    FTpRBSN: Integer;
    FTpRBSNDescricao: string;
    FVBC: CurrencyNullable;
    FPIBSSN: CurrencyNullable;
    FVIBSSN: CurrencyNullable;
    FVIBSPendSusp: CurrencyNullable;
    FPCBSSN: CurrencyNullable;
    FVCBSSN: CurrencyNullable;
    FVCBSPendSusp: CurrencyNullable;
    FImpostoSeletivo: ImpostoSeletivoSimplesDomain;
    FTotalItem: CurrencyNullable;
    FInstance: RecordInstance;
  public
    class function Create(const AVRBSNitem: CurrencyNullable;
      ATpRBSN: Integer; const ATpRBSNDescricao: string;
      const AVBC, APIBSSN, AVIBSSN, AVIBSPendSusp, APCBSSN, AVCBSSN,
      AVCBSPendSusp: CurrencyNullable;
      const AImpostoSeletivo: ImpostoSeletivoSimplesDomain;
      const ATotalItem: CurrencyNullable): TributosSimplesDomain; static;
    class function NullInstance: TributosSimplesDomain; static;
    function IsNull: Boolean;
    property VRBSNitem: CurrencyNullable read FVRBSNitem;
    property TpRBSN: Integer read FTpRBSN;
    property TpRBSNDescricao: string read FTpRBSNDescricao;
    property VBC: CurrencyNullable read FVBC;
    property PIBSSN: CurrencyNullable read FPIBSSN;
    property VIBSSN: CurrencyNullable read FVIBSSN;
    property VIBSPendSusp: CurrencyNullable read FVIBSPendSusp;
    property PCBSSN: CurrencyNullable read FPCBSSN;
    property VCBSSN: CurrencyNullable read FVCBSSN;
    property VCBSPendSusp: CurrencyNullable read FVCBSPendSusp;
    // Java: IS
    property ImpostoSeletivo: ImpostoSeletivoSimplesDomain read FImpostoSeletivo;
    property TotalItem: CurrencyNullable read FTotalItem;
  end;

implementation

{ ImpostoSeletivoSimplesDomain }

class function ImpostoSeletivoSimplesDomain.Create(
  const AValor: CurrencyNullable): ImpostoSeletivoSimplesDomain;
begin
  Result.FValor := AValor;
  Result.FInstance := riNotNull;
end;

class function ImpostoSeletivoSimplesDomain.NullInstance: ImpostoSeletivoSimplesDomain;
begin
  Result.FValor := CurrencyNullable.NullInstance;
  Result.FInstance := riNull;
end;

function ImpostoSeletivoSimplesDomain.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

{ TributosSimplesDomain }

class function TributosSimplesDomain.Create(const AVRBSNitem: CurrencyNullable;
  ATpRBSN: Integer; const ATpRBSNDescricao: string;
  const AVBC, APIBSSN, AVIBSSN, AVIBSPendSusp, APCBSSN, AVCBSSN,
  AVCBSPendSusp: CurrencyNullable;
  const AImpostoSeletivo: ImpostoSeletivoSimplesDomain;
  const ATotalItem: CurrencyNullable): TributosSimplesDomain;
begin
  Result.FVRBSNitem := AVRBSNitem;
  Result.FTpRBSN := ATpRBSN;
  Result.FTpRBSNDescricao := ATpRBSNDescricao;
  Result.FVBC := AVBC;
  Result.FPIBSSN := APIBSSN;
  Result.FVIBSSN := AVIBSSN;
  Result.FVIBSPendSusp := AVIBSPendSusp;
  Result.FPCBSSN := APCBSSN;
  Result.FVCBSSN := AVCBSSN;
  Result.FVCBSPendSusp := AVCBSPendSusp;
  Result.FImpostoSeletivo := AImpostoSeletivo;
  Result.FTotalItem := ATotalItem;
  Result.FInstance := riNotNull;
end;

class function TributosSimplesDomain.NullInstance: TributosSimplesDomain;
begin
  Result.FVRBSNitem := CurrencyNullable.NullInstance;
  Result.FTpRBSN := 0;
  Result.FTpRBSNDescricao := '';
  Result.FVBC := CurrencyNullable.NullInstance;
  Result.FPIBSSN := CurrencyNullable.NullInstance;
  Result.FVIBSSN := CurrencyNullable.NullInstance;
  Result.FVIBSPendSusp := CurrencyNullable.NullInstance;
  Result.FPCBSSN := CurrencyNullable.NullInstance;
  Result.FVCBSSN := CurrencyNullable.NullInstance;
  Result.FVCBSPendSusp := CurrencyNullable.NullInstance;
  Result.FImpostoSeletivo := ImpostoSeletivoSimplesDomain.NullInstance;
  Result.FTotalItem := CurrencyNullable.NullInstance;
  Result.FInstance := riNull;
end;

function TributosSimplesDomain.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

end.
