unit AliquotaImpostoSeletivoAnaliseUnit;

// Java: source/src/main/java/br/gov/serpro/rtc/domain/service/ProcessamentoItemService.java#analisarAliquotaImpostoSeletivo,existeIncidenciaImpostoSeletivo

interface

uses
  TipoComunsUnit,
  ItemCalculoInputUnit,
  AliquotaImpostoSeletivoModelUnit,
  IAliquotaAdValoremProdutoRepositoryUnit,
  IAliquotaAdValoremServicoRepositoryUnit,
  IAliquotaAdRemProdutoRepositoryUnit;

type
  AliquotaImpostoSeletivoAnalise = class
  private
    FAliqAdValoremProdutoRepo: IAliquotaAdValoremProdutoRepository;
    FAliqAdValoremServicoRepo: IAliquotaAdValoremServicoRepository;
    FAliqAdRemProdutoRepo: IAliquotaAdRemProdutoRepository;
  public
    constructor Create(
      const AAliqAdValoremProdutoRepo: IAliquotaAdValoremProdutoRepository;
      const AAliqAdValoremServicoRepo: IAliquotaAdValoremServicoRepository;
      const AAliqAdRemProdutoRepo: IAliquotaAdRemProdutoRepository
    );

    function Analisar(const Item: ItemCalculoInput; Data: TDate): AliquotaImpostoSeletivoModel;
    function ExisteIncidencia(const Ncm, Nbs: string; Data: TDate): Boolean;
  end;

implementation

uses
  SysUtils,
  TipoTributoEnumUnit,
  CurrencyNullableUnit,
  AliquotasNominaisImpostoSeletivoUnit,
  AliquotaAdRemModelUnit;

{ AliquotaImpostoSeletivoAnalise }

constructor AliquotaImpostoSeletivoAnalise.Create(
  const AAliqAdValoremProdutoRepo: IAliquotaAdValoremProdutoRepository;
  const AAliqAdValoremServicoRepo: IAliquotaAdValoremServicoRepository;
  const AAliqAdRemProdutoRepo: IAliquotaAdRemProdutoRepository
);
begin
  FAliqAdValoremProdutoRepo := AAliqAdValoremProdutoRepo;
  FAliqAdValoremServicoRepo := AAliqAdValoremServicoRepo;
  FAliqAdRemProdutoRepo := AAliqAdRemProdutoRepo;
end;

function AliquotaImpostoSeletivoAnalise.Analisar(
  const Item: ItemCalculoInput; Data: TDate
): AliquotaImpostoSeletivoModel;
var
  ncm, nbs, unidadeMedida: string;
  aliqAdValorem: CurrencyNullable;
  aliqAdRem: CurrencyNullable;
  aliquotasIS: AliquotasNominaisImpostoSeletivo;
  aliquota: AliquotaAdRemModel;
begin
  ncm := Trim(Item.NCM);
  nbs := Trim(Item.NBS);
  aliqAdRem.SetNull();
  unidadeMedida := '';

  // As nominais do IS só valem quando o grupo impostoSeletivo do item existe.
  if Item.ImpostoSeletivo.IsNull then
    aliquotasIS := AliquotasNominaisImpostoSeletivo.NullInstance()
  else
    aliquotasIS := Item.AliquotasNominais.ImpostoSeletivo;

  if aliquotasIS.IsNull then
    aliqAdValorem := CurrencyNullable.NullInstance()
  else
  begin
    aliqAdValorem := aliquotasIS.AdValorem;
    if not aliquotasIS.AdRem.IsNull then
    begin
      aliqAdRem := aliquotasIS.AdRem;
      unidadeMedida := Item.ImpostoSeletivo.Unidade;
    end;
  end;

  if Length(ncm) = 8 then
  begin
    if aliqAdValorem.IsNull then
      aliqAdValorem := FAliqAdValoremProdutoRepo.ObterAliquota(ncm, tbtIS, Data);

    if aliqAdRem.IsNull then
    begin
      aliquota := FAliqAdRemProdutoRepo.ObterAliquotaAdRem(ncm, tbtIS, Data);

      if not aliquota.IsNull() then
      begin
        aliqAdRem.SetValue(aliquota.Valor);
        unidadeMedida := aliquota.UnidadeMedida;
      end;
    end;

    if not aliqAdValorem.IsNull or not aliqAdRem.IsNull then
      Result := AliquotaImpostoSeletivoModel.Create(aliqAdValorem, aliqAdRem, unidadeMedida)
    else
      Result := AliquotaImpostoSeletivoModel.NullInstance();
  end
  else if Length(nbs) = 9 then
  begin
    if aliqAdValorem.IsNull then
      aliqAdValorem := FAliqAdValoremServicoRepo.ObterAliquotaAdValorem(nbs, tbtIS, {null} 0, Data);

    if not aliqAdValorem.IsNull or not aliqAdRem.IsNull then
      Result := AliquotaImpostoSeletivoModel.Create(aliqAdValorem, aliqAdRem, unidadeMedida)
    else
      Result := AliquotaImpostoSeletivoModel.NullInstance();
  end
  else
    Result := AliquotaImpostoSeletivoModel.NullInstance();
end;

function AliquotaImpostoSeletivoAnalise.ExisteIncidencia(
  const Ncm, Nbs: string; Data: TDate
): Boolean;
var
  ncmCompleto, nbsCompleto: string;
begin
  ncmCompleto := Trim(Ncm);
  nbsCompleto := Trim(Nbs);

  if Length(ncmCompleto) = 8 then
    Result := FAliqAdValoremProdutoRepo.ExisteNcmAdValorem(ncmCompleto, Data)
      or FAliqAdRemProdutoRepo.ExisteAliquotaAdRem(ncmCompleto, Data)
  else if Length(nbsCompleto) = 9 then
    Result := FAliqAdValoremServicoRepo.ExisteNbsAdValorem(nbsCompleto, Data)
  else
    Result := False;
end;

end.
