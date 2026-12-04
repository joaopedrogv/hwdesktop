unit AliquotasSimplesNacionalCadastroFrame;

interface

uses
  System.SysUtils, System.Classes, Vcl.StdCtrls, Vcl.Mask, hw_edits_dx, CadastroEditorFrame, EditorCadastro,
  AliquotasSimplesNacionalCadastroView, AliquotasSimplesNacionalCadastroPresenter,
  AliquotasEfetivasSimplesEtdUnit, ValidationPanelFrame,
  BcdNullableUnit, FmtBcd, BooleanNullableUnit, Vcl.Controls, System.ImageList, Vcl.ImgList, Vcl.Forms, Vcl.ExtCtrls;

type
  TfrmAliquotasSimplesNacionalCadastroFrame = class(TfrmCadastroEditor,
    IAliquotasSimplesNacionalCadastroView)
    lblPeriodo: TLabel;
    edPeriodo: TMaskEdit;
    lblFatorR: TLabel;
    cbFatorR: TComboBox;
    lblCbs: TLabel;
    lblIbs: TLabel;
    lblAnexo1: TLabel;
    edAnexo1Cbs: TEditHw;
    edAnexo1Ibs: TEditHw;
    lblAnexo2: TLabel;
    edAnexo2Cbs: TEditHw;
    edAnexo2Ibs: TEditHw;
    lblAnexo3: TLabel;
    edAnexo3Cbs: TEditHw;
    edAnexo3Ibs: TEditHw;
    lblAnexo3SemRedistribuicao: TLabel;
    edAnexo3SemRedistribuicaoCbs: TEditHw;
    edAnexo3SemRedistribuicaoIbs: TEditHw;
    lblAnexo4: TLabel;
    edAnexo4Cbs: TEditHw;
    edAnexo4Ibs: TEditHw;
    lblAnexo4SemRedistribuicao: TLabel;
    edAnexo4SemRedistribuicaoCbs: TEditHw;
    edAnexo4SemRedistribuicaoIbs: TEditHw;
    lblAnexo5: TLabel;
    edAnexo5Cbs: TEditHw;
    edAnexo5Ibs: TEditHw;
    lblAnexo5SemRedistribuicao: TLabel;
    edAnexo5SemRedistribuicaoCbs: TEditHw;
    edAnexo5SemRedistribuicaoIbs: TEditHw;
  private
    // A alteração recebe uma cópia independente do registro carregado; o frame libera o rascunho ao ser destruído,
    // junto com a aba.
    FRascunho: AliquotasEfetivasSimplesEtd;
    procedure CarregarOpcoesFatorR;
    function GetPresenter: TAliquotasSimplesNacionalCadastroPresenter;
    // Não valida nem grava: validação pertence ao domínio, a gravação ao apresentador.
    function AplicarCamposAoRascunho: Boolean;
    procedure PreencherCampos(const AAliquotas: AliquotasEfetivasSimplesEtd);
    // Não libera o rascunho, que pertence ao ciclo da aba.
    procedure LimparCampos;
    function FatorRSelecionado: BooleanNullable;
    procedure PosicionarFatorR(const AValor: BooleanNullable);
    property Presenter: TAliquotasSimplesNacionalCadastroPresenter read GetPresenter;
  public
    constructor Create(AOwner: TComponent; const AHost: IEditorCadastroHost); override;
    destructor Destroy; override;
    // A composição entrega o apresentador ao frame, que passa a liberá-lo.
    procedure ConfigurarPresenter(APresenter: TAliquotasSimplesNacionalCadastroPresenter);
    function PrepararInclusao: Boolean;
    // A linha recebida não é assumida: o frame guarda uma cópia própria.
    function PrepararAlteracao(const AAliquotas: AliquotasEfetivasSimplesEtd): Boolean;
    function HasPendingChanges: Boolean; override;
    function TryFocus: Boolean; override;
  protected
    function Salvar: Boolean; override;
  end;

implementation

{$R *.dfm}

uses
  AliquotasSimplesTypesUnit, ValidationEntityOutputUnit, AliquotasEfetivasSimplesMetadataUnit;

function LerAliquota(const AAtributo: string; const AEdit: TEditHw;
  var AInvalidos: ValidationEntityOutput): BcdNullable;
var
  valor: TBcd;
