unit Teste_TributacaoCompraGovernamentalModel;

interface

uses
  DUnitX.TestFramework,
  TributacaoCompraGovernamentalModelUnit,
  CurrencyNullableUnit,
  TipoEnteGovernamentalEnumUnit;

type
  [TestFixture]
  TTest_TributacaoCompraGovernamentalModel = class
  public
    [Test]
    procedure teste_GetValoresEfetivos_AntesDe2027_SemRateio;

    [Test]
    procedure teste_GetValoresEfetivos_Uniao_ValorPelaAliquotaPublicada;

    [Test]
    procedure teste_GetValoresEfetivos_TransferenciaCBS_CedeArredondaRecebeDiferenca;

    [Test]
    procedure teste_GetValoresEfetivos_Estado_RecebeTambemIbsMunicipio;

    [Test]
    procedure teste_GetValoresEfetivos_CenariosPorAno;

    [Test]
    procedure teste_GetValoresEfetivos_EnteNulo_RetornaNulo;

    [Test]
    procedure teste_ZerarValores_ZeraTodosCampos;

    [Test]
    procedure teste_GetValoresEfetivos_DataNula_LancaExcecao;

    [Test]
    procedure teste_GetValoresEfetivos_TransferenciaNula_LancaExcecao;
  end;

implementation

uses
  System.SysUtils;

type
  TCenarioCompraGovAno = record
    Ano: Integer;
    Transferencia: Currency;
    UniaoValorCBS: Currency;
    EstadoAliquotaCBS: Currency;
    EstadoValorCBS: Currency;
    EstadoAliquotaIBSUF: Currency;
    EstadoValorIBSUF: Currency;
    MunicipioAliquotaCBS: Currency;
    MunicipioValorCBS: Currency;
    MunicipioAliquotaIBSMun: Currency;
    MunicipioValorIBSMun: Currency;
  end;

const
  // Base 1000 e aliquotas 20% (CBS), 10% (IBS UF) e 5% (IBS Mun); espelho de
  // cenariosUniaoPorAno, cenariosEstadoPorAno e cenariosMunicipioPorAno.
  CENARIOS_POR_ANO: array[0..6] of TCenarioCompraGovAno = (
    (Ano: 2027; Transferencia: 0; UniaoValorCBS: 350;
     EstadoAliquotaCBS: 20; EstadoValorCBS: 200; EstadoAliquotaIBSUF: 15; EstadoValorIBSUF: 150;
     MunicipioAliquotaCBS: 20; MunicipioValorCBS: 200; MunicipioAliquotaIBSMun: 15; MunicipioValorIBSMun: 150),
    (Ano: 2028; Transferencia: 0; UniaoValorCBS: 350;
     EstadoAliquotaCBS: 20; EstadoValorCBS: 200; EstadoAliquotaIBSUF: 15; EstadoValorIBSUF: 150;
     MunicipioAliquotaCBS: 20; MunicipioValorCBS: 200; MunicipioAliquotaIBSMun: 15; MunicipioValorIBSMun: 150),
    (Ano: 2029; Transferencia: 10; UniaoValorCBS: 350;
     EstadoAliquotaCBS: 18; EstadoValorCBS: 180; EstadoAliquotaIBSUF: 17; EstadoValorIBSUF: 170;
     MunicipioAliquotaCBS: 18; MunicipioValorCBS: 180; MunicipioAliquotaIBSMun: 17; MunicipioValorIBSMun: 170),
    (Ano: 2030; Transferencia: 20; UniaoValorCBS: 350;
     EstadoAliquotaCBS: 16; EstadoValorCBS: 160; EstadoAliquotaIBSUF: 19; EstadoValorIBSUF: 190;
     MunicipioAliquotaCBS: 16; MunicipioValorCBS: 160; MunicipioAliquotaIBSMun: 19; MunicipioValorIBSMun: 190),
    (Ano: 2031; Transferencia: 30; UniaoValorCBS: 350;
     EstadoAliquotaCBS: 14; EstadoValorCBS: 140; EstadoAliquotaIBSUF: 21; EstadoValorIBSUF: 210;
     MunicipioAliquotaCBS: 14; MunicipioValorCBS: 140; MunicipioAliquotaIBSMun: 21; MunicipioValorIBSMun: 210),
    (Ano: 2032; Transferencia: 40; UniaoValorCBS: 350;
     EstadoAliquotaCBS: 12; EstadoValorCBS: 120; EstadoAliquotaIBSUF: 23; EstadoValorIBSUF: 230;
     MunicipioAliquotaCBS: 12; MunicipioValorCBS: 120; MunicipioAliquotaIBSMun: 23; MunicipioValorIBSMun: 230),
    (Ano: 2033; Transferencia: 100; UniaoValorCBS: 350;
     EstadoAliquotaCBS: 0; EstadoValorCBS: 0; EstadoAliquotaIBSUF: 35; EstadoValorIBSUF: 350;
     MunicipioAliquotaCBS: 0; MunicipioValorCBS: 0; MunicipioAliquotaIBSMun: 35; MunicipioValorIBSMun: 350)
  );

{ TTest_TributacaoCompraGovernamentalModel }

