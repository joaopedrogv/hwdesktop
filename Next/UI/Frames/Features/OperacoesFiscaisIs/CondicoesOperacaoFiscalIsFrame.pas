unit CondicoesOperacaoFiscalIsFrame;

interface

uses
  System.Classes, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.CheckLst,
  OperacaoFiscalIbsCbsCondicaoEtdUnit, TipoComunsUnit;

type
  // Os checklists de condicao da operacao IS reutilizam o value object do IBS/CBS; a ligacao de tela fica propria desta
  // moldura.
  TfrmCondicoesOperacaoFiscalIsFrame = class(TFrame)
    gbTipoEmissao: TGroupBox;
    clbTipoEmissao: TCheckListBox;
    gbNatureza: TGroupBox;
    clbNatureza: TCheckListBox;
    gbTipoOrgaoPublico: TGroupBox;
    clbTipoOrgaoPublico: TCheckListBox;
  private
    // Codigos do dominio na mesma ordem dos itens; as marcas usam o codigo, nunca o texto apresentado.
    FCodigosTipoEmissao: TArrayInteger;
    FCodigosNatureza: TArrayInteger;
    FCodigosTipoOrgaoPublico: TArrayInteger;
    // Condicoes recebidas na carga: uma condicao que os checklists nao representam permanece aqui para o dominio
    // reportar a configuracao invalida em vez de descarta-la.
    FCarregadas: OperacaoFiscalIbsCbsCondicaoEtdArray;
    procedure CarregarCheckList(const ACheckList: TCheckListBox;
      const AAtributo: OperacaoFiscalIbsCbsCondicaoAtributo; var ACodigos: TArrayInteger);
    function CheckListDoAtributo(const AAtributo: OperacaoFiscalIbsCbsCondicaoAtributo): TCheckListBox;
    function CodigosDoAtributo(const AAtributo: OperacaoFiscalIbsCbsCondicaoAtributo): TArrayInteger;
    function ValoresMarcados(const ACheckList: TCheckListBox; const ACodigos: TArrayInteger): TArrayInteger;
    procedure LimparMarcas;
    procedure MarcarCondicao(const ACondicao: OperacaoFiscalIbsCbsCondicaoEtd);
    function CondicaoForaDoDominio(const ACondicao: OperacaoFiscalIbsCbsCondicaoEtd): Boolean;
    function AtributoNasCondicoes(const ACondicoes: OperacaoFiscalIbsCbsCondicaoEtdArray;
      const AAtributo: OperacaoFiscalIbsCbsCondicaoAtributo): Boolean;
  public
    // As opcoes das condicoes sao fixas: as listas sao montadas uma unica vez, depois da carga do DFM.
    procedure CarregarOpcoes;
    procedure Preencher(const ACondicoes: OperacaoFiscalIbsCbsCondicaoEtdArray);
    function Condicoes: OperacaoFiscalIbsCbsCondicaoEtdArray;
    procedure Limpar;
    function ControleFoco: TWinControl;
  end;

implementation

{$R *.dfm}

procedure TfrmCondicoesOperacaoFiscalIsFrame.CarregarOpcoes;
begin
  CarregarCheckList(clbTipoEmissao, ocaTipoEmissao, FCodigosTipoEmissao);
  CarregarCheckList(clbNatureza, ocaNaturezaEmissao, FCodigosNatureza);
  CarregarCheckList(clbTipoOrgaoPublico, ocaTipoOrgaoPublico, FCodigosTipoOrgaoPublico);
end;

procedure TfrmCondicoesOperacaoFiscalIsFrame.CarregarCheckList(const ACheckList: TCheckListBox;
  const AAtributo: OperacaoFiscalIbsCbsCondicaoAtributo; var ACodigos: TArrayInteger);
var
  I: Integer;
begin
  ACheckList.Items.Clear;

  ACodigos := OperacaoFiscalIbsCbsCondicoes.ValoresDoDominio(AAtributo);
  for I := 0 to High(ACodigos) do
    ACheckList.Items.Add(OperacaoFiscalIbsCbsCondicoes.DescricaoValor(AAtributo, ACodigos[I]));
end;

function TfrmCondicoesOperacaoFiscalIsFrame.CheckListDoAtributo(
  const AAtributo: OperacaoFiscalIbsCbsCondicaoAtributo): TCheckListBox;
begin
  case AAtributo of
    ocaTipoEmissao:
      Result := clbTipoEmissao;
    ocaNaturezaEmissao:
      Result := clbNatureza;
    ocaTipoOrgaoPublico:
      Result := clbTipoOrgaoPublico;
  else
    // Atributo sem editor (configuracao invalida): o dominio reporta na gravacao.
    Result := nil;
  end;
end;

function TfrmCondicoesOperacaoFiscalIsFrame.CodigosDoAtributo(
  const AAtributo: OperacaoFiscalIbsCbsCondicaoAtributo): TArrayInteger;
begin
  case AAtributo of
    ocaTipoEmissao:
      Result := FCodigosTipoEmissao;
    ocaNaturezaEmissao:
      Result := FCodigosNatureza;
    ocaTipoOrgaoPublico:
      Result := FCodigosTipoOrgaoPublico;
  else
    SetLength(Result, 0);
  end;
