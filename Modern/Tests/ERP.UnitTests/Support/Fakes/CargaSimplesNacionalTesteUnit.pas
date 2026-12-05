unit CargaSimplesNacionalTesteUnit;

interface

uses
  ParametrizacaoSimplesNacionalUnit;

// Dados de entrada de teste transcritos das migrações V0049, V0050, V0051 e
// V0071 (subconjunto que afeta NF-e/NFC-e, mais linhas NFS-e de enquadramento).
// Não é carga oficial versionada e não afirma versão.
function CargaSimplesNacionalTeste: ParametrizacaoSimplesNacional;

implementation

uses
  SysUtils,
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  BooleanNullableUnit,
  StringNullableUnit,
  DecimalCalculoUnit,
  VocabularioRegimeSimplesEnumUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  DestinoValorSimplesEnumUnit,
  DestinoValorSimplesNullableUnit,
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  EnquadramentoRegimeSimplesUnit,
  TipoDfeCalculoSimplesUnit,
  AtividadeSimplesNacionalUnit,
  TipoDfeAtividadeSimplesNacionalUnit,
  TransicaoAliquotaCompraGovSimplesUnit;

function CriarTiposReceita: TipoReceitaBrutaSimplesArray;
var
  Inicio: TDateTime;
  SemFim: DateNullable;
begin
  Inicio := EncodeDate(2027, 1, 1);
  SemFim := DateNullable.NullInstance;
  SetLength(Result, 14);

  // V0050:150-156 (linhas padrao, vocabulario nulo)
  Result[0] := TipoReceitaBrutaSimples.Create(0, vrsCrt, False,
    'Não é receita bruta', False, DecimalCalculo.DeTexto('0.0'), False,
    False, False, False, Inicio, SemFim);
  Result[1] := TipoReceitaBrutaSimples.Create(1, vrsCrt, False,
    'Receita bruta - interna', True, DecimalCalculo.DeTexto('1.0'), False,
    True, True, False, Inicio, SemFim);
  Result[2] := TipoReceitaBrutaSimples.Create(2, vrsCrt, False,
    'Receita bruta - interna sem cálculo de IBS e CBS', True,
    DecimalCalculo.DeTexto('0.0'), False, False, True, False, Inicio, SemFim);
  Result[3] := TipoReceitaBrutaSimples.Create(3, vrsCrt, False,
    'Receita bruta - exportação direta', True, DecimalCalculo.DeTexto('0.0'),
    False, False, True, False, Inicio, SemFim);
  Result[4] := TipoReceitaBrutaSimples.Create(4, vrsCrt, False,
    'Receita bruta - exportação indireta', True, DecimalCalculo.DeTexto('1.0'),
    True, True, True, False, Inicio, SemFim);
  Result[5] := TipoReceitaBrutaSimples.Create(5, vrsCrt, False,
    'Receita bruta - mercado interno e exportação', True,
    DecimalCalculo.DeTexto('0.5'), False, True, True, False, Inicio, SemFim);
  Result[6] := TipoReceitaBrutaSimples.Create(9, vrsCrt, False,
    'Fornecimento incompatível com SN', True, DecimalCalculo.DeTexto('0.0'),
    False, False, False, False, Inicio, SemFim);

  // V0071:237-243 (linhas da NFS-e)
  Result[7] := TipoReceitaBrutaSimples.Create(0, vrsOpSimpNac, True,
    'Não é receita bruta', False, DecimalCalculo.DeTexto('0.0'), False,
    False, False, False, Inicio, SemFim);
  Result[8] := TipoReceitaBrutaSimples.Create(1, vrsOpSimpNac, True,
    'Receita bruta - interna', True, DecimalCalculo.DeTexto('1.0'), False,
    True, True, False, Inicio, SemFim);
  Result[9] := TipoReceitaBrutaSimples.Create(2, vrsOpSimpNac, True,
    'Receita bruta - interna sem cálculo de IBS e CBS', True,
    DecimalCalculo.DeTexto('0.0'), False, False, True, False, Inicio, SemFim);
  Result[10] := TipoReceitaBrutaSimples.Create(3, vrsOpSimpNac, True,
    'Receita bruta - exportação direta', True, DecimalCalculo.DeTexto('0.0'),
    False, False, True, False, Inicio, SemFim);
  Result[11] := TipoReceitaBrutaSimples.Create(4, vrsOpSimpNac, True,
    'Receita bruta - exportação indireta', True, DecimalCalculo.DeTexto('0.0'),
    False, False, True, False, Inicio, SemFim);
  Result[12] := TipoReceitaBrutaSimples.Create(5, vrsOpSimpNac, True,
    'Receita bruta - mercado interno e exportação', True,
    DecimalCalculo.DeTexto('0.0'), False, False, True, False, Inicio, SemFim);
  Result[13] := TipoReceitaBrutaSimples.Create(9, vrsOpSimpNac, True,
    'Fornecimento incompatível com SN', True, DecimalCalculo.DeTexto('0.0'),
    False, False, False, False, Inicio, SemFim);
