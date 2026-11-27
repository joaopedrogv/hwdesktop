unit Teste_TipoDfeEtd;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  TipoDfeEtdUnit,
  IntegerNullableUnit,
  DateAndTimeNullableUnit;

type
  [TestFixture]
  TTeste_TipoDfeEtd = class
  public
    [Test]
    procedure teste_CreateEtd_FlagsPadraoFalse;
    [Test]
    procedure teste_CreateEtd_FlagsInformadas;
    [Test]
    procedure teste_CreateEtd_NaoEhNulo;
    [Test]
    procedure teste_NullInstance_EhNulo;
    [Test]
    procedure teste_NullInstance_TipoNulo;
  end;

implementation

function CriarTipoDfe(const APermiteNcmZero, APossuiTratamento: Boolean): TipoDfeEtd;
begin
  Result := TipoDfeEtd.CreateEtd(
    10,
    IntegerNullable.Create(55),
    'NFE',
    'Nota Fiscal Eletronica',
    EncodeDate(2020, 1, 1),
    DateNullable.NullInstance(),
    APermiteNcmZero,
    APossuiTratamento
  );
end;

procedure TTeste_TipoDfeEtd.teste_CreateEtd_FlagsPadraoFalse;
var
  tipoDfe: TipoDfeEtd;
begin
  tipoDfe := TipoDfeEtd.CreateEtd(
    10,
    IntegerNullable.Create(55),
    'NFE',
    'Nota Fiscal Eletronica',
    EncodeDate(2020, 1, 1),
    DateNullable.NullInstance());

  Assert.IsFalse(tipoDfe.PermiteNcmZero, 'permiteNcmZero deve ser False por padrao');
  Assert.IsFalse(tipoDfe.PossuiTratamento, 'possuiTratamento deve ser False por padrao');
end;

procedure TTeste_TipoDfeEtd.teste_CreateEtd_FlagsInformadas;
var
  tipoDfe: TipoDfeEtd;
begin
  tipoDfe := TipoDfeEtd.CreateEtd(
    11,
    IntegerNullable.Create(65),
    'NFCE',
    'Nota Fiscal de Consumidor Eletronica',
    EncodeDate(2020, 1, 1),
    DateNullable.NullInstance(),
    True,
    True
  );

  Assert.IsTrue(tipoDfe.PermiteNcmZero, 'permiteNcmZero informado deve ser preservado');
  Assert.IsTrue(tipoDfe.PossuiTratamento, 'possuiTratamento informado deve ser preservado');
  Assert.AreEqual(11, tipoDfe.Id);
  Assert.AreEqual(65, tipoDfe.Tipo.Value);
  Assert.AreEqual('NFCE', tipoDfe.Sigla);
end;

procedure TTeste_TipoDfeEtd.teste_CreateEtd_NaoEhNulo;
var
  tipoDfe: TipoDfeEtd;
begin
  tipoDfe := CriarTipoDfe(False, True);

  Assert.IsFalse(tipoDfe.IsNull());
end;

procedure TTeste_TipoDfeEtd.teste_NullInstance_EhNulo;
var
  tipoDfe: TipoDfeEtd;
begin
  tipoDfe := TipoDfeEtd.NullInstance();

  Assert.IsTrue(tipoDfe.IsNull());
end;

procedure TTeste_TipoDfeEtd.teste_NullInstance_TipoNulo;
var
  tipoDfe: TipoDfeEtd;
begin
  tipoDfe := TipoDfeEtd.NullInstance();

  Assert.IsTrue(tipoDfe.Tipo.IsNull);
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_TipoDfeEtd);

end.