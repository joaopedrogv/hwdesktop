unit IResolverRegraFiscalIsServiceUnit;

interface

uses
  ResolverRegraFiscalIsTypesUnit;

type
  IResolverRegraFiscalIsService = interface
    ['{B6E1D3A4-7C52-4F08-9A3E-1D5C8B2F6E47}']
    function Executar(const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsResult;
    function Analisar(const Input: ResolverRegraFiscalIsInput): ResolverRegraFiscalIsAnalise;
  end;

implementation

end.
