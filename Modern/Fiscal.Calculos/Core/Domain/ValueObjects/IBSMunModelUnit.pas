unit IBSMunModelUnit;

interface

uses
  DiferimentoModelUnit,
  DevolucaoTributosModelUnit,
  ReducaoAliquotaModelUnit,
  TipoComunsUnit;

type
  IBSMunModel = class
  private
    FPIBSMun: Extended;
    FGDif: DiferimentoModel;
    FGDevTrib: DevolucaoTributosModel;
    FGRed: ReducaoAliquotaModel;
    FVIBSMun: Extended;
  public
    constructor Create(
      PIBSMun: Extended;
      const GDif: DiferimentoModel;
      const GDevTrib: DevolucaoTributosModel;
      const GRed: ReducaoAliquotaModel;
      VIBSMun: Extended
    );

    property PIBSMun: Extended read FPIBSMun;
    property GDif: DiferimentoModel read FGDif;
    property GDevTrib: DevolucaoTributosModel read FGDevTrib;
    property GRed: ReducaoAliquotaModel read FGRed;
    property VIBSMun: Extended read FVIBSMun;
  end;

implementation

uses
  DecimalCalculoUnit,
  ArredondamentoCalculoUnit;

{ IBSMunModel }

constructor IBSMunModel.Create(
  PIBSMun: Extended;
  const GDif: DiferimentoModel;
  const GDevTrib: DevolucaoTributosModel;
  const GRed: ReducaoAliquotaModel;
  VIBSMun: Extended
);
var
  valor: DecimalCalculo;
begin
  valor := DecimalCalculo.DeDouble(PIBSMun);
  valor := ArredondamentoCalculo.AliquotaPublicada(valor);
  FPIBSMun := valor.ParaDouble;
  FGDif := GDif;
  FGDevTrib := GDevTrib;
  FGRed := GRed;
  valor := DecimalCalculo.DeDouble(VIBSMun);
  valor := ArredondamentoCalculo.ValorFiscal(valor);
  FVIBSMun := valor.ParaDouble;
end;

end.
