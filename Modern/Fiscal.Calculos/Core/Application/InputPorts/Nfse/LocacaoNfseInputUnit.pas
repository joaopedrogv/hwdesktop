unit LocacaoNfseInputUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/model/input/basecalculo/LocacaoNfseInput.java

interface

uses
  TipoComunsUnit,
  DecimalCalculoUnit;

type
  LocacaoNfseInput = record
  private
    FInstance: RecordInstance;
    FPCopropriedade: DecimalCalculo;
    FVTotOper: DecimalCalculo;
    FVDescIncondTot: DecimalCalculo;
    FSomaAjustesLocImoveis: DecimalCalculo;
  public
    class function Create(): LocacaoNfseInput; static;
    class function NullInstance(): LocacaoNfseInput; static;
    function IsNull(): Boolean;

    property PCopropriedade: DecimalCalculo
      read FPCopropriedade write FPCopropriedade;
    property VTotOper: DecimalCalculo read FVTotOper write FVTotOper;
    property VDescIncondTot: DecimalCalculo
      read FVDescIncondTot write FVDescIncondTot;
    property SomaAjustesLocImoveis: DecimalCalculo
      read FSomaAjustesLocImoveis write FSomaAjustesLocImoveis;
  end;

implementation

class function LocacaoNfseInput.Create: LocacaoNfseInput;
begin
  Result.FInstance := riNotNull;
  Result.FPCopropriedade := DecimalCalculo.Zero;
  Result.FVTotOper := DecimalCalculo.Zero;
  Result.FVDescIncondTot := DecimalCalculo.Zero;
  Result.FSomaAjustesLocImoveis := DecimalCalculo.Zero;
end;

class function LocacaoNfseInput.NullInstance: LocacaoNfseInput;
begin
  Result := LocacaoNfseInput.Create();
  Result.FInstance := riNull;
end;

function LocacaoNfseInput.IsNull: Boolean;
begin
  Result := FInstance <> riNotNull;
end;

end.
