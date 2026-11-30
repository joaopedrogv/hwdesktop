unit Test_OperacaoFiscalCondicaoEtd;

interface

uses
  DUnitX.TestFramework,
  TipoComunsUnit,
  DFeTypesUnit,
  OperacaoFiscalCondicaoEtdUnit;

type
  [TestFixture]
  TTestOperacaoFiscalCondicaoEtd = class
  public
    [Test]
    procedure DeveRetornarDominiosDosAtributos;

    [Test]
    procedure DeveValidarCodigosDoDominio;

    [Test]
    procedure DeveRejeitarConjuntoVazio;

    [Test]
    procedure DeveRejeitarValorForaDoDominio;

    [Test]
    procedure DeveRejeitarAtributoDuplicado;

    [Test]
    procedure DeveNormalizarDuplicatasEOrdem;

    [Test]
    procedure DeveIdentificarCondicaoUniversal;

    [Test]
    procedure DeveMapearCatalogoDeOrgaoParaCodigo;

    [Test]
    procedure DeveConverterCodigosExternosDeAtributo;

    [Test]
    procedure DeveConverterCodigosDeValorDeOcorrencia;

    [Test]
    procedure DeveRejeitarAtributoInvalido;

    [Test]
    procedure DeveMapearFatosDeEmissaoENatureza;

    [Test]
    procedure DeveCompararConjuntosSemOrdem;

    [Test]
    procedure DeveDescreverAtributoEValor;
  end;

implementation

uses
  SysUtils;

function Condicao(const Atributo: OperacaoFiscalCondicaoAtributo;
  const Valores: array of Integer): OperacaoFiscalCondicaoEtd;
var
  lista: TArrayInteger;
  i: Integer;
begin
  SetLength(lista, Length(Valores));
  for i := 0 to High(Valores) do
    lista[i] := Valores[i];
  Result := OperacaoFiscalCondicaoEtd.Create(Atributo, lista);
end;

function Condicoes(const Itens: array of OperacaoFiscalCondicaoEtd):
  OperacaoFiscalCondicaoEtdArray;
var
  i: Integer;
begin
  SetLength(Result, Length(Itens));
  for i := 0 to High(Itens) do
    Result[i] := Itens[i];
end;

procedure AssertArrayInteiro(const Esperado: array of Integer;
  const Atual: TArrayInteger; const Mensagem: string);
var
  i: Integer;
begin
  Assert.AreEqual(Length(Esperado), Length(Atual), Mensagem + ' (tamanho)');
  for i := 0 to High(Esperado) do
    Assert.AreEqual(Esperado[i], Atual[i],
      Mensagem + ' (indice ' + IntToStr(i) + ')');
end;

{ TTestOperacaoFiscalCondicaoEtd }

procedure TTestOperacaoFiscalCondicaoEtd.DeveRetornarDominiosDosAtributos;
begin
  AssertArrayInteiro([1, 2],
    OperacaoFiscalCondicoes.ValoresDoDominio(ocaTipoEmissao),
    'dominio de tipo de emissao');
  AssertArrayInteiro([1, 2],
    OperacaoFiscalCondicoes.ValoresDoDominio(ocaNaturezaEmissao),
    'dominio de natureza');
  AssertArrayInteiro([0, 1, 2, 3, 4, 5, 6],
    OperacaoFiscalCondicoes.ValoresDoDominio(ocaTipoOrgaoPublico),
    'dominio de orgao publico');
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveValidarCodigosDoDominio;
begin
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoValido(ocaTipoEmissao, 1));
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoValido(ocaTipoEmissao, 2));
  Assert.IsFalse(OperacaoFiscalCondicoes.CodigoValido(ocaTipoEmissao, 0));
  Assert.IsFalse(OperacaoFiscalCondicoes.CodigoValido(ocaTipoEmissao, 3));

  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoValido(ocaNaturezaEmissao, 1));
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoValido(ocaNaturezaEmissao, 2));
  Assert.IsFalse(OperacaoFiscalCondicoes.CodigoValido(ocaNaturezaEmissao, 0));

  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoValido(ocaTipoOrgaoPublico, 0));
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoValido(ocaTipoOrgaoPublico, 6));
  Assert.IsFalse(OperacaoFiscalCondicoes.CodigoValido(ocaTipoOrgaoPublico, 7));
  Assert.IsFalse(OperacaoFiscalCondicoes.CodigoValido(ocaTipoOrgaoPublico, -1));
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveRejeitarConjuntoVazio;
var
  erros: TArrayString;
