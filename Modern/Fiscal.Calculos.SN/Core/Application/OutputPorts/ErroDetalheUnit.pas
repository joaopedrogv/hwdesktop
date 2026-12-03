unit ErroDetalheUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/shared/exceptionhandler/dto/ErroDetalhe.java
// O campo type (URI do catalogo) e omitido (DA-11).

interface

uses
  CodigoValidacaoSimplesUnit;

type
  ErroDetalhe = record
  private
    FCodigo: CodigoValidacaoSimples;
    FTitulo: string;
    FPonteiro: string;
    FDetalhe: string;
  public
    class function Create(ACodigo: CodigoValidacaoSimples;
      const ATitulo, APonteiro, ADetalhe: string): ErroDetalhe; static;
    // Java: code
    property Codigo: CodigoValidacaoSimples read FCodigo;
    // Java: title
    property Titulo: string read FTitulo;
    // Java: pointer
    property Ponteiro: string read FPonteiro;
    // Java: detail
    property Detalhe: string read FDetalhe;
  end;

  ErroDetalheArray = array of ErroDetalhe;

implementation

class function ErroDetalhe.Create(ACodigo: CodigoValidacaoSimples;
  const ATitulo, APonteiro, ADetalhe: string): ErroDetalhe;
begin
  Result.FCodigo := ACodigo;
  Result.FTitulo := ATitulo;
  Result.FPonteiro := APonteiro;
  Result.FDetalhe := ADetalhe;
end;

end.