end;

function CriarRegimes: RegimeApuracaoSimplesArray;
var
  Inicio: TDateTime;
  SemFim: DateNullable;
begin
  Inicio := EncodeDate(2027, 1, 1);
  SemFim := DateNullable.NullInstance;
  SetLength(Result, 5);

  // V0071:129-161
  Result[0] := RegimeApuracaoSimples.Create(1, craSnPleno, True,
    BooleanNullable.Create(True), DestinoValorSimplesNullable.Create(dvsDevido),
    DestinoValorSimplesNullable.Create(dvsPendenteSuspenso), Inicio, SemFim);
  Result[1] := RegimeApuracaoSimples.Create(2, craSnSublimite, True,
    BooleanNullable.Create(False), DestinoValorSimplesNullable.Create(dvsDevido),
    DestinoValorSimplesNullable.Create(dvsPendenteSuspenso), Inicio, SemFim);
  Result[2] := RegimeApuracaoSimples.Create(3, craPendente, True,
    BooleanNullable.Create(True),
    DestinoValorSimplesNullable.Create(dvsPendenteSuspenso),
    DestinoValorSimplesNullable.Create(dvsZero), Inicio, SemFim);
  Result[3] := RegimeApuracaoSimples.Create(4, craPendenteSublimite, True,
    BooleanNullable.Create(False),
    DestinoValorSimplesNullable.Create(dvsPendenteSuspenso),
    DestinoValorSimplesNullable.Create(dvsZero), Inicio, SemFim);
  // Gera IBS e destinos são nulos na carga; inertes porque não calcula.
  Result[4] := RegimeApuracaoSimples.Create(5, craSomenteReceita, False,
    BooleanNullable.NullInstance, DestinoValorSimplesNullable.Nulo,
    DestinoValorSimplesNullable.Nulo, Inicio, SemFim);
end;

function CriarEnquadramentos: EnquadramentoRegimeSimplesArray;
var
  Inicio: TDateTime;
  SemFim: DateNullable;
  Nulo: IntegerNullable;
begin
  Inicio := EncodeDate(2027, 1, 1);
  SemFim := DateNullable.NullInstance;
  Nulo := IntegerNullable.NullInstance;
  SetLength(Result, 11);

  // V0071:206-210 (vocabulario CRT)
  Result[0] := EnquadramentoRegimeSimples.Create(1, vrsCrt,
    IntegerNullable.Create(1), Nulo, Nulo, Nulo, 1, Inicio, SemFim);
  Result[1] := EnquadramentoRegimeSimples.Create(2, vrsCrt,
    IntegerNullable.Create(2), Nulo, Nulo, Nulo, 2, Inicio, SemFim);
  Result[2] := EnquadramentoRegimeSimples.Create(3, vrsCrt,
    IntegerNullable.Create(1), IntegerNullable.Create(1), Nulo, Nulo, 5,
    Inicio, SemFim);
  Result[3] := EnquadramentoRegimeSimples.Create(4, vrsCrt,
    IntegerNullable.Create(2), IntegerNullable.Create(1), Nulo, Nulo, 5,
    Inicio, SemFim);
  Result[4] := EnquadramentoRegimeSimples.Create(5, vrsCrt,
    IntegerNullable.Create(3), IntegerNullable.Create(2), Nulo, Nulo, 3,
    Inicio, SemFim);

  // V0071:213-218 (vocabulario NFSE)
  Result[5] := EnquadramentoRegimeSimples.Create(6, vrsOpSimpNac, Nulo, Nulo,
    IntegerNullable.Create(3), IntegerNullable.Create(1), 1, Inicio, SemFim);
  Result[6] := EnquadramentoRegimeSimples.Create(7, vrsOpSimpNac, Nulo, Nulo,
    IntegerNullable.Create(3), IntegerNullable.Create(2), 2, Inicio, SemFim);
  Result[7] := EnquadramentoRegimeSimples.Create(8, vrsOpSimpNac, Nulo, Nulo,
    IntegerNullable.Create(3), IntegerNullable.Create(3), 5, Inicio, SemFim);
  Result[8] := EnquadramentoRegimeSimples.Create(9, vrsOpSimpNac, Nulo, Nulo,
    IntegerNullable.Create(4), IntegerNullable.Create(1), 3, Inicio, SemFim);
  Result[9] := EnquadramentoRegimeSimples.Create(10, vrsOpSimpNac, Nulo, Nulo,
    IntegerNullable.Create(4), IntegerNullable.Create(2), 4, Inicio, SemFim);
  Result[10] := EnquadramentoRegimeSimples.Create(11, vrsOpSimpNac, Nulo, Nulo,
    IntegerNullable.Create(4), IntegerNullable.Create(3), 5, Inicio, SemFim);
