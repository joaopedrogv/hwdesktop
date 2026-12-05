unit InsumoSimplesFixturesUnit;

interface

uses
  SysUtils,
  DateAndTimeNullableUnit,
  IntegerNullableUnit,
  BooleanNullableUnit,
  DecimalCalculoUnit,
  DecimalCalculoNullableUnit,
  VocabularioRegimeSimplesEnumUnit,
  CodigoRegimeApuracaoSimplesEnumUnit,
  DestinoValorSimplesEnumUnit,
  DestinoValorSimplesNullableUnit,
  TipoReceitaBrutaSimplesUnit,
  RegimeApuracaoSimplesUnit,
  MotivoEstadoSimplesDomainUnit,
  SimplesNacionalCalculoServiceUnit;

function TipoReceita(ACodigo: Integer): TipoReceitaBrutaSimples;
function TipoReceitaComIsNaReceitaBruta(ACodigo: Integer): TipoReceitaBrutaSimples;
function RegimeCrt1: RegimeApuracaoSimples;
function RegimeCrt2: RegimeApuracaoSimples;
function RegimeCrt3TpRegime2: RegimeApuracaoSimples;
function Insumo(ARegime: RegimeApuracaoSimples; ATpRBSN: Integer;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN,
  APCBSSN: string): InsumoCalculoSimples; overload;
function Insumo(ARegime: RegimeApuracaoSimples;
  const ATipoReceita: TipoReceitaBrutaSimples;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN,
  APCBSSN: string): InsumoCalculoSimples; overload;
function Insumo(ARegime: RegimeApuracaoSimples; ATpRBSN: Integer;
  const AMotivo: MotivoEstadoSimplesDomain;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN,
  APCBSSN: string): InsumoCalculoSimples; overload;
function Insumo(ARegime: RegimeApuracaoSimples; ATpRBSN: Integer;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN, APCBSSN: string;
  ATpEnteGov: Integer; const AFatorTransicao: string): InsumoCalculoSimples;
  overload;
function InsumoComCasasAliquota(ARegime: RegimeApuracaoSimples;
  ATpRBSN: Integer;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN, APCBSSN: string;
  ACasasAliquotaCalculo: Integer): InsumoCalculoSimples;
function InsumoPadrao(ARegime: RegimeApuracaoSimples;
  ATpRBSN: Integer): InsumoCalculoSimples;

implementation

function DecimalOpcional(const ATexto: string): DecimalCalculoNullable;
begin
  if ATexto = '' then
    Result := DecimalCalculoNullable.Nulo
  else
    Result := DecimalCalculoNullable.Create(DecimalCalculo.DeTexto(ATexto));
end;

function CriarTipoReceita(ACodigo: Integer;
  AImpostoSeletivoCompoeReceita: Boolean): TipoReceitaBrutaSimples;
var
  InicioVigencia: TDateTime;
begin
  InicioVigencia := EncodeDate(2027, 1, 1);
  case ACodigo of
    0:
      Result := TipoReceitaBrutaSimples.Create(0, vrsCrt, False,
        'Não é receita bruta', False, DecimalCalculo.DeTexto('0.0'), False,
        False, False, AImpostoSeletivoCompoeReceita, InicioVigencia,
        DateNullable.NullInstance);
    1:
      Result := TipoReceitaBrutaSimples.Create(1, vrsCrt, False,
        'Receita bruta - interna', True, DecimalCalculo.DeTexto('1.0'), False,
        True, True, AImpostoSeletivoCompoeReceita, InicioVigencia,
        DateNullable.NullInstance);
    2:
      Result := TipoReceitaBrutaSimples.Create(2, vrsCrt, False,
        'Receita bruta - interna sem cálculo de IBS e CBS', True,
        DecimalCalculo.DeTexto('0.0'), False, False, True,
        AImpostoSeletivoCompoeReceita, InicioVigencia,
        DateNullable.NullInstance);
    3:
      Result := TipoReceitaBrutaSimples.Create(3, vrsCrt, False,
        'Receita bruta - exportação direta', True,
        DecimalCalculo.DeTexto('0.0'), False, False, True,
        AImpostoSeletivoCompoeReceita, InicioVigencia,
        DateNullable.NullInstance);
    4:
      Result := TipoReceitaBrutaSimples.Create(4, vrsCrt, False,
        'Receita bruta - exportação indireta', True,
        DecimalCalculo.DeTexto('1.0'), True, True, True,
        AImpostoSeletivoCompoeReceita, InicioVigencia,
        DateNullable.NullInstance);
    5:
      Result := TipoReceitaBrutaSimples.Create(5, vrsCrt, False,
        'Receita bruta - mercado interno e exportação', True,
        DecimalCalculo.DeTexto('0.5'), False, True, True,
        AImpostoSeletivoCompoeReceita, InicioVigencia,
        DateNullable.NullInstance);
    9:
      Result := TipoReceitaBrutaSimples.Create(9, vrsCrt, False,
        'Fornecimento incompatível com SN', True,
        DecimalCalculo.DeTexto('0.0'), False, False, False,
        AImpostoSeletivoCompoeReceita, InicioVigencia,
        DateNullable.NullInstance);
  else
    raise Exception.CreateFmt('tpRBSN sem carga: %d', [ACodigo]);
  end;
end;

function TipoReceita(ACodigo: Integer): TipoReceitaBrutaSimples;
begin
  Result := CriarTipoReceita(ACodigo, False);
end;

