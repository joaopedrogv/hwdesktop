unit SalvarRegraFiscalIsUseCaseUnit;

interface

uses
  BaseUseCaseUnit,
  IDataBaseConnectionUnit,
  IRegrasFiscaisIsRepositoryUnit,
  IClassificacaoTributariaRepositoryUnit,
  RegraFiscalIsEtdUnit,
  CreateEntityUseCaseOutputUnit;

type
  SalvarRegraFiscalIsUseCase = class(BaseUseCase)
  private
    FRegrasFiscaisIsRepo: IRegrasFiscaisIsRepository;
    FClassificacaoRepo: IClassificacaoTributariaRepository;
  public
    constructor Create(AConnection: IDataBaseConnection;
      ARegrasFiscaisIsRepo: IRegrasFiscaisIsRepository;
      AClassificacaoRepo: IClassificacaoTributariaRepository);

    function Executar(Input: RegraFiscalIsEtd): CreateEntityUseCaseOutPut;
  end;

implementation

uses
  SysUtils, EntityValidatorFactoryUnit, IEntityValidatorUnit, ITransactionUnit,
  TipoTributoEnumUnit, ClassificacaoTributariaModelUnit;

{ SalvarRegraFiscalIsUseCase }

constructor SalvarRegraFiscalIsUseCase.Create(AConnection: IDataBaseConnection;
  ARegrasFiscaisIsRepo: IRegrasFiscaisIsRepository;
  AClassificacaoRepo: IClassificacaoTributariaRepository);
begin
  inherited Create(AConnection);
  FRegrasFiscaisIsRepo := ARegrasFiscaisIsRepo;
  FClassificacaoRepo := AClassificacaoRepo;
end;

function SalvarRegraFiscalIsUseCase.Executar(Input: RegraFiscalIsEtd): CreateEntityUseCaseOutPut;
var
  validator: IEntityValidator;
  classificacao: ClassificacaoTributariaModel;
  saida: CreateEntityUseCaseOutPut;
  transacao: ITransaction;
begin
  validator := EntityValidatorFactory.Builder();

  validator.Field('Descricao', Input.Descricao)
    .IsRequired().HasSize( 2, 128);

  validator.Field('CClassTrib', Input.CClassTrib)
    .IsRequired().HasSize( 6, 6 );

  validator.FieldD('InicioVigencia', Input.InicioVigencia)
    .IsRequired();

  validator.Field('FimVigencia', Input.FimVigencia)
    .HasMinValue( Input.InicioVigencia, 'Final da vigência [@Value] menor que início [@MinValue] ' );

  if validator.IsValid() then
  begin
    classificacao := FClassificacaoRepo.ObterClassificacaoTributaria(
      Input.CClassTrib, tbtIS, Input.InicioVigencia
    );

    if classificacao.IsNull then
      validator.Add('CClassTrib',
        'Classificação tributária não encontrada no catálogo do Imposto Seletivo para a data de início de vigência.');
  end;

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
            FRegrasFiscaisIsRepo.Post( Input )
          )
        else
          saida := CreateEntityUseCaseOutPut.Create(
            FRegrasFiscaisIsRepo.Put( Input )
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
