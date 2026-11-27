unit NomenclaturaResultEnumUnit;

interface

type
  NomenclaturaResultEnum = (SEM, NCM, NBS, MISTO, EXCECAO_NCM, EXCECAO_NBS);

function NomenclaturaResultEnumParaTexto(Resultado: NomenclaturaResultEnum): string;

implementation

function NomenclaturaResultEnumParaTexto(Resultado: NomenclaturaResultEnum): string;
begin
  case Resultado of
    NCM: Result := 'NCM';
    NBS: Result := 'NBS';
    MISTO: Result := 'MISTO';
    EXCECAO_NCM: Result := 'EXCECAO_NCM';
    EXCECAO_NBS: Result := 'EXCECAO_NBS';
  else
    Result := 'SEM';
  end;
end;

end.
