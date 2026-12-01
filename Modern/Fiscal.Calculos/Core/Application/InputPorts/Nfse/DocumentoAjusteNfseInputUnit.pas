unit DocumentoAjusteNfseInputUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/model/input/basecalculo/DocumentoAjusteNfseInput.java

interface

uses
  StringNullableUnit,
  DecimalCalculoUnit;

type
  DocumentoAjusteNfseInput = record
  private
    FTpAjusteBC: string;
    FVAjusteAplic: DecimalCalculo;
    FXTpAjusteBC: StringNullable;
  public
    class function Create(): DocumentoAjusteNfseInput; static;

    property TpAjusteBC: string read FTpAjusteBC write FTpAjusteBC;
    property VAjusteAplic: DecimalCalculo read FVAjusteAplic write FVAjusteAplic;
    property XTpAjusteBC: StringNullable read FXTpAjusteBC write FXTpAjusteBC;
  end;

  DocumentoAjusteNfseInputList = array of DocumentoAjusteNfseInput;

implementation

class function DocumentoAjusteNfseInput.Create: DocumentoAjusteNfseInput;
begin
  Result.FTpAjusteBC := '';
  Result.FVAjusteAplic := DecimalCalculo.Zero;
  Result.FXTpAjusteBC := StringNullable.NullInstance();
end;

end.