end;

function CriarTiposDfeCalculo: TipoDfeCalculoSimplesArray;
var
  Inicio: TDateTime;
  SemFim: DateNullable;
  Nulo: IntegerNullable;
begin
  Inicio := EncodeDate(2027, 1, 1);
  SemFim := DateNullable.NullInstance;
  Nulo := IntegerNullable.NullInstance;
  SetLength(Result, 8);

  // V0050:186-188 e V0051:64-68; caracteristicas da V0071:74-81
  Result[0] := TipoDfeCalculoSimples.Create(2, vrsCrt, Nulo, Nulo, True,
    Inicio, SemFim);
  Result[1] := TipoDfeCalculoSimples.Create(3, vrsCrt, Nulo, Nulo, True,
    Inicio, SemFim);
  Result[2] := TipoDfeCalculoSimples.Create(10, vrsOpSimpNac,
    IntegerNullable.Create(2), IntegerNullable.Create(1), False, Inicio,
    SemFim);
  Result[3] := TipoDfeCalculoSimples.Create(4, vrsCrt, Nulo, Nulo, True,
    Inicio, SemFim);
  Result[4] := TipoDfeCalculoSimples.Create(5, vrsCrt, Nulo, Nulo, True,
    Inicio, SemFim);
  Result[5] := TipoDfeCalculoSimples.Create(6, vrsCrt, Nulo, Nulo, True,
    Inicio, SemFim);
  Result[6] := TipoDfeCalculoSimples.Create(8, vrsCrt, Nulo, Nulo, True,
    Inicio, SemFim);
  Result[7] := TipoDfeCalculoSimples.Create(12, vrsCrt, Nulo, Nulo, True,
    Inicio, SemFim);
end;

function CriarAtividades: AtividadeSimplesNacionalArray;
var
  Inicio: TDateTime;
  SemFim: DateNullable;