begin
  if AEdit.IsNull then
    Result := BcdNullable.NullInstance()
  else if AEdit.TryGetBcd(valor) then
    Result := BcdNullable.Create(valor)
  else
  begin
    AInvalidos.Add(AAtributo, 'Informe um número válido, com até 3 inteiros e 5 casas decimais.');
    Result := BcdNullable.NullInstance();
  end;
end;

function LerPar(const AAtributo: string; const AEditCbs, AEditIbs: TEditHw;
  var AInvalidos: ValidationEntityOutput): ParAliquotasSimples;
begin
  Result := ParAliquotasSimples.Create(
    LerAliquota(AAtributo + '.PCBS', AEditCbs, AInvalidos),
    LerAliquota(AAtributo + '.PIBS', AEditIbs, AInvalidos));
end;

procedure CarregarAliquota(const AEdit: TEditHw; const AValor: BcdNullable);
begin
  AEdit.UpdateValue(AValor.Value, AValor.IsNull);
end;

constructor TfrmAliquotasSimplesNacionalCadastroFrame.Create(AOwner: TComponent;
  const AHost: IEditorCadastroHost);
begin
  inherited Create(AOwner, AHost);

  // A base carrega o DFM antes deste trecho, portanto as opções podem ser montadas aqui.
  CarregarOpcoesFatorR;

  fraValidacao.Bind('Periodo', edPeriodo, '');
  fraValidacao.Bind('FatorR', cbFatorR, '');
  fraValidacao.Bind('AnexoI.PCBS', edAnexo1Cbs, '');
  fraValidacao.Bind('AnexoI.PIBS', edAnexo1Ibs, '');
  fraValidacao.Bind('AnexoII.PCBS', edAnexo2Cbs, '');
  fraValidacao.Bind('AnexoII.PIBS', edAnexo2Ibs, '');
  fraValidacao.Bind('AnexoIII.PCBS', edAnexo3Cbs, '');
  fraValidacao.Bind('AnexoIII.PIBS', edAnexo3Ibs, '');
  fraValidacao.Bind('AnexoIIISemRedistribuicao.PCBS', edAnexo3SemRedistribuicaoCbs, '');
  fraValidacao.Bind('AnexoIIISemRedistribuicao.PIBS', edAnexo3SemRedistribuicaoIbs, '');
  fraValidacao.Bind('AnexoIV.PCBS', edAnexo4Cbs, '');
  fraValidacao.Bind('AnexoIV.PIBS', edAnexo4Ibs, '');
  fraValidacao.Bind('AnexoIVSemRedistribuicao.PCBS', edAnexo4SemRedistribuicaoCbs, '');
  fraValidacao.Bind('AnexoIVSemRedistribuicao.PIBS', edAnexo4SemRedistribuicaoIbs, '');
  fraValidacao.Bind('AnexoV.PCBS', edAnexo5Cbs, '');
  fraValidacao.Bind('AnexoV.PIBS', edAnexo5Ibs, '');
  fraValidacao.Bind('AnexoVSemRedistribuicao.PCBS', edAnexo5SemRedistribuicaoCbs, '');
  fraValidacao.Bind('AnexoVSemRedistribuicao.PIBS', edAnexo5SemRedistribuicaoIbs, '');
end;

destructor TfrmAliquotasSimplesNacionalCadastroFrame.Destroy;
begin
  FreeAndNil(FRascunho);
  inherited;
end;

procedure TfrmAliquotasSimplesNacionalCadastroFrame.ConfigurarPresenter(
  APresenter: TAliquotasSimplesNacionalCadastroPresenter);
begin
  if APresenter = nil then
    raise Exception.Create('O apresentador do cadastro de Alíquotas do Simples Nacional não foi informado.');

  AssociarPresenter(APresenter);
end;

function TfrmAliquotasSimplesNacionalCadastroFrame.GetPresenter: TAliquotasSimplesNacionalCadastroPresenter;
begin
  Result := TAliquotasSimplesNacionalCadastroPresenter(PresenterCadastro);
end;

procedure TfrmAliquotasSimplesNacionalCadastroFrame.CarregarOpcoesFatorR;
begin
  cbFatorR.Items.Clear;
  cbFatorR.Items.Add('Não informado');
  cbFatorR.Items.Add('Sim');
  cbFatorR.Items.Add('Não');
  cbFatorR.ItemIndex := 0;