function TipoReceitaComIsNaReceitaBruta(
  ACodigo: Integer): TipoReceitaBrutaSimples;
begin
  Result := CriarTipoReceita(ACodigo, True);
end;

function RegimeCrt1: RegimeApuracaoSimples;
begin
  Result := RegimeApuracaoSimples.Create(1, craSnPleno, True,
    BooleanNullable.Create(True), DestinoValorSimplesNullable.Create(dvsDevido),
    DestinoValorSimplesNullable.Create(dvsPendenteSuspenso),
    EncodeDate(2027, 1, 1), DateNullable.NullInstance);
end;

function RegimeCrt2: RegimeApuracaoSimples;
begin
  Result := RegimeApuracaoSimples.Create(2, craSnSublimite, True,
    BooleanNullable.Create(False), DestinoValorSimplesNullable.Create(dvsDevido),
    DestinoValorSimplesNullable.Create(dvsPendenteSuspenso),
    EncodeDate(2027, 1, 1), DateNullable.NullInstance);
end;

function RegimeCrt3TpRegime2: RegimeApuracaoSimples;
begin
  Result := RegimeApuracaoSimples.Create(3, craPendente, True,
    BooleanNullable.Create(True),
    DestinoValorSimplesNullable.Create(dvsPendenteSuspenso),
    DestinoValorSimplesNullable.Create(dvsZero), EncodeDate(2027, 1, 1),
    DateNullable.NullInstance);
end;

function CriarInsumo(const ARegime: RegimeApuracaoSimples;
  const ATipoReceita: TipoReceitaBrutaSimples;
  const AMotivo: MotivoEstadoSimplesDomain;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN, APCBSSN: string;
  const ATpEnteGov: IntegerNullable;
  const AFatorTransicaoCompraGov: DecimalCalculoNullable;
  const ACasasAliquotaCalculo: IntegerNullable): InsumoCalculoSimples;
begin
  Result := InsumoCalculoSimples.Create(ARegime, ATipoReceita, AMotivo,
    DecimalOpcional(ABaseCalculo), DecimalOpcional(AValorImpostoSeletivo),
    DecimalOpcional(APIBSSN), DecimalOpcional(APCBSSN), ATpEnteGov,
    AFatorTransicaoCompraGov, ACasasAliquotaCalculo);
end;

function Insumo(ARegime: RegimeApuracaoSimples; ATpRBSN: Integer;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN,
  APCBSSN: string): InsumoCalculoSimples;
begin
  Result := CriarInsumo(ARegime, TipoReceita(ATpRBSN),
    MotivoEstadoSimplesDomain.NullInstance, ABaseCalculo, AValorImpostoSeletivo,
    APIBSSN, APCBSSN, IntegerNullable.NullInstance,
    DecimalCalculoNullable.Nulo, IntegerNullable.NullInstance);
end;

function Insumo(ARegime: RegimeApuracaoSimples;
  const ATipoReceita: TipoReceitaBrutaSimples;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN,
  APCBSSN: string): InsumoCalculoSimples;
begin
  Result := CriarInsumo(ARegime, ATipoReceita,
    MotivoEstadoSimplesDomain.NullInstance, ABaseCalculo, AValorImpostoSeletivo,
    APIBSSN, APCBSSN, IntegerNullable.NullInstance,
    DecimalCalculoNullable.Nulo, IntegerNullable.NullInstance);
end;

function Insumo(ARegime: RegimeApuracaoSimples; ATpRBSN: Integer;
  const AMotivo: MotivoEstadoSimplesDomain;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN,
  APCBSSN: string): InsumoCalculoSimples;
begin
  Result := CriarInsumo(ARegime, TipoReceita(ATpRBSN), AMotivo,
    ABaseCalculo, AValorImpostoSeletivo, APIBSSN, APCBSSN,
    IntegerNullable.NullInstance, DecimalCalculoNullable.Nulo,
    IntegerNullable.NullInstance);
end;

function Insumo(ARegime: RegimeApuracaoSimples; ATpRBSN: Integer;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN, APCBSSN: string;
  ATpEnteGov: Integer; const AFatorTransicao: string): InsumoCalculoSimples;
begin
  Result := CriarInsumo(ARegime, TipoReceita(ATpRBSN),
    MotivoEstadoSimplesDomain.NullInstance, ABaseCalculo, AValorImpostoSeletivo,
    APIBSSN, APCBSSN, IntegerNullable.Create(ATpEnteGov),
    DecimalOpcional(AFatorTransicao), IntegerNullable.NullInstance);
end;

function InsumoComCasasAliquota(ARegime: RegimeApuracaoSimples;
  ATpRBSN: Integer;
  const ABaseCalculo, AValorImpostoSeletivo, APIBSSN, APCBSSN: string;
  ACasasAliquotaCalculo: Integer): InsumoCalculoSimples;
begin
  Result := CriarInsumo(ARegime, TipoReceita(ATpRBSN),
    MotivoEstadoSimplesDomain.NullInstance, ABaseCalculo, AValorImpostoSeletivo,
    APIBSSN, APCBSSN, IntegerNullable.NullInstance,
    DecimalCalculoNullable.Nulo, IntegerNullable.Create(ACasasAliquotaCalculo));
end;

function InsumoPadrao(ARegime: RegimeApuracaoSimples;
  ATpRBSN: Integer): InsumoCalculoSimples;
begin
  Result := Insumo(ARegime, ATpRBSN, '1000.00', '0.00', '1.25', '2.75');
end;

end.