begin
  Inicio := EncodeDate(2027, 1, 1);
  SemFim := DateNullable.NullInstance;
  SetLength(Result, 15);

  // V0049:65-117; V0068 corrige os anexos da atividade 09
  Result[0] := AtividadeSimplesNacional.Create(1, StringNullable.Create('01'),
    'Revenda de mercadorias, venda de mercadorias industrializadas pelo contribuinte',
    StringNullable.Create('I'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[1] := AtividadeSimplesNacional.Create(2, StringNullable.Create('02'),
    'Operações com os demais bens materiais, sem incidência de ICMS', StringNullable.Create('I'),
    StringNullable.NullInstance, False, Inicio, SemFim);
  Result[2] := AtividadeSimplesNacional.Create(3, StringNullable.Create('03'),
    'Venda de mercadorias industrializadas pelo contribuinte, com industrialização incentivada na Zona Franca de Manaus',
    StringNullable.Create('II'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[3] := AtividadeSimplesNacional.Create(4, StringNullable.Create('04'),
    'Operações com os demais bens materiais, com industrialização incentivada na Zona Franca de Manaus, sem incidência de ICMS',
    StringNullable.Create('II'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[4] := AtividadeSimplesNacional.Create(5, StringNullable.Create('05'),
    'Prestação de serviços de transporte intermunicipal e interestadual de carga ou de passageiros autorizados no inciso VI do art. 17 da LC 123',
    StringNullable.Create('III'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[5] := AtividadeSimplesNacional.Create(6, StringNullable.Create('06'),
    'Prestação de serviços de comunicação', StringNullable.Create('III'), StringNullable.NullInstance, False,
    Inicio, SemFim);
  Result[6] := AtividadeSimplesNacional.Create(7, StringNullable.Create('07'),
    'Prestação de serviços, cessão de direitos, de uso ou de espaço com incidência do ISS, tributados exclusivamente pelo Anexo III',
    StringNullable.Create('III'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[7] := AtividadeSimplesNacional.Create(8, StringNullable.Create('08'),
    'Prestação de serviços contábeis autorizados a pagar o ISS em valor fixo em guia do Município',
    StringNullable.Create('III'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[8] := AtividadeSimplesNacional.Create(9, StringNullable.Create('09'),
    'Prestação de serviços - Sujeitos ao Fator "R"', StringNullable.Create('V'), StringNullable.Create('III'), False,
    Inicio, SemFim);
  Result[9] := AtividadeSimplesNacional.Create(10, StringNullable.Create('10'),
    'Prestação de serviços de transporte municipal rodoviário, metroviário, ferroviário e aquaviário de passageiros relacionados no subitem 16.01 da lista anexa à LC 116/2003',
    StringNullable.Create('III'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[10] := AtividadeSimplesNacional.Create(11, StringNullable.Create('11'),
    'Locação de bens móveis e operações com serviços, bens imateriais e direitos, inclusive com bens imóveis, sem incidência de ISS',
    StringNullable.Create('III'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[11] := AtividadeSimplesNacional.Create(12, StringNullable.Create('12'),
    'Prestação de serviços da área da construção civil relacionados nos subitens 7.02 e 7.05 da lista anexa à LC 116/2003',
    StringNullable.Create('III'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[12] := AtividadeSimplesNacional.Create(13, StringNullable.Create('13'),
    'Prestação de serviços da área da construção civil relacionados nos subitens 7.02 e 7.05 da lista anexa à LC 116/2003',
    StringNullable.Create('IV'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[13] := AtividadeSimplesNacional.Create(14, StringNullable.Create('14'),
    'Prestação de serviços', StringNullable.Create('IV'), StringNullable.NullInstance, False, Inicio, SemFim);
  Result[14] := AtividadeSimplesNacional.Create(15, StringNullable.Create('90'),
    'Operações não Tributáveis', StringNullable.NullInstance, StringNullable.NullInstance, True, Inicio, SemFim);
end;

function CriarTiposDfeAtividade: TipoDfeAtividadeSimplesNacionalArray;
var
  Inicio: TDateTime;
  SemFim: DateNullable;
begin
  Inicio := EncodeDate(2027, 1, 1);
  SemFim := DateNullable.NullInstance;
  SetLength(Result, 29);

  // V0050:332-353 (NF-e, NFC-e e NFS-e)
  Result[0] := TipoDfeAtividadeSimplesNacional.Create(1, 2, Inicio, SemFim);
  Result[1] := TipoDfeAtividadeSimplesNacional.Create(1, 3, Inicio, SemFim);
  Result[2] := TipoDfeAtividadeSimplesNacional.Create(2, 2, Inicio, SemFim);
  Result[3] := TipoDfeAtividadeSimplesNacional.Create(2, 3, Inicio, SemFim);
  Result[4] := TipoDfeAtividadeSimplesNacional.Create(3, 2, Inicio, SemFim);
  Result[5] := TipoDfeAtividadeSimplesNacional.Create(3, 3, Inicio, SemFim);
  Result[6] := TipoDfeAtividadeSimplesNacional.Create(4, 2, Inicio, SemFim);
  Result[7] := TipoDfeAtividadeSimplesNacional.Create(4, 3, Inicio, SemFim);
  Result[8] := TipoDfeAtividadeSimplesNacional.Create(15, 2, Inicio, SemFim);
  Result[9] := TipoDfeAtividadeSimplesNacional.Create(15, 3, Inicio, SemFim);
  Result[10] := TipoDfeAtividadeSimplesNacional.Create(7, 10, Inicio, SemFim);
  Result[11] := TipoDfeAtividadeSimplesNacional.Create(8, 10, Inicio, SemFim);
  Result[12] := TipoDfeAtividadeSimplesNacional.Create(9, 10, Inicio, SemFim);
  Result[13] := TipoDfeAtividadeSimplesNacional.Create(10, 10, Inicio, SemFim);
  Result[14] := TipoDfeAtividadeSimplesNacional.Create(11, 10, Inicio, SemFim);
  Result[15] := TipoDfeAtividadeSimplesNacional.Create(12, 10, Inicio, SemFim);
  Result[16] := TipoDfeAtividadeSimplesNacional.Create(13, 10, Inicio, SemFim);
  Result[17] := TipoDfeAtividadeSimplesNacional.Create(14, 10, Inicio, SemFim);
  Result[18] := TipoDfeAtividadeSimplesNacional.Create(15, 10, Inicio, SemFim);

  // V0051:80-97 (CT-e, CT-e OS, BP-e, BP-e TM e NFCom)
  Result[19] := TipoDfeAtividadeSimplesNacional.Create(5, 4, Inicio, SemFim);
  Result[20] := TipoDfeAtividadeSimplesNacional.Create(5, 5, Inicio, SemFim);
  Result[21] := TipoDfeAtividadeSimplesNacional.Create(5, 6, Inicio, SemFim);
  Result[22] := TipoDfeAtividadeSimplesNacional.Create(5, 8, Inicio, SemFim);
  Result[23] := TipoDfeAtividadeSimplesNacional.Create(6, 12, Inicio, SemFim);
  Result[24] := TipoDfeAtividadeSimplesNacional.Create(15, 4, Inicio, SemFim);
  Result[25] := TipoDfeAtividadeSimplesNacional.Create(15, 5, Inicio, SemFim);
  Result[26] := TipoDfeAtividadeSimplesNacional.Create(15, 6, Inicio, SemFim);
  Result[27] := TipoDfeAtividadeSimplesNacional.Create(15, 8, Inicio, SemFim);
  Result[28] := TipoDfeAtividadeSimplesNacional.Create(15, 12, Inicio, SemFim);
end;

function CriarTransicoes: TransicaoAliquotaCompraGovSimplesArray;
begin
  SetLength(Result, 6);

  // V0050:279-284
  Result[0] := TransicaoAliquotaCompraGovSimples.Create(
    DecimalCalculo.DeTexto('0.00'), EncodeDate(2027, 1, 1),
    DateNullable.Create(EncodeDate(2028, 12, 31)));
  Result[1] := TransicaoAliquotaCompraGovSimples.Create(
    DecimalCalculo.DeTexto('0.10'), EncodeDate(2029, 1, 1),
    DateNullable.Create(EncodeDate(2029, 12, 31)));
  Result[2] := TransicaoAliquotaCompraGovSimples.Create(
    DecimalCalculo.DeTexto('0.20'), EncodeDate(2030, 1, 1),
    DateNullable.Create(EncodeDate(2030, 12, 31)));
  Result[3] := TransicaoAliquotaCompraGovSimples.Create(
    DecimalCalculo.DeTexto('0.30'), EncodeDate(2031, 1, 1),
    DateNullable.Create(EncodeDate(2031, 12, 31)));
  Result[4] := TransicaoAliquotaCompraGovSimples.Create(
    DecimalCalculo.DeTexto('0.40'), EncodeDate(2032, 1, 1),
    DateNullable.Create(EncodeDate(2032, 12, 31)));
  Result[5] := TransicaoAliquotaCompraGovSimples.Create(
    DecimalCalculo.DeTexto('1.00'), EncodeDate(2033, 1, 1),
    DateNullable.NullInstance);
end;

function CargaSimplesNacionalTeste: ParametrizacaoSimplesNacional;
begin
  Result := ParametrizacaoSimplesNacional.Create(0, CriarTiposReceita,
    CriarRegimes, CriarEnquadramentos, CriarTiposDfeCalculo, CriarAtividades,
    CriarTiposDfeAtividade, CriarTransicoes);
end;

end.