begin
  Assert.IsFalse(OperacaoFiscalCondicoes.Validar(
    Condicoes([Condicao(ocaTipoEmissao, [])]), erros));
  Assert.AreEqual(1, Length(erros));
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveRejeitarValorForaDoDominio;
var
  erros: TArrayString;
begin
  Assert.IsFalse(OperacaoFiscalCondicoes.Validar(
    Condicoes([Condicao(ocaTipoEmissao, [0])]), erros));
  Assert.AreEqual(1, Length(erros));

  Assert.IsFalse(OperacaoFiscalCondicoes.Validar(
    Condicoes([Condicao(ocaTipoOrgaoPublico, [7])]), erros));
  Assert.AreEqual(1, Length(erros));

  Assert.IsTrue(OperacaoFiscalCondicoes.Validar(
    Condicoes([
      Condicao(ocaTipoEmissao, [1, 2]),
      Condicao(ocaNaturezaEmissao, [2]),
      Condicao(ocaTipoOrgaoPublico, [0, 6])]), erros));
  Assert.AreEqual(0, Length(erros));
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveRejeitarAtributoDuplicado;
var
  erros: TArrayString;
begin
  Assert.IsFalse(OperacaoFiscalCondicoes.Validar(
    Condicoes([
      Condicao(ocaTipoEmissao, [1]),
      Condicao(ocaTipoEmissao, [2])]), erros));
  Assert.AreEqual(1, Length(erros));
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveNormalizarDuplicatasEOrdem;
var
  normalizado: OperacaoFiscalCondicaoEtdArray;