function CriarBase: TributacaoCompraGovernamentalModel;
begin
  // PAliqIBSUF=10, VTribIBSUF=100, PAliqIBSMun=5, VTribIBSMun=50, PAliqCBS=20, VTribCBS=200
  Result := TributacaoCompraGovernamentalModel.Create(10, 100, 5, 50, 20, 200);
end;

function SomarPercentuais(const Efetivo: TributacaoCompraGovernamentalModel): Double;
begin
  Result := Efetivo.PAliqCBS + Efetivo.PAliqIBSUF + Efetivo.PAliqIBSMun;
end;

procedure Verificar(
  const Efetivo: TributacaoCompraGovernamentalModel;
  PAliqCBS, VTribCBS, PAliqIBSUF, VTribIBSUF, PAliqIBSMun, VTribIBSMun: Double
);
begin
  Assert.IsFalse(Efetivo.IsNull(), 'Resultado nao deve ser nulo');
  Assert.AreEqual(PAliqCBS, Efetivo.PAliqCBS, 0.0001, 'pAliqCBS');
  Assert.AreEqual(VTribCBS, Efetivo.VTribCBS, 0.0001, 'vTribCBS');
  Assert.AreEqual(PAliqIBSUF, Efetivo.PAliqIBSUF, 0.0001, 'pAliqIBSUF');
  Assert.AreEqual(VTribIBSUF, Efetivo.VTribIBSUF, 0.0001, 'vTribIBSUF');
  Assert.AreEqual(PAliqIBSMun, Efetivo.PAliqIBSMun, 0.0001, 'pAliqIBSMun');
  Assert.AreEqual(VTribIBSMun, Efetivo.VTribIBSMun, 0.0001, 'vTribIBSMun');
end;

procedure TTest_TributacaoCompraGovernamentalModel.teste_GetValoresEfetivos_AntesDe2027_SemRateio;
var
  efetivo: TributacaoCompraGovernamentalModel;
begin
  efetivo := CriarBase.GetValoresEfetivos(
    tegEstado, CurrencyNullable.Create(25), EncodeDate(2026, 12, 31), 1000
  );

  Verificar(efetivo, 20, 200, 10, 100, 5, 50);
end;

procedure TTest_TributacaoCompraGovernamentalModel.teste_GetValoresEfetivos_Uniao_ValorPelaAliquotaPublicada;
var
  detalhe, efetivo: TributacaoCompraGovernamentalModel;
begin
  // Base 12,00; CBS 8,80% (1,06), IBS UF 0,05% e IBS Mun 0,05% (0,01 cada). O detalhe
  // soma 1,08; o grupo principal e 12,00 x 8,90% = 1,068 -> 1,07.
  detalhe := TributacaoCompraGovernamentalModel.Create(0.05, 0.01, 0.05, 0.01, 8.80, 1.06);

  efetivo := detalhe.GetValoresEfetivos(
    tegUniao, CurrencyNullable.Create(0), EncodeDate(2027, 3, 15), 12
  );

  Verificar(efetivo, 8.90, 1.07, 0, 0, 0, 0);
end;

procedure TTest_TributacaoCompraGovernamentalModel.teste_GetValoresEfetivos_TransferenciaCBS_CedeArredondaRecebeDiferenca;
var
  detalhe, estado, municipio: TributacaoCompraGovernamentalModel;
begin
  // CBS 1,2345% com transferencia de 10%: fica 1,11105 -> 1,1110 (meio para o par).
  // Quem recebe fecha pela diferenca (0,1235), preservando a soma das aliquotas.
  detalhe := TributacaoCompraGovernamentalModel.Create(0, 0, 0, 0, 1.2345, 0);

  estado := detalhe.GetValoresEfetivos(
    tegEstado, CurrencyNullable.Create(10), EncodeDate(2029, 1, 1), 1000
  );
  Verificar(estado, 1.1110, 11.11, 0.1235, 1.24, 0, 0);
  Assert.AreEqual(1.2345, SomarPercentuais(estado), 0.0001, 'Soma das aliquotas do Estado');

  municipio := detalhe.GetValoresEfetivos(
    tegMunicipio, CurrencyNullable.Create(10), EncodeDate(2029, 1, 1), 1000
  );
  Verificar(municipio, 1.1110, 11.11, 0, 0, 0.1235, 1.24);
  Assert.AreEqual(1.2345, SomarPercentuais(municipio), 0.0001, 'Soma das aliquotas do Municipio');
end;

procedure TTest_TributacaoCompraGovernamentalModel.teste_GetValoresEfetivos_Estado_RecebeTambemIbsMunicipio;
var
  detalhe, efetivo: TributacaoCompraGovernamentalModel;
