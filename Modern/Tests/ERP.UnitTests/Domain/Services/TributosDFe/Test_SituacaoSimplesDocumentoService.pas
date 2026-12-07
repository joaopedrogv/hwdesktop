unit Test_SituacaoSimplesDocumentoService;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  RegimeSimplesTypesUnit,
  ValidacaoOutputUnit,
  SituacaoSimplesDocumentoTypesUnit,
  SituacaoSimplesDocumentoServiceUnit;

type
  [TestFixture]
  TTestSituacaoSimplesDocumentoService = class
  public
    [Test]
    procedure DeveRetornarS0ParaCrt1SemRegistroAntesDoMarcoEmProducao;
    [Test]
    procedure DeveRetornarS2ParaCrt1SemRegistroDepoisDoMarcoEmHomologacao;
    [Test]
    procedure DeveRetornarS3ParaCrt2SemRegistroDepoisDoMarcoEmHomologacao;
    [Test]
    procedure DeveRetornarS1ParaCrt1ComRegimeRegular;
    [Test]
    procedure DeveRetornarS1ParaCrt2ComRegimeRegular;
    [Test]
    procedure DeveRetornarS2ParaCrt1ComApuracaoNoDas;
    [Test]
    procedure DeveRetornarS3ParaCrt2ComApuracaoCbsNoDas;
    [Test]
    procedure DeveRetornarS8ParaCrt4;
    [Test]
    procedure DeveRetornarS7ParaCrt3SemRegistro;
    [Test]
    procedure DeveRetornarS4ParaCrt3PendenteCrt1;
    [Test]
    procedure DeveRetornarS5ParaCrt3PendenteCrt2;
    [Test]
    procedure DeveRetornarS6ParaCrt3PendenteComRegimeRegular;
    [Test]
    procedure DeveRetornarS0ParaCrt1ComRegistroAntesDe2027EmProducao;
    [Test]
    procedure DeveRetornarS7ParaCrt3ComRegistroAntesDe2027EmProducao;
    [Test]
    procedure DeveRetornarS0ParaCrt3AntesDe2026;
    [Test]
    procedure DeveRetornarS0ParaCrt1Em2025ComRegistro;
    [Test]
    procedure DeveRetornarS7ParaRegimeSimplesNaoAplicavelEm2026;
    [Test]
    procedure DeveRetornarS0ParaRegimeSimplesNaoAplicavelEm2025;
    [Test]
    procedure DeveRetornarSemRtcParaCrt4QuandoRegimeNaoAplicavel;
    [Test]
    procedure DeveValidarCrt1ComTipo2;
    [Test]
    procedure DeveValidarCrt2ComTipo3;
    [Test]
    procedure DeveValidarCrt3ComTipoNaoInformado;
    [Test]
    procedure DeveValidarCrt3ComTipo1;
    [Test]
    procedure DeveValidarCrt1ComApuracao2;
    [Test]
    procedure DeveValidarCrt2ComApuracao1;
    [Test]
    procedure DeveValidarTipo1ComApuracao1;
    [Test]
    procedure DeveValidarTipo2ComApuracao2;
    [Test]
    procedure DeveValidarCrtInvalido;
  end;

implementation

const
  DATA_2026 = 46023; // 2026-01-15
  DATA_2027_02 = 46423; // 2027-02-15


procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt1SemRegistroAntesDoMarcoEmProducao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2026, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
  Assert.IsTrue(R.RegApIbsCbsSN.IsNull);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS2ParaCrt1SemRegistroDepoisDoMarcoEmHomologacao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2026, 12, 15), True, True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
  Assert.AreEqual(1, R.RegApIbsCbsSN.Value);
  Assert.AreEqual(Ord(trisNaoInformado), Ord(R.TpRegimeIbsCbsEsperado));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS3ParaCrt2SemRegistroDepoisDoMarcoEmHomologacao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2026, 12, 15), True, True, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnSublimite), Ord(R.Situacao));
  Assert.AreEqual(2, R.RegApIbsCbsSN.Value);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS1ParaCrt1ComRegimeRegular;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasAmbosRegulares,
    trisSnRegimeRegular, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnRegimeRegular), Ord(R.Situacao));
  Assert.AreEqual(3, R.RegApIbsCbsSN.Value);
  Assert.AreEqual(Ord(trisSnRegimeRegular), Ord(R.TpRegimeIbsCbsEsperado));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS1ParaCrt2ComRegimeRegular;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, rasAmbosRegulares,
    trisSnRegimeRegular, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnRegimeRegular), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS2ParaCrt1ComApuracaoNoDas;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnPleno), Ord(R.Situacao));
  Assert.AreEqual(1, R.RegApIbsCbsSN.Value);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS3ParaCrt2ComApuracaoCbsNoDas;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, rasCbsNoDASIbsRegular,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSnSublimite), Ord(R.Situacao));
  Assert.AreEqual(2, R.RegApIbsCbsSN.Value);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS8ParaCrt4;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(4, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS7ParaCrt3SemRegistro;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2026, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdRegimeNormal), Ord(R.Situacao));
  Assert.AreEqual(3, R.RegApIbsCbsSN.Value);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS4ParaCrt3PendenteCrt1;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasIbsCbsNoDAS,
    trisPendenteCrt1, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdPendenteCrt1), Ord(R.Situacao));
  Assert.AreEqual(1, R.RegApIbsCbsSN.Value);
  Assert.AreEqual(Ord(trisPendenteCrt1), Ord(R.TpRegimeIbsCbsEsperado));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS5ParaCrt3PendenteCrt2;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasCbsNoDASIbsRegular,
    trisPendenteCrt2, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdPendenteCrt2), Ord(R.Situacao));
  Assert.AreEqual(2, R.RegApIbsCbsSN.Value);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS6ParaCrt3PendenteComRegimeRegular;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasAmbosRegulares,
    trisPendenteRegimeRegular, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdPendenteRegimeRegular), Ord(R.Situacao));
  Assert.AreEqual(3, R.RegApIbsCbsSN.Value);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt1ComRegistroAntesDe2027EmProducao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2026, 6, 1), True, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS7ParaCrt3ComRegistroAntesDe2027EmProducao;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasIbsCbsNoDAS,
    trisPendenteCrt1, EncodeDate(2026, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdRegimeNormal), Ord(R.Situacao));
  Assert.AreEqual(3, R.RegApIbsCbsSN.Value);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt3AntesDe2026;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasIbsCbsNoDAS,
    trisPendenteCrt1, EncodeDate(2025, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaCrt1Em2025ComRegistro;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2025, 6, 1), False, False, True, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS7ParaRegimeSimplesNaoAplicavelEm2026;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasAmbosRegulares,
    trisSnRegimeRegular, EncodeDate(2026, 6, 1), False, False, False, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdRegimeNormal), Ord(R.Situacao));
  Assert.IsTrue(R.RegApIbsCbsSN.IsNull);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarSemRtcParaCrt4QuandoRegimeNaoAplicavel;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(4, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, False, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
  Assert.IsTrue(R.RegApIbsCbsSN.IsNull);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveRetornarS0ParaRegimeSimplesNaoAplicavelEm2025;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasAmbosRegulares,
    trisSnRegimeRegular, EncodeDate(2025, 6, 1), False, False, False, V);
  Assert.IsTrue(V.IsValid);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt1ComTipo2;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisPendenteCrt1, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('Para CRT 1', V.Validacoes[0].Detalhe) > 0);
  Assert.AreEqual(Ord(ssdSemRtc), Ord(R.Situacao));
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt2ComTipo3;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, rasCbsNoDASIbsRegular,
    trisPendenteCrt2, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('Para CRT 2', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt3ComTipoNaoInformado;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT 3', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt3ComTipo1;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasAmbosRegulares,
    trisSnRegimeRegular, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT 3', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt1ComApuracao2;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasCbsNoDASIbsRegular,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT 1', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrt2ComApuracao1;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(2, True, rasIbsCbsNoDAS,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT 2', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarTipo1ComApuracao1;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(1, True, rasIbsCbsNoDAS,
    trisSnRegimeRegular, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('incompatível', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarTipo2ComApuracao2;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(3, True, rasCbsNoDASIbsRegular,
    trisPendenteCrt1, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('incompatível', V.Validacoes[0].Detalhe) > 0);
end;

procedure TTestSituacaoSimplesDocumentoService.DeveValidarCrtInvalido;
var
  R: ResultadoSituacaoSimplesDocumento;
  V: ValidacaoOutput;
begin
  R := SituacaoSimplesDocumentoService.Determinar(9, False, rasNaoDefinido,
    trisNaoInformado, EncodeDate(2027, 2, 15), True, False, True, V);
  Assert.IsFalse(V.IsValid);
  Assert.IsTrue(Pos('CRT', V.Validacoes[0].Detalhe) > 0);
end;

initialization
  TDUnitX.RegisterTestFixture(TTestSituacaoSimplesDocumentoService);

end.
