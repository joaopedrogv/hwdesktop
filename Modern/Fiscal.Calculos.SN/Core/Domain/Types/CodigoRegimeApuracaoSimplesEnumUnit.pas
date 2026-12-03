unit CodigoRegimeApuracaoSimplesEnumUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/enumeration/CodigoRegimeApuracaoSimplesEnum.java

interface

type
  CodigoRegimeApuracaoSimplesEnum = (
    craSnPleno,
    craSnSublimite,
    craPendente,
    craPendenteSublimite,
    craSomenteReceita,
    // Valor acrescentado para a rejeicao global: regime ainda nao resolvido.
    // Fica no fim para preservar os valores ordinais ja existentes.
    craUnassigned
  );

implementation

end.