begin
  normalizado := OperacaoFiscalCondicoes.Normalizar(
    Condicoes([
      Condicao(ocaTipoOrgaoPublico, [4, 1]),
      Condicao(ocaTipoEmissao, [2, 1, 1])]));

  Assert.AreEqual(2, Length(normalizado));
  Assert.IsTrue(normalizado[0].Atributo = ocaTipoEmissao,
    'condicoes devem ser ordenadas por atributo');
  AssertArrayInteiro([1, 2], normalizado[0].Valores,
    'duplicatas removidas e valores em ordem canonica');
  Assert.IsTrue(normalizado[1].Atributo = ocaTipoOrgaoPublico);

  AssertArrayInteiro([1, 4], normalizado[1].Valores,
    'valores de orgao em ordem canonica');
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveIdentificarCondicaoUniversal;
begin
  Assert.IsTrue(OperacaoFiscalCondicoes.EhUniversal(
    Condicao(ocaTipoEmissao, [1, 2])));
  Assert.IsFalse(OperacaoFiscalCondicoes.EhUniversal(
    Condicao(ocaTipoEmissao, [1])));
  Assert.IsTrue(OperacaoFiscalCondicoes.EhUniversal(
    Condicao(ocaTipoOrgaoPublico, [6, 5, 4, 3, 2, 1, 0])));
  Assert.IsFalse(OperacaoFiscalCondicoes.EhUniversal(
    Condicao(ocaTipoOrgaoPublico, [0, 1, 2, 3, 4, 5])));
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveMapearCatalogoDeOrgaoParaCodigo;
begin
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaTipoEnteGov(0) = tgvNenhum);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaTipoEnteGov(1) = tgvUniao);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaTipoEnteGov(2) = tgvEstados);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaTipoEnteGov(3) = tgvDistritoFederal);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaTipoEnteGov(4) = tgvMunicipios);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaTipoEnteGov(5) = tgvConsorcioPublico);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaTipoEnteGov(6) = tgvComiteGestorIbs);

  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaTipoEnteGov(7) = tgvNenhum);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaTipoEnteGov(99) = tgvNenhum);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaTipoEnteGov(-1) = tgvNenhum);

  Assert.AreEqual(0, OperacaoFiscalCondicoes.TipoEnteGovParaCodigo(tgvNenhum));
  Assert.AreEqual(1, OperacaoFiscalCondicoes.TipoEnteGovParaCodigo(tgvUniao));
  Assert.AreEqual(2, OperacaoFiscalCondicoes.TipoEnteGovParaCodigo(tgvEstados));
  Assert.AreEqual(3, OperacaoFiscalCondicoes.TipoEnteGovParaCodigo(tgvDistritoFederal));
  Assert.AreEqual(4, OperacaoFiscalCondicoes.TipoEnteGovParaCodigo(tgvMunicipios));
  Assert.AreEqual(5, OperacaoFiscalCondicoes.TipoEnteGovParaCodigo(tgvConsorcioPublico));
  Assert.AreEqual(6, OperacaoFiscalCondicoes.TipoEnteGovParaCodigo(tgvComiteGestorIbs));
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveConverterCodigosExternosDeAtributo;
begin
  // Contrato de persistencia: conversao explicita, sem depender do ordinal.
  Assert.AreEqual(1, OperacaoFiscalCondicoes.AtributoParaCodigo(ocaTipoEmissao));
  Assert.AreEqual(2, OperacaoFiscalCondicoes.AtributoParaCodigo(ocaNaturezaEmissao));
  Assert.AreEqual(3, OperacaoFiscalCondicoes.AtributoParaCodigo(ocaTipoOrgaoPublico));

  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaAtributo(1) = ocaTipoEmissao);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaAtributo(2) = ocaNaturezaEmissao);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaAtributo(3) = ocaTipoOrgaoPublico);

  // Codigo externo sem atributo suportado decodifica para a representacao
  // invalida explicita e nao para um ordinal arbitrario dentro do dominio.
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaAtributo(0) = ocaInvalida);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaAtributo(4) = ocaInvalida);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaAtributo(99) = ocaInvalida);
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoParaAtributo(-1) = ocaInvalida);

  // A representacao invalida nao produz codigo persistivel.
  Assert.AreEqual(0, OperacaoFiscalCondicoes.AtributoParaCodigo(ocaInvalida));
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveConverterCodigosDeValorDeOcorrencia;
begin
  Assert.AreEqual(1, OperacaoFiscalCondicoes.TipoEmissaoParaCodigo(tecPropria));
  Assert.AreEqual(2, OperacaoFiscalCondicoes.TipoEmissaoParaCodigo(tecTerceiros));

  Assert.AreEqual(1, OperacaoFiscalCondicoes.NaturezaParaCodigo(necEntrada));
  Assert.AreEqual(2, OperacaoFiscalCondicoes.NaturezaParaCodigo(necSaida));

  // Os mesmos codigos usados pelo dominio continuam validos para o atributo.
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoValido(ocaTipoEmissao,
    OperacaoFiscalCondicoes.TipoEmissaoParaCodigo(tecTerceiros)));
  Assert.IsTrue(OperacaoFiscalCondicoes.CodigoValido(ocaNaturezaEmissao,
    OperacaoFiscalCondicoes.NaturezaParaCodigo(necEntrada)));
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveRejeitarAtributoInvalido;
var
  erros: TArrayString;
begin
  Assert.IsFalse(OperacaoFiscalCondicoes.Validar(
    Condicoes([Condicao(ocaInvalida, [1])]), erros),
    'atributo sem codigo externo suportado deve ser rejeitado');
  Assert.AreEqual(1, Length(erros));
  Assert.IsTrue(Pos('Atributo', erros[0]) > 0);

  Assert.IsFalse(OperacaoFiscalCondicoes.Validar(
    Condicoes([Condicao(ocaInvalida, [7])]), erros),
    'atributo invalido nao deve ser aceito mesmo com valor fora do dominio');
  Assert.AreEqual(1, Length(erros));
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveMapearFatosDeEmissaoENatureza;
var
  emissao: TipoEmissaoOcorrencia;
  natureza: NaturezaEmissaoOcorrencia;
