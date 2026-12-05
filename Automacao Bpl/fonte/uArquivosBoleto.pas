unit uArquivosBoleto;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, uCadPadraoModal, AppEvnts, ExtCtrls, Menus, ComCtrls, StdCtrls,
  Buttons, Grids, DBGrids, Mask, UClassesBoleto, DBCtrls;

type
  TfrmArquivosBoleto = class(TfrmCadPadraoM)
    tsCadastro: TTabSheet;
    GroupBox4: TGroupBox;
    Panel4: TPanel;
    Label6: TLabel;
    DBEdit1: TDBEdit;
    Label7: TLabel;
    DBEdit2: TDBEdit;
    Label8: TLabel;
    DBEdit3: TDBEdit;
    DBEdit4: TDBEdit;
    Label9: TLabel;
    DBEdit5: TDBEdit;
    Panel5: TPanel;
    Panel6: TPanel;
    DBMemo1: TDBMemo;
    Panel7: TPanel;
    Panel8: TPanel;
    Label10: TLabel;
    bnExportarArquivo: TSpeedButton;
    btVoltar: TBitBtn;
    Label11: TLabel;
    DBEdit6: TDBEdit;
    Label12: TLabel;
    DBEdit7: TDBEdit;
    Label13: TLabel;
    DBEdit8: TDBEdit;
    GroupBoxAvancado: TGroupBox;
    GroupBox5: TGroupBox;
    ckRetorno: TCheckBox;
    ckRemessa: TCheckBox;
    ckTipoRemRegistro: TCheckBox;
    ckTipoRemAlteracao: TCheckBox;
    ckTipoRemBaixa: TCheckBox;
    procedure ckRemessaClick(Sender: TObject);
    procedure CheckBox3Click(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DBGrid1KeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure btVoltarClick(Sender: TObject);
    procedure bnExportarArquivoClick(Sender: TObject);
    procedure BitBtn5Click(Sender: TObject);
    procedure SpeedButton11Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure BitBtn1Click(Sender: TObject);
    procedure gravaConfiguracoesFormRegistro;
    procedure leConfiguracoesFormRegistro;

  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmArquivosBoleto: TfrmArquivosBoleto;
  ArqBoleto: TArqBoleto;

implementation

uses
  uDtmAtivo, udtmBoleto, uDataSet_OOP, uDadosIni, StrUtils;

{$R *.dfm}

procedure TfrmArquivosBoleto.BitBtn1Click(Sender: TObject);
var
  I: Integer;
begin
  try
    Screen.Cursor := crHourGlass;
    
    if not vDadosIni.PesqPros('COB012', 'PESQUISAR', '', 'ARQ_BOLETO', '', ArqBoleto.buscas, true) then
     exit;

     ArqBoleto.rArqBol.vCampo := ComboBox1.Text;
    ArqBoleto.rArqBol.vCondicao := ComboBox3.Text;
    ArqBoleto.rArqBol.vValor := trim(MaskEdit3.Text);
    ArqBoleto.rArqBol.vDataIni := vDadosIni.IfThen(MaskEdit1.Visible, MaskEdit1.Text, '');
    ArqBoleto.rArqBol.vDataFim := vDadosIni.IfThen(MaskEdit1.Visible, MaskEdit2.Text, '');

    ArqBoleto.rArqBol.vRemessa := ckRemessa.Checked;
    ArqBoleto.rArqBol.vRetorno := ckRetorno.Checked;
    ArqBoleto.rArqBol.vTipoRemessaRegistro := (ckRemessa.Checked) and (ckTipoRemRegistro.Checked);
    ArqBoleto.rArqBol.vTipoRemessaAlteracao := (ckRemessa.Checked) and (ckTipoRemAlteracao.Checked);
    ArqBoleto.rArqBol.vTipoRemessaBaixa := (ckRemessa.Checked) and (ckTipoRemBaixa.Checked);
    ArqBoleto._defineSqlAdicional;

    inherited;
    if MaskEdit2.Visible then
    begin
      if not ArqBoleto.ConsultaCampos('ARQ_BOLETO', ComboBox1.Text,
        ' ARQ_BOLETO.SEQID', maskedit1.text, maskedit2.text, vDadosIni.codEmpresa, 1,
        ' ARQ_BOLETO.*, ' +
        ' CASE WHEN (ARQ_BOLETO.TIPO = ''REMESSA'') THEN ' +
        '	     CASE WHEN (ARQ_BOLETO.TIPO_REM = 1) THEN ''ALTERACAO'' ' +
        '				 WHEN (ARQ_BOLETO.TIPO_REM = 2) THEN ''BAIXA'' ' +
        '				 ELSE ''REGISTRO'' ' +
        '		  END ' +
        ' END TIPO_REMESSA, ' +
        ' COBREBEM.BANCO, COBREBEM.CODIGOAGENCIA, COBREBEM.NUMEROCONTACORRENTE, COBREBEM.CODIGOCEDENTE, COBREBEM.DESCRICAO ',
        ' LEFT JOIN COBREBEM ON ARQ_BOLETO.COD_COBREBEM = COBREBEM.COD_COBREBEM AND ARQ_BOLETO.COD_EMPRESA = COBREBEM.COD_EMP_MULT ',
        ArqBoleto.rArqBol.vSqlAdicional) then
           if (Self.Enabled) and (Self.Visible) and (combobox1.CanFocus) then
              combobox1.setfocus;
    end
    else
      if not ArqBoleto.ConsultaCampos('ARQ_BOLETO', ArqBoleto.rArqBol.vValor, ComboBox1.Text,
        ComboBox3.Text, 'ARQ_BOLETO.SEQID', true, vDadosIni.codEmpresa,
        ' ARQ_BOLETO.*, ' +
        ' CASE WHEN (ARQ_BOLETO.TIPO = ''REMESSA'') THEN ' +
        '	     CASE WHEN (ARQ_BOLETO.TIPO_REM = 1) THEN ''ALTERACAO'' ' +
        '				 WHEN (ARQ_BOLETO.TIPO_REM = 2) THEN ''BAIXA'' ' +
        '				 ELSE ''REGISTRO'' ' +
        '		  END ' +
        ' END TIPO_REMESSA, ' +
        ' COBREBEM.BANCO, COBREBEM.CODIGOAGENCIA, COBREBEM.NUMEROCONTACORRENTE, COBREBEM.CODIGOCEDENTE, COBREBEM.DESCRICAO ',
        ' LEFT JOIN COBREBEM ON ARQ_BOLETO.COD_COBREBEM = COBREBEM.COD_COBREBEM AND ARQ_BOLETO.COD_EMPRESA = COBREBEM.COD_EMP_MULT ',
        ArqBoleto.rArqBol.vSqlAdicional) then
           if (Self.Enabled) and (Self.Visible) and (combobox1.CanFocus) then
              ComboBox1.setfocus;

    if ArqBoleto.dataSet.Active then
        for I := 0 to DBGrid1.Columns.Count - 1 do
          if (DBGrid1.Columns[i].FieldName = 'DOC') then
            DBGrid1.Columns[i].ButtonStyle := cbsEllipsis;

    SpeedButton1.Visible := true;
    SpeedButton5.Visible := false;
    if (Self.Enabled) and (Self.Visible) and (DBGrid1.CanFocus) then
      DBGrid1.SetFocus;
  finally
    gravaConfiguracoesFormRegistro;
    Screen.Cursor := crDefault;
  end;
end;

procedure TfrmArquivosBoleto.BitBtn5Click(Sender: TObject);
begin
  PageControl1.ActivePage := TabSheet2;
  TabSheet2.Show;
end;

procedure TfrmArquivosBoleto.bnExportarArquivoClick(Sender: TObject);
var
	txt: textfile;
  saveDialog: TSaveDialog;
begin
	if not vDadosIni.PesqPros('COB013', 'EXPORTAR', '',
  	'ARQ_BOLETO', ArqBoleto.dataSet.FieldByName('COD_COBREBEM').asString, ArqBoleto.buscas, true) then
	  	exit;
      
	//Salvar arquivo no computador
  if trim(ArqBoleto.dataSet.FieldByName('DOC').asString) <> '' then
  begin
  	if Application.MessageBox('Deseja exportar arquivo para o seu computador?',
      'Atenção', MB_YESNO + MB_ICONQUESTION + MB_DEFBUTTON2) <> idyes then
      	exit;
    try
      saveDialog := TSaveDialog.Create(nil);
      saveDialog.FileName := ExtractFileName(trim(ArqBoleto.dataSet.FieldByName('DESCRICAO_ARQ').asString));
//      saveDialog.DefaultExt := ExtractFileExt(vARQUIVOLICENCA);
      saveDialog.Filter := ExtractFileExt(trim(ArqBoleto.dataSet.FieldByName('DESCRICAO_ARQ').asString));

      if not saveDialog.Execute then
        exit;

      if (FileExists(PChar(saveDialog.FileName))) then
        DeleteFile(PChar(saveDialog.FileName));

      try
        AssignFile(txt,
        	saveDialog.FileName);
        Rewrite(txt,
        	saveDialog.FileName);
				Append(txt);
        Write(txt, trim(ArqBoleto.dataSet.FieldByName('DOC').asString));

      	vDadosIni.GravaAuditoria('COB013', 'EXPORTAR', 'SUCESSO - ' + ExtractFileName(trim(ArqBoleto.dataSet.FieldByName('DESCRICAO_ARQ').asString)),
        	'ARQ_BOLETO', ArqBoleto.dataSet.FieldByName('COD_COBREBEM').asString, ArqBoleto.buscas);
      finally
        CloseFile(txt);
      end;
    finally
      if Assigned(saveDialog) then
      	saveDialog.Free;
    end;
  end;
end;

procedure TfrmArquivosBoleto.btVoltarClick(Sender: TObject);
begin
  PageControl1.ActivePage := TabSheet2;
  TabSheet2.Show;
end;

procedure TfrmArquivosBoleto.CheckBox3Click(Sender: TObject);
begin
  inherited;
  if CheckBox3.Checked then
  	GroupBox3.Height := 212
  else
  	GroupBox3.Height := 90;

  GroupBoxAvancado.Visible := CheckBox3.Checked;

  ckTipoRemRegistro.Enabled := ckRemessa.Checked;
  ckTipoRemAlteracao.Enabled := ckRemessa.Checked;
  ckTipoRemBaixa.Enabled := ckRemessa.Checked;

  if (Self.Enabled) and (Self.Visible) and (GroupBoxAvancado.CanFocus) then
    GroupBoxAvancado.SetFocus;
end;

procedure TfrmArquivosBoleto.ckRemessaClick(Sender: TObject);
begin
  inherited;
  ckTipoRemRegistro.Enabled := ckRemessa.Checked;
  ckTipoRemAlteracao.Enabled := ckRemessa.Checked;
  ckTipoRemBaixa.Enabled := ckRemessa.Checked;
end;

procedure TfrmArquivosBoleto.DBGrid1KeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  inherited;
  if Key = VK_RETURN then
  	SpeedButton11Click(Sender);
end;

procedure TfrmArquivosBoleto.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  inherited;

  gravaConfiguracoesFormRegistro;
  
  if (ArqBoleto <> nil) then
    ArqBoleto.Cancel;
  ArqBoleto.free;

  Action := caFree;
  if (frmArquivosBoleto <> nil) then
    frmArquivosBoleto := nil;
end;

procedure TfrmArquivosBoleto.FormCreate(Sender: TObject);
begin
	TelaCadastro := vDadosIni.vTipoForm;
  inherited;
	ArqBoleto := TArqBoleto.create;
  tsCadastro.TabVisible := false;

  if vDadosIni.vModalOuChild <> 'M' then
    FormStyle := fsMDIChild;
  vDadosIni.vModalOuChild := 'C';
end;

procedure TfrmArquivosBoleto.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  inherited;
  if (Key = VK_F6) and (ckRemessa.Enabled) then
    ckRemessa.Checked := not ckRemessa.Checked
  else if (Key = VK_F7) and (ckRetorno.Enabled) then
    ckRetorno.Checked := not ckRetorno.Checked
end;

procedure TfrmArquivosBoleto.FormShow(Sender: TObject);
begin
  if vShow <> 1 then
  begin
    DBGrid1.DataSource := DtmBoletos.dsArquivosBoleto;
    inherited;
    setTClientDataSet(vDadosIni.dataSetCol, vDadosIni.vNomeUsuario, vDadosIni.transacaoCol);
  end;

  leConfiguracoesFormRegistro;

  vDadosIni.fechaStatusProcessamento;
end;

procedure TfrmArquivosBoleto.gravaConfiguracoesFormRegistro;
begin
  if (not SalvarValoresConsultaAvancada.Checked) and (CheckBox3.Checked) then
    CheckBox3.Checked := false
  else if (TelaCadastro <= 0) and (SalvarValoresConsultaAvancada.Checked) and (CheckBox3.Checked) then
  begin
    _GravaConfiguracoesBoolean(ckRemessa.Name, ckRemessa.Checked);
    _GravaConfiguracoesBoolean(ckRetorno.Name, ckRetorno.Checked);

    _GravaConfiguracoesBoolean(ckTipoRemRegistro.Name, ckTipoRemRegistro.Checked);
    _GravaConfiguracoesBoolean(ckTipoRemAlteracao.Name, ckTipoRemAlteracao.Checked);
    _GravaConfiguracoesBoolean(ckTipoRemBaixa.Name, ckTipoRemBaixa.Checked);
  end;
end;

procedure TfrmArquivosBoleto.leConfiguracoesFormRegistro;
begin
  if (TelaCadastro <= 0) and (CheckBox3.Checked) then
  begin
    ckRemessa.Checked := _LerConfiguracoesRegistroBoolean(ckRemessa.Name);
    ckRetorno.Checked := _LerConfiguracoesRegistroBoolean(ckRetorno.Name);

    ckTipoRemRegistro.Checked := _LerConfiguracoesRegistroBoolean(ckTipoRemRegistro.Name);
    ckTipoRemAlteracao.Checked := _LerConfiguracoesRegistroBoolean(ckTipoRemAlteracao.Name);
    ckTipoRemBaixa.Checked := _LerConfiguracoesRegistroBoolean(ckTipoRemBaixa.Name);
  end;
end;

procedure TfrmArquivosBoleto.SpeedButton11Click(Sender: TObject);
begin
  inherited;
  if ArqBoleto.dataSet.IsEmpty then
  	exit;
    
	PageControl1.ActivePage := TabSheet1;
  PageControl3.ActivePage := tsCadastro;
end;

end.
