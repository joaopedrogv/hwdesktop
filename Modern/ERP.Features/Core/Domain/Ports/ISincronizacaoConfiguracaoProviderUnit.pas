unit ISincronizacaoConfiguracaoProviderUnit;

interface

uses
  SincronizacaoTypesUnit;

type
  ISincronizacaoConfiguracaoProvider = interface
    ['{8A3D1E4C-5B6F-4C9D-8E7A-3F4B5C6D7E82}']
    function Obter: TConfiguracaoRotinaSincronizacao;
  end;

implementation

end.
