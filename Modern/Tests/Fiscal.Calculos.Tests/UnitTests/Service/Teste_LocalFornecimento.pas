unit Teste_LocalFornecimento;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  IntegerNullableUnit,
  ConsultarLocaisFornecimentoUseCaseUnit,
  LocalFornecimentoEnumUnit;

type
  [TestFixture]
  TTeste_LocalFornecimento = class
  public
    [Test]
    procedure teste_Codigo29_MapeiaLocal29;

    [Test]
    procedure teste_Codigo30_LancaExcecao;

    [Test]
    procedure teste_Descricao29_Bice;

    [Test]
    procedure teste_Descricao11_SemTypoEstabelecimentro;

    [Test]
    procedure teste_Descricao17_SemDuplicacaoDoODestino;

    [Test]
    procedure teste_TodosOsCodigos1a29_Mapeiam;

    [Test]
    procedure teste_Codigo0_LancaExcecao;

    [Test]
    procedure teste_Lista_29Itens;

    [Test]
    procedure teste_Codigo29_UmItem;

    [Test]
    procedure teste_Codigo30_ECampoInvalido;
  end;

implementation

procedure TTeste_LocalFornecimento.teste_Codigo29_MapeiaLocal29;
begin
  Assert.AreEqual(Ord(lfLocal29), Ord(LocalFornecimentoFromCodigo(29)));
end;

procedure TTeste_LocalFornecimento.teste_Codigo30_LancaExcecao;
begin
  Assert.WillRaise(
    procedure
    begin
      LocalFornecimentoFromCodigo(30);
    end,
    Exception);
end;

procedure TTeste_LocalFornecimento.teste_Descricao29_Bice;
begin
  // A descricao vem do pacote D2006 (AnsiString); a comparacao direta do
  // caractere acentuado depende da codepage do processo. Validamos o texto
  // ASCII integral e o trecho final, sem fixar o byte do acento.
  Assert.IsTrue(Pos('Localidade do Im', LocalFornecimentoDescricao(lfLocal29)) > 0,
    'a descricao do local 29 deve conter "Localidade do Im"');
  Assert.IsTrue(Pos('vel (BICE)', LocalFornecimentoDescricao(lfLocal29)) > 0,
    'a descricao do local 29 deve terminar em "vel (BICE)"');
end;

procedure TTeste_LocalFornecimento.teste_Descricao11_SemTypoEstabelecimentro;
var
  descricao: string;
begin
  descricao := LocalFornecimentoDescricao(lfLocal11);
  Assert.IsTrue(Pos('estabelecimento matriz', descricao) > 0,
    'a descricao 11 deve conter "estabelecimento matriz"');
  Assert.IsTrue(Pos('estabelecimentro', descricao) = 0,
    'a descricao 11 nao deve conter o typo "estabelecimentro"');
end;

procedure TTeste_LocalFornecimento.teste_Descricao17_SemDuplicacaoDoODestino;
var
  descricao: string;
begin
  descricao := LocalFornecimentoDescricao(lfLocal17);
  Assert.IsTrue(Pos('o o o destino', descricao) = 0,
    'a descricao 17 nao deve duplicar o artigo');
  Assert.IsTrue(Pos('o destino final indicado', descricao) > 0,
    'a descricao 17 deve conter "o destino final indicado"');
end;

procedure TTeste_LocalFornecimento.teste_TodosOsCodigos1a29_Mapeiam;
var
  I: Integer;
begin
  for I := 1 to 29 do
    Assert.AreEqual(I, LocalFornecimentoCodigo(LocalFornecimentoFromCodigo(I)),
      Format('codigo %d deve mapear para o local correspondente', [I]));
end;

procedure TTeste_LocalFornecimento.teste_Codigo0_LancaExcecao;
begin
  Assert.WillRaise(
    procedure
    begin
      LocalFornecimentoFromCodigo(0);
    end,
    Exception);
end;

procedure TTeste_LocalFornecimento.teste_Lista_29Itens;
var
  useCase: IConsultarLocaisFornecimentoUseCase;
  itens: NfseCodigosDescricoesOutput;
  I: Integer;
begin
  useCase := ConsultarLocaisFornecimentoUseCase.Create();
  itens := useCase.Executar(IntegerNullable.NullInstance());

  Assert.AreEqual(29, Length(itens), 'a lista deve conter os 29 locais');
  for I := 0 to 28 do
    Assert.AreEqual(I + 1, itens[I].Codigo,
      Format('o item %d deve ter codigo %d', [I, I + 1]));
end;

procedure TTeste_LocalFornecimento.teste_Codigo29_UmItem;
var
  useCase: IConsultarLocaisFornecimentoUseCase;
  itens: NfseCodigosDescricoesOutput;
begin
  useCase := ConsultarLocaisFornecimentoUseCase.Create();
  itens := useCase.Executar(IntegerNullable.Create(29));

  Assert.AreEqual(1, Length(itens));
  Assert.AreEqual(29, itens[0].Codigo);
end;

procedure TTeste_LocalFornecimento.teste_Codigo30_ECampoInvalido;
var
  useCase: IConsultarLocaisFornecimentoUseCase;
begin
  useCase := ConsultarLocaisFornecimentoUseCase.Create();
  Assert.WillRaise(
    procedure
    begin
      useCase.Executar(IntegerNullable.Create(30));
    end,
    ECampoInvalido);
end;

initialization
  TDUnitX.RegisterTestFixture(TTeste_LocalFornecimento);

end.