end;

procedure TfrmAliquotasSimplesNacionalCadastroFrame.LimparCampos;
begin
  edPeriodo.ReadOnly := False;
  edPeriodo.Clear;

  cbFatorR.ItemIndex := 0;

  edAnexo1Cbs.Clear;
  edAnexo1Ibs.Clear;
  edAnexo2Cbs.Clear;
  edAnexo2Ibs.Clear;
  edAnexo3Cbs.Clear;
  edAnexo3Ibs.Clear;
  edAnexo3SemRedistribuicaoCbs.Clear;
  edAnexo3SemRedistribuicaoIbs.Clear;
  edAnexo4Cbs.Clear;
  edAnexo4Ibs.Clear;
  edAnexo4SemRedistribuicaoCbs.Clear;
  edAnexo4SemRedistribuicaoIbs.Clear;
  edAnexo5Cbs.Clear;
  edAnexo5Ibs.Clear;
  edAnexo5SemRedistribuicaoCbs.Clear;
  edAnexo5SemRedistribuicaoIbs.Clear;

  fraValidacao.Limpar;
end;

procedure TfrmAliquotasSimplesNacionalCadastroFrame.PreencherCampos(
  const AAliquotas: AliquotasEfetivasSimplesEtd);
begin
  if AAliquotas.Periodo <> '' then
    edPeriodo.Text := AAliquotas.Periodo;
  edPeriodo.ReadOnly := True;

  PosicionarFatorR(AAliquotas.FatorR);

  CarregarAliquota(edAnexo1Cbs, AAliquotas.AnexoI.PCBS);
  CarregarAliquota(edAnexo1Ibs, AAliquotas.AnexoI.PIBS);
  CarregarAliquota(edAnexo2Cbs, AAliquotas.AnexoII.PCBS);
  CarregarAliquota(edAnexo2Ibs, AAliquotas.AnexoII.PIBS);
  CarregarAliquota(edAnexo3Cbs, AAliquotas.AnexoIII.PCBS);
  CarregarAliquota(edAnexo3Ibs, AAliquotas.AnexoIII.PIBS);
  CarregarAliquota(edAnexo3SemRedistribuicaoCbs, AAliquotas.AnexoIIISemRedistribuicao.PCBS);
  CarregarAliquota(edAnexo3SemRedistribuicaoIbs, AAliquotas.AnexoIIISemRedistribuicao.PIBS);
  CarregarAliquota(edAnexo4Cbs, AAliquotas.AnexoIV.PCBS);
  CarregarAliquota(edAnexo4Ibs, AAliquotas.AnexoIV.PIBS);
  CarregarAliquota(edAnexo4SemRedistribuicaoCbs, AAliquotas.AnexoIVSemRedistribuicao.PCBS);
  CarregarAliquota(edAnexo4SemRedistribuicaoIbs, AAliquotas.AnexoIVSemRedistribuicao.PIBS);
  CarregarAliquota(edAnexo5Cbs, AAliquotas.AnexoV.PCBS);
  CarregarAliquota(edAnexo5Ibs, AAliquotas.AnexoV.PIBS);
  CarregarAliquota(edAnexo5SemRedistribuicaoCbs, AAliquotas.AnexoVSemRedistribuicao.PCBS);
  CarregarAliquota(edAnexo5SemRedistribuicaoIbs, AAliquotas.AnexoVSemRedistribuicao.PIBS);
end;

function TfrmAliquotasSimplesNacionalCadastroFrame.FatorRSelecionado: BooleanNullable;
begin
  case cbFatorR.ItemIndex of
    1:
      Result := BooleanNullable.Create(True);
    2:
      Result := BooleanNullable.Create(False);
  else
    Result := BooleanNullable.NullInstance();
  end;
end;

procedure TfrmAliquotasSimplesNacionalCadastroFrame.PosicionarFatorR(const AValor: BooleanNullable);
begin
  if AValor.IsNull then
    cbFatorR.ItemIndex := 0
  else if AValor.Value then
    cbFatorR.ItemIndex := 1
  else
    cbFatorR.ItemIndex := 2;
end;

