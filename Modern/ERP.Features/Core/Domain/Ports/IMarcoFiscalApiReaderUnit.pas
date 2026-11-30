unit IMarcoFiscalApiReaderUnit;

interface

uses
  MarcoFiscalEtdUnit,
  MarcoFiscalTypesUnit;

type
  IMarcoFiscalApiReader = interface
    ['{7F5B0E2C-4A1D-4C7E-9D4B-2F6A8C1E3B90}']
    procedure Configurar(const ABaseUrl, AToken, ADatabase: string);
    function ObterMarcosFiscais(
      const AUltimoRelogioLogico: RelogioLogico
    ): MarcosFiscaisEtd;
  end;

implementation

end.
