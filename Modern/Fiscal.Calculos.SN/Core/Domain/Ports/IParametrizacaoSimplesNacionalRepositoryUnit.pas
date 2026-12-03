unit IParametrizacaoSimplesNacionalRepositoryUnit;

// Java: sem classe correspondente; Port A da parametrizacao oficial do Simples

interface

uses
  ParametrizacaoSimplesNacionalUnit;

type
  IParametrizacaoSimplesNacionalRepository = interface
    ['{6C1E2B57-1D4A-4C8F-9E33-2A7B5D9F4C10}']
    // Devolve todas as linhas da carga, com todas as vigencias.
    function Carregar: ParametrizacaoSimplesNacional;
  end;

implementation

end.