begin
  emissao := OperacaoFiscalCondicoes.TipoEmissaoDePropria(True);
  Assert.IsTrue(emissao.IsConhecido);
  Assert.IsTrue(emissao.Valor = tecPropria);

  emissao := OperacaoFiscalCondicoes.TipoEmissaoDePropria(False);
  Assert.IsTrue(emissao.IsConhecido);
  Assert.IsTrue(emissao.Valor = tecTerceiros);

  natureza := OperacaoFiscalCondicoes.NaturezaDeSaida(True);
  Assert.IsTrue(natureza.IsConhecido);
  Assert.IsTrue(natureza.Valor = necSaida);

  natureza := OperacaoFiscalCondicoes.NaturezaDeSaida(False);
  Assert.IsTrue(natureza.IsConhecido);
  Assert.IsTrue(natureza.Valor = necEntrada);

  emissao := TipoEmissaoOcorrencia.Desconhecido;
  Assert.IsFalse(emissao.IsConhecido);

  natureza := NaturezaEmissaoOcorrencia.Desconhecido;
  Assert.IsFalse(natureza.IsConhecido);
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveCompararConjuntosSemOrdem;
begin
  Assert.IsTrue(OperacaoFiscalCondicoes.Iguais(
    Condicoes([Condicao(ocaTipoEmissao, [1, 2])]),
    Condicoes([Condicao(ocaTipoEmissao, [2, 1, 1])])));

  Assert.IsTrue(OperacaoFiscalCondicoes.Iguais(
    Condicoes([
      Condicao(ocaTipoOrgaoPublico, [4]),
      Condicao(ocaTipoEmissao, [2])]),
    Condicoes([
      Condicao(ocaTipoEmissao, [2]),
      Condicao(ocaTipoOrgaoPublico, [4])])));

  Assert.IsFalse(OperacaoFiscalCondicoes.Iguais(
    Condicoes([Condicao(ocaTipoEmissao, [1, 2])]),
    Condicoes([Condicao(ocaTipoEmissao, [1])])));

  Assert.IsFalse(OperacaoFiscalCondicoes.Iguais(
    Condicoes([Condicao(ocaTipoEmissao, [1])]),
    Condicoes([Condicao(ocaNaturezaEmissao, [1])])));
end;

procedure TTestOperacaoFiscalCondicaoEtd.DeveDescreverAtributoEValor;
begin
  Assert.AreEqual('Tipo de emissão',
    OperacaoFiscalCondicoes.DescricaoAtributo(ocaTipoEmissao));
  Assert.AreEqual('Natureza',
    OperacaoFiscalCondicoes.DescricaoAtributo(ocaNaturezaEmissao));
  Assert.AreEqual('Tipo de órgão público',
    OperacaoFiscalCondicoes.DescricaoAtributo(ocaTipoOrgaoPublico));

  Assert.AreEqual('Propria',
    OperacaoFiscalCondicoes.DescricaoValor(ocaTipoEmissao, 1));
  Assert.AreEqual('Terceiros',
    OperacaoFiscalCondicoes.DescricaoValor(ocaTipoEmissao, 2));
  Assert.AreEqual('Entrada',
    OperacaoFiscalCondicoes.DescricaoValor(ocaNaturezaEmissao, 1));
  Assert.AreEqual('Saida',
    OperacaoFiscalCondicoes.DescricaoValor(ocaNaturezaEmissao, 2));

  Assert.AreEqual(TipoEnteGovEnumStr[tgvUniao],
    OperacaoFiscalCondicoes.DescricaoValor(ocaTipoOrgaoPublico, 1));
  Assert.AreEqual('Codigo 9',
    OperacaoFiscalCondicoes.DescricaoValor(ocaTipoOrgaoPublico, 9));
end;

initialization
  TDUnitX.RegisterTestFixture(TTestOperacaoFiscalCondicaoEtd);

end.