end;

function TfrmCondicoesOperacaoFiscalIsFrame.ValoresMarcados(const ACheckList: TCheckListBox;
  const ACodigos: TArrayInteger): TArrayInteger;
var
  I: Integer;
  Total: Integer;
begin
  SetLength(Result, Length(ACodigos));
  Total := 0;
  for I := 0 to High(ACodigos) do
    if ACheckList.Checked[I] then
    begin
      Result[Total] := ACodigos[I];
      Inc(Total);
    end;
  SetLength(Result, Total);
end;

procedure TfrmCondicoesOperacaoFiscalIsFrame.LimparMarcas;
var
  I: Integer;
begin
  for I := 0 to clbTipoEmissao.Items.Count - 1 do
    clbTipoEmissao.Checked[I] := False;
  for I := 0 to clbNatureza.Items.Count - 1 do
    clbNatureza.Checked[I] := False;
  for I := 0 to clbTipoOrgaoPublico.Items.Count - 1 do
    clbTipoOrgaoPublico.Checked[I] := False;
end;

procedure TfrmCondicoesOperacaoFiscalIsFrame.MarcarCondicao(
  const ACondicao: OperacaoFiscalIbsCbsCondicaoEtd);
var
  CheckList: TCheckListBox;
  Codigos: TArrayInteger;
  I: Integer;
begin
  CheckList := CheckListDoAtributo(ACondicao.Atributo);
  if CheckList = nil then
    Exit;

  Codigos := CodigosDoAtributo(ACondicao.Atributo);
  for I := 0 to High(Codigos) do
    if OperacaoFiscalIbsCbsCondicoes.Contem(ACondicao, Codigos[I]) then
      CheckList.Checked[I] := True;
end;

function TfrmCondicoesOperacaoFiscalIsFrame.CondicaoForaDoDominio(
  const ACondicao: OperacaoFiscalIbsCbsCondicaoEtd): Boolean;
var
  I: Integer;
begin
  // Atributo sem editor ou valor nao aceito: os checklists nao recriam a condicao.
  Result := ACondicao.Atributo = ocaInvalida;
  if Result then
    Exit;

  for I := 0 to High(ACondicao.Valores) do
    if not OperacaoFiscalIbsCbsCondicoes.CodigoValido(ACondicao.Atributo, ACondicao.Valores[I]) then
    begin
      Result := True;
      Exit;
    end;
end;

function TfrmCondicoesOperacaoFiscalIsFrame.AtributoNasCondicoes(
  const ACondicoes: OperacaoFiscalIbsCbsCondicaoEtdArray;
  const AAtributo: OperacaoFiscalIbsCbsCondicaoAtributo): Boolean;
var
  I: Integer;
begin
  // Cada atributo admite uma unica condicao no vinculo: se o atributo esta no conjunto, os checklists ja o representam.
  Result := False;
  for I := 0 to High(ACondicoes) do
    if ACondicoes[I].Atributo = AAtributo then
    begin
      Result := True;
      Exit;
    end;
end;

procedure TfrmCondicoesOperacaoFiscalIsFrame.Preencher(
  const ACondicoes: OperacaoFiscalIbsCbsCondicaoEtdArray);
var
  I: Integer;
begin
  Limpar;

  FCarregadas := Copy(ACondicoes, 0, Length(ACondicoes));
  for I := 0 to High(FCarregadas) do
    MarcarCondicao(FCarregadas[I]);
end;

function TfrmCondicoesOperacaoFiscalIsFrame.Condicoes: OperacaoFiscalIbsCbsCondicaoEtdArray;
var
  I: Integer;

  procedure Adicionar(const AAtributo: OperacaoFiscalIbsCbsCondicaoAtributo; const AValores: TArrayInteger);
  begin
    // Um atributo sem valor marcado nao vira condicao; o conjunto vazio nao e gravado.
    if Length(AValores) = 0 then
      Exit;

    SetLength(Result, Length(Result) + 1);
    Result[High(Result)] := OperacaoFiscalIbsCbsCondicaoEtd.Create(AAtributo, AValores);
  end;

begin
  SetLength(Result, 0);

  // A ordem segue o cadastro legado; o dominio normaliza valores e ordem antes de gravar.
  Adicionar(ocaTipoEmissao, ValoresMarcados(clbTipoEmissao, FCodigosTipoEmissao));
  Adicionar(ocaNaturezaEmissao, ValoresMarcados(clbNatureza, FCodigosNatureza));
  Adicionar(ocaTipoOrgaoPublico, ValoresMarcados(clbTipoOrgaoPublico, FCodigosTipoOrgaoPublico));

  for I := 0 to High(FCarregadas) do
    if CondicaoForaDoDominio(FCarregadas[I]) and
      not AtributoNasCondicoes(Result, FCarregadas[I].Atributo) then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := FCarregadas[I];
    end;
end;

procedure TfrmCondicoesOperacaoFiscalIsFrame.Limpar;
begin
  SetLength(FCarregadas, 0);
  LimparMarcas;
end;

function TfrmCondicoesOperacaoFiscalIsFrame.ControleFoco: TWinControl;
begin
  Result := clbTipoEmissao;
end;

end.
