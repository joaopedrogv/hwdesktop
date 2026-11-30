unit SalvarOperacaoFiscalIsUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IDataBaseConnectionUnit,
  IOperacoesFiscaisIsRepositoryUnit,
  IRegrasFiscaisIsRepositoryUnit,
  IGruposFiscaisRepositoryUnit,
  IEntityValidatorUnit,
  OperacaoFiscalIsEtdUnit,
  CreateEntityUseCaseOutputUnit;

type
  SalvarOperacaoFiscalIsUseCase = class(BaseUseCase)
  private
    FOperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository;
    FRegrasFiscaisIsRepo: IRegrasFiscaisIsRepository;
    FGruposFiscaisRepo: IGruposFiscaisRepository;
    procedure ValidarVinculos(Input: OperacaoFiscalIsEtd; const Validator: IEntityValidator);
  public
    constructor Create(AConnection: IDataBaseConnection;
      AOperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository;
      ARegrasFiscaisIsRepo: IRegrasFiscaisIsRepository;
      AGruposFiscaisRepo: IGruposFiscaisRepository);

    function Executar(Input: OperacaoFiscalIsEtd): CreateEntityUseCaseOutPut;
  end;

implementation

uses
  SysUtils, EntityValidatorFactoryUnit, ITransactionUnit,
  TipoComunsUnit, TipoTributoFiscalEnumUnit,
  RegraFiscalIsEtdUnit, GrupoFiscalEtdUnit,
  OperacaoFiscalIbsCbsCondicaoEtdUnit, OperacaoFiscalIsMetadataUnit;

{ SalvarOperacaoFiscalIsUseCase }

constructor SalvarOperacaoFiscalIsUseCase.Create(AConnection: IDataBaseConnection;
  AOperacoesFiscaisIsRepo: IOperacoesFiscaisIsRepository;
  ARegrasFiscaisIsRepo: IRegrasFiscaisIsRepository;
  AGruposFiscaisRepo: IGruposFiscaisRepository);
begin
  inherited Create(AConnection);
  FOperacoesFiscaisIsRepo := AOperacoesFiscaisIsRepo;
  FRegrasFiscaisIsRepo := ARegrasFiscaisIsRepo;
  FGruposFiscaisRepo := AGruposFiscaisRepo;
end;

procedure SalvarOperacaoFiscalIsUseCase.ValidarVinculos(Input: OperacaoFiscalIsEtd;
  const Validator: IEntityValidator);
var
  regra: RegraFiscalIsEtd;
  grupo: GrupoFiscalEtd;
begin
  regra := FRegrasFiscaisIsRepo.GetById(Input.RegraFiscalId);
  try
    if regra = nil then
      Validator.Add('RegraFiscalId', 'Regra Fiscal não encontrada no cadastro do Imposto Seletivo.');
  finally
    regra.Free;
  end;

  if Input.GrupoFiscalId.IsNullOrWhiteSpace() then
    Exit;

  grupo := FGruposFiscaisRepo.GetById(Input.GrupoFiscalId.Value);
  try
    if (grupo = nil) or (grupo.TipoTributo <> tfIS) then
      Validator.Add('GrupoFiscalId', 'Grupo Fiscal não pertence ao tributo Imposto Seletivo.');
  finally
    grupo.Free;
  end;
end;

function SalvarOperacaoFiscalIsUseCase.Executar(Input: OperacaoFiscalIsEtd): CreateEntityUseCaseOutPut;
var
  validator: IEntityValidator;
  erros: TArrayString;
  i: Integer;
  saida: CreateEntityUseCaseOutPut;
  transacao: ITransaction;
begin
  Input.Condicoes := OperacaoFiscalIbsCbsCondicoes.Normalizar(Input.Condicoes);

  validator := EntityValidatorFactory.Builder(TOperacaoFiscalIsMetadata.GetMetadata());

  validator.Field('OperacaoInternaId', Input.OperacaoInternaId)
    .IsRequired();

  validator.Field('RegraFiscalId', Input.RegraFiscalId)
    .IsRequired();

  validator.FieldD('InicioVigencia', Input.InicioVigencia)
    .IsRequired();

  validator.Field('FimVigencia', Input.FimVigencia)
    .HasMinValue( Input.InicioVigencia, 'Final da vigência [@Value] menor que início [@MinValue] ' );

  if Length(Input.EmpresasId) = 0 then
    validator.Add('EmpresasId', 'Selecione ao menos uma empresa.');

  if not OperacaoFiscalIbsCbsCondicoes.Validar(Input.Condicoes, erros) then
    for i := 0 to High(erros) do
      validator.Add('Condicoes', erros[i]);

  if validator.IsValid() then
    ValidarVinculos(Input, validator);

  if not validator.IsValid() then
    Result := CreateEntityUseCaseOutPut.Create( validator.Result() )

  else
  begin
    // A transacao cobre a gravacao e a releitura do agregado feita pelo
    // repositorio; a saida so e confirmada depois de montada.
    saida := nil;
    transacao := FConnection.BeginTransaction();
    try
      try
        if Input.Id = '' then
          saida := CreateEntityUseCaseOutPut.Create(
            FOperacoesFiscaisIsRepo.Post( Input )
          )
        else
          saida := CreateEntityUseCaseOutPut.Create(
            FOperacoesFiscaisIsRepo.Put( Input )
          );

        transacao.Commit();
        Result := saida;
      except
        on E: Exception do
        begin
          transacao.Rollback();
          FreeAndNil(saida);
          raise;
        end;
      end;
    finally
      transacao.FreeTransaction();
    end;
  end;
end;

end.