function TfrmAliquotasSimplesNacionalCadastroFrame.PrepararInclusao: Boolean;
begin
  FreeAndNil(FRascunho);
  LimparCampos;

  FRascunho := AliquotasEfetivasSimplesEtd.Create;
  Result := True;
end;

function TfrmAliquotasSimplesNacionalCadastroFrame.PrepararAlteracao(
  const AAliquotas: AliquotasEfetivasSimplesEtd): Boolean;
begin
  if AAliquotas = nil then
    raise Exception.Create('A linha de alíquotas da alteração não foi informada.');

  FreeAndNil(FRascunho);
  FRascunho := AliquotasEfetivasSimplesEtd.Create(
    AAliquotas.Id, AAliquotas.CodEmpresa, AAliquotas.Periodo, AAliquotas.FatorR,
    AAliquotas.AnexoI, AAliquotas.AnexoII, AAliquotas.AnexoIII, AAliquotas.AnexoIIISemRedistribuicao,
    AAliquotas.AnexoIV, AAliquotas.AnexoIVSemRedistribuicao, AAliquotas.AnexoV,
    AAliquotas.AnexoVSemRedistribuicao, AAliquotas.DataCadastro, AAliquotas.DataAlteracao);

  LimparCampos;
  PreencherCampos(FRascunho);
  Result := True;
end;

function TfrmAliquotasSimplesNacionalCadastroFrame.Salvar: Boolean;
begin
  Result := False;

  fraValidacao.Limpar;
  if not AplicarCamposAoRascunho then
    Exit;

  Result := Presenter.Salvar(FRascunho);
end;

function TfrmAliquotasSimplesNacionalCadastroFrame.AplicarCamposAoRascunho: Boolean;
var
  invalidos: ValidationEntityOutput;
begin
  Result := False;
  if FRascunho = nil then
    Exit;

  invalidos := ValidationEntityOutput.Create(TAliquotasEfetivasSimplesMetadata.GetMetadata());

  if not edPeriodo.ReadOnly then
    FRascunho.Periodo := edPeriodo.Text;

  FRascunho.FatorR := FatorRSelecionado;
  FRascunho.AnexoI := LerPar('AnexoI', edAnexo1Cbs, edAnexo1Ibs, invalidos);
  FRascunho.AnexoII := LerPar('AnexoII', edAnexo2Cbs, edAnexo2Ibs, invalidos);
  FRascunho.AnexoIII := LerPar('AnexoIII', edAnexo3Cbs, edAnexo3Ibs, invalidos);
  FRascunho.AnexoIIISemRedistribuicao := LerPar('AnexoIIISemRedistribuicao',
    edAnexo3SemRedistribuicaoCbs, edAnexo3SemRedistribuicaoIbs, invalidos);
  FRascunho.AnexoIV := LerPar('AnexoIV', edAnexo4Cbs, edAnexo4Ibs, invalidos);
  FRascunho.AnexoIVSemRedistribuicao := LerPar('AnexoIVSemRedistribuicao',
    edAnexo4SemRedistribuicaoCbs, edAnexo4SemRedistribuicaoIbs, invalidos);
  FRascunho.AnexoV := LerPar('AnexoV', edAnexo5Cbs, edAnexo5Ibs, invalidos);
  FRascunho.AnexoVSemRedistribuicao := LerPar('AnexoVSemRedistribuicao',
    edAnexo5SemRedistribuicaoCbs, edAnexo5SemRedistribuicaoIbs, invalidos);

  if not invalidos.IsValid() then
  begin
    ShowValidation(invalidos);
    Exit;
  end;

  Result := True;
end;

function TfrmAliquotasSimplesNacionalCadastroFrame.HasPendingChanges: Boolean;
begin
  Result := FRascunho <> nil;
end;

function TfrmAliquotasSimplesNacionalCadastroFrame.TryFocus: Boolean;
begin
  Result := fraValidacao.FocarPrimeiroErro;
  if Result then
    Exit;

  // Sem erro vinculado, o primeiro campo editável recebe o foco.
  if (not edPeriodo.ReadOnly) and edPeriodo.CanFocus then
    edPeriodo.SetFocus
  else if cbFatorR.CanFocus then
    cbFatorR.SetFocus
  else if edAnexo1Cbs.CanFocus then
    edAnexo1Cbs.SetFocus
  else
    Exit;

  Result := True;
end;

end.
