unit RegraAliquotaSimplesEnumUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/api/simplesnacional/enumeration/RegraAliquotaSimplesEnum.java
// A ordem das regras (depois de rgaUnassigned) e a ordem de avaliacao do Java:
// a primeira regra que se aplica decide.

interface

type
  RegraAliquotaSimplesEnum = (
    rgaUnassigned,
    rgaDocumento,
    rgaAtividadeNaoTributada,
    rgaAnexoSemIss,
    rgaIssForaDoSimples,
    rgaAtividadeSemIss,
    rgaIssNaoIncide,
    rgaIsencaoMunicipal,
    rgaIssRetido,
    rgaPadrao
  );

implementation

end.
