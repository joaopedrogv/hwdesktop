unit IExecutorSincronizacaoUnit;

interface

uses
  SincronizacaoTypesUnit;

type
  IExecutorSincronizacao = interface
    ['{9B4E2F5D-6C7A-4D8E-9F8B-4A5C6D7E8F93}']
    function Executar(const AModo: TModoSincronizacao):
      TResultadoSincronizacao;
  end;

implementation

end.
