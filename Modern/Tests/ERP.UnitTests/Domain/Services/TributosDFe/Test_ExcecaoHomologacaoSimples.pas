unit Test_ExcecaoHomologacaoSimples;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  MarcoFiscalTypesUnit,
  ExcecaoHomologacaoSimplesUnit;

type
  [TestFixture]
  TTestExcecaoHomologacaoSimples = class
  public
    [Test]
    procedure DeveUsarDataDoDocumentoEmProducaoAntesDe2027;
    [Test]
    procedure DeveUsarDataDoDocumentoEmProducaoDepoisDe2027;
    [Test]
    procedure DeveUsarInicioDaTributacaoEmHomologacaoAntesDe2027;
    [Test]
    procedure DeveUsarDataDoDocumentoEmHomologacaoDepoisDe2027;
  end;

implementation

procedure TTestExcecaoHomologacaoSimples.DeveUsarDataDoDocumentoEmProducaoAntesDe2027;
begin
  Assert.AreEqual(EncodeDate(2026, 6, 1),
    DataReferenciaParametrizacaoSN(EncodeDate(2026, 6, 1),
      AmbienteExecucao.Producao));
end;

procedure TTestExcecaoHomologacaoSimples.DeveUsarDataDoDocumentoEmProducaoDepoisDe2027;
begin
  Assert.AreEqual(EncodeDate(2027, 2, 1),
    DataReferenciaParametrizacaoSN(EncodeDate(2027, 2, 1),
      AmbienteExecucao.Producao));
end;

procedure TTestExcecaoHomologacaoSimples.DeveUsarInicioDaTributacaoEmHomologacaoAntesDe2027;
begin
  Assert.AreEqual(EncodeDate(2027, 1, 1),
    DataReferenciaParametrizacaoSN(EncodeDate(2026, 12, 15),
      AmbienteExecucao.Homologacao));
end;

procedure TTestExcecaoHomologacaoSimples.DeveUsarDataDoDocumentoEmHomologacaoDepoisDe2027;
begin
  Assert.AreEqual(EncodeDate(2027, 3, 10),
    DataReferenciaParametrizacaoSN(EncodeDate(2027, 3, 10),
      AmbienteExecucao.Homologacao));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestExcecaoHomologacaoSimples);

end.
