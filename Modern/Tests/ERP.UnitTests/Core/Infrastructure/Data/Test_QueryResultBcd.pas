unit Test_QueryResultBcd;

interface

uses
  DUnitX.TestFramework,
  Data.DB,
  FireDAC.Comp.Client,
  QueryResultUnit,
  BcdNullableUnit,
  CurrencyNullableUnit,
  BcdServiceUnit,
  BcdTestSupportUnit;

type
  [TestFixture]
  TTestQueryResultBcd = class
  private
    function CriarConsultaBcd(const ATipo: TFieldType; const AEscala: Integer;
      const AValor: string; const ANulo: Boolean): QueryResult;
    function CriarConsultaCurrency(const AValor: Currency;
      const ANulo: Boolean): QueryResult;
  public
    [Test]
    procedure DeveLerCincoCasasDeCampoFmtBcd;

    [Test]
    procedure DeveLerOitoCasasDeCampoFmtBcd;

    [Test]
    procedure DeveLerCampoNuloComoAusente;

    [Test]
    procedure DeveLerZeroComoPresente;

    [Test]
    procedure DeveLerQuatroCasasDeCampoBcd;

    [Test]
    procedure DeveManterLeituraDeCampoCurrencyNullable;
  end;

implementation

function TTestQueryResultBcd.CriarConsultaBcd(const ATipo: TFieldType;
  const AEscala: Integer; const AValor: string;
  const ANulo: Boolean): QueryResult;
var
  Tabela: TFDMemTable;
  Definicao: TFieldDef;
begin
  Tabela := TFDMemTable.Create(nil);
  try
    Definicao := Tabela.FieldDefs.AddFieldDef;
    Definicao.Name := 'VALOR';
    Definicao.DataType := ATipo;
    Definicao.Precision := 18;
    Definicao.Size := AEscala;
    Tabela.CreateDataSet;

    Tabela.Append;
    if not ANulo then
      Tabela.FieldByName('VALOR').AsBCD := BcdDe(AValor);
    Tabela.Post;

    Result := QueryResult.Create(Tabela, '', True);
  except
    Tabela.Free;
    raise;
  end;
end;

function TTestQueryResultBcd.CriarConsultaCurrency(const AValor: Currency;
  const ANulo: Boolean): QueryResult;
var
  Tabela: TFDMemTable;
  Definicao: TFieldDef;
begin
  Tabela := TFDMemTable.Create(nil);
  try
    Definicao := Tabela.FieldDefs.AddFieldDef;
    Definicao.Name := 'VALOR';
    Definicao.DataType := ftCurrency;
    Tabela.CreateDataSet;

    Tabela.Append;
    if not ANulo then
      Tabela.FieldByName('VALOR').AsCurrency := AValor;
    Tabela.Post;

    Result := QueryResult.Create(Tabela, '', True);
  except
    Tabela.Free;
    raise;
  end;
end;

procedure TTestQueryResultBcd.DeveLerCincoCasasDeCampoFmtBcd;
var
  Consulta: QueryResult;
  Valor: BcdNullable;
begin
  Consulta := CriarConsultaBcd(ftFMTBcd, 8, '1.23456', False);
  try
    Valor := Consulta.FieldAsBcdNullable('VALOR');

    Assert.IsFalse(Valor.IsNull);
    Assert.AreEqual(0, BcdService.Compare(BcdDe('1.23456'), Valor.Value));
    Assert.IsTrue(BcdService.Compare(BcdDe('1.2346'), Valor.Value) <> 0);
  finally
    Consulta.Free;
  end;
end;

procedure TTestQueryResultBcd.DeveLerOitoCasasDeCampoFmtBcd;
var
  Consulta: QueryResult;
  Valor: BcdNullable;
begin
  Consulta := CriarConsultaBcd(ftFMTBcd, 8, '0.12345678', False);
  try
    Valor := Consulta.FieldAsBcdNullable('VALOR');

    Assert.IsFalse(Valor.IsNull);
    Assert.AreEqual(0, BcdService.Compare(BcdDe('0.12345678'), Valor.Value));
  finally
    Consulta.Free;
  end;
end;

procedure TTestQueryResultBcd.DeveLerCampoNuloComoAusente;
var
  Consulta: QueryResult;
  Valor: BcdNullable;
begin
  Consulta := CriarConsultaBcd(ftFMTBcd, 8, '', True);
  try
    Valor := Consulta.FieldAsBcdNullable('VALOR');

    Assert.IsTrue(Valor.IsNull);
    Assert.IsFalse(Valor.HasValue);
  finally
    Consulta.Free;
  end;
end;

procedure TTestQueryResultBcd.DeveLerZeroComoPresente;
var
  Consulta: QueryResult;
  Valor: BcdNullable;
begin
  Consulta := CriarConsultaBcd(ftFMTBcd, 8, '0', False);
  try
    Valor := Consulta.FieldAsBcdNullable('VALOR');

    Assert.IsFalse(Valor.IsNull);
    Assert.AreEqual(0, BcdService.Compare(BcdDe('0'), Valor.Value));
  finally
    Consulta.Free;
  end;
end;

procedure TTestQueryResultBcd.DeveLerQuatroCasasDeCampoBcd;
var
  Consulta: QueryResult;
  Valor: BcdNullable;
begin
  Consulta := CriarConsultaBcd(ftBCD, 4, '1.2345', False);
  try
    Valor := Consulta.FieldAsBcdNullable('VALOR');

    Assert.IsFalse(Valor.IsNull);
    Assert.AreEqual(0, BcdService.Compare(BcdDe('1.2345'), Valor.Value));
  finally
    Consulta.Free;
  end;
end;

procedure TTestQueryResultBcd.DeveManterLeituraDeCampoCurrencyNullable;
var
  Consulta: QueryResult;
  Valor: CurrencyNullable;
begin
  Consulta := CriarConsultaCurrency(1.25, False);
  try
    Valor := Consulta.FieldAsCurrencyNullable('VALOR');

    Assert.IsFalse(Valor.IsNull);
    Assert.AreEqual(1.25, Double(Valor.Value), 0.0001);
  finally
    Consulta.Free;
  end;

  Consulta := CriarConsultaCurrency(0, True);
  try
    Assert.IsTrue(Consulta.FieldAsCurrencyNullable('VALOR').IsNull);
  finally
    Consulta.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestQueryResultBcd);

end.