begin
  // Detalhe com reducao de 60%: CBS 3,5249; IBS UF 2,9333; IBS Mun 0,4938; base 1.234,57.
  detalhe := TributacaoCompraGovernamentalModel.Create(2.9333, 0, 0.4938, 0, 3.5249, 0);

  efetivo := detalhe.GetValoresEfetivos(
    tegEstado, CurrencyNullable.Create(10), EncodeDate(2029, 1, 1), 1234.57
  );

  // CBS: 3,5249 x 0,9 = 3,17241 -> 3,1724; IBS UF: 6,9520 - 3,1724 = 3,7796
  Verificar(efetivo, 3.1724, 39.17, 3.7796, 46.66, 0, 0);
  Assert.AreEqual(SomarPercentuais(detalhe), SomarPercentuais(efetivo), 0.0001,
    'A soma das aliquotas deve ser preservada');
end;

procedure TTest_TributacaoCompraGovernamentalModel.teste_GetValoresEfetivos_CenariosPorAno;
var
  indice: Integer;
  cenario: TCenarioCompraGovAno;
  base: TributacaoCompraGovernamentalModel;
  transferencia: Currency;
  dataFatoGerador: TDate;
begin
  base := CriarBase;
  for indice := Low(CENARIOS_POR_ANO) to High(CENARIOS_POR_ANO) do
  begin
    cenario := CENARIOS_POR_ANO[indice];
    dataFatoGerador := EncodeDate(cenario.Ano, 1, 1);
    transferencia := cenario.Transferencia;

    Verificar(
      base.GetValoresEfetivos(tegUniao, CurrencyNullable.Create(transferencia), dataFatoGerador, 1000),
      35, cenario.UniaoValorCBS, 0, 0, 0, 0);

    Verificar(
      base.GetValoresEfetivos(tegEstado, CurrencyNullable.Create(transferencia), dataFatoGerador, 1000),
      cenario.EstadoAliquotaCBS, cenario.EstadoValorCBS,
      cenario.EstadoAliquotaIBSUF, cenario.EstadoValorIBSUF, 0, 0);

    Verificar(
      base.GetValoresEfetivos(tegDistritoFederal, CurrencyNullable.Create(transferencia), dataFatoGerador, 1000),
      cenario.EstadoAliquotaCBS, cenario.EstadoValorCBS,
      cenario.EstadoAliquotaIBSUF, cenario.EstadoValorIBSUF, 0, 0);

    Verificar(
      base.GetValoresEfetivos(tegMunicipio, CurrencyNullable.Create(transferencia), dataFatoGerador, 1000),
      cenario.MunicipioAliquotaCBS, cenario.MunicipioValorCBS,
      0, 0, cenario.MunicipioAliquotaIBSMun, cenario.MunicipioValorIBSMun);

    Verificar(
      base.GetValoresEfetivos(tegConsorcioPublico, CurrencyNullable.Create(transferencia), dataFatoGerador, 1000),
      cenario.MunicipioAliquotaCBS, cenario.MunicipioValorCBS,
      0, 0, cenario.MunicipioAliquotaIBSMun, cenario.MunicipioValorIBSMun);

    Verificar(
      base.GetValoresEfetivos(tegComiteGestorIbs, CurrencyNullable.Create(transferencia), dataFatoGerador, 1000),
      cenario.MunicipioAliquotaCBS, cenario.MunicipioValorCBS,
      0, 0, cenario.MunicipioAliquotaIBSMun, cenario.MunicipioValorIBSMun);
  end;
end;

procedure TTest_TributacaoCompraGovernamentalModel.teste_GetValoresEfetivos_EnteNulo_RetornaNulo;
var
  efetivo: TributacaoCompraGovernamentalModel;
begin
  efetivo := CriarBase.GetValoresEfetivos(
    tegUnassigned, CurrencyNullable.Create(25), EncodeDate(2027, 1, 1), 1000
  );

  Assert.IsTrue(efetivo.IsNull(), 'Ente nulo deve retornar dominio nulo');
end;

procedure TTest_TributacaoCompraGovernamentalModel.teste_ZerarValores_ZeraTodosCampos;
var
  m: TributacaoCompraGovernamentalModel;
begin
  m := CriarBase;
  m.ZerarValores();

  Assert.AreEqual(0, m.PAliqCBS, 0.0001);
  Assert.AreEqual(0, m.VTribCBS, 0.0001);
  Assert.AreEqual(0, m.PAliqIBSUF, 0.0001);
  Assert.AreEqual(0, m.VTribIBSUF, 0.0001);
  Assert.AreEqual(0, m.PAliqIBSMun, 0.0001);
  Assert.AreEqual(0, m.VTribIBSMun, 0.0001);
end;

procedure TTest_TributacaoCompraGovernamentalModel.teste_GetValoresEfetivos_DataNula_LancaExcecao;
begin
  Assert.WillRaise(
    procedure
    begin
      CriarBase.GetValoresEfetivos(tegEstado, CurrencyNullable.Create(25), 0, 1000);
    end,
    Exception);
end;

procedure TTest_TributacaoCompraGovernamentalModel.teste_GetValoresEfetivos_TransferenciaNula_LancaExcecao;
begin
  Assert.WillRaise(
    procedure
    begin
      CriarBase.GetValoresEfetivos(
        tegEstado, CurrencyNullable.NullInstance(), EncodeDate(2029, 1, 1), 1000
      );
    end,
    Exception);
end;

initialization
  TDUnitX.RegisterTestFixture(TTest_TributacaoCompraGovernamentalModel);

end.
