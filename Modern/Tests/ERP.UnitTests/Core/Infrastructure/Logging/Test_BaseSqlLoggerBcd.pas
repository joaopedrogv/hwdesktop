unit Test_BaseSqlLoggerBcd;

interface

uses
  DUnitX.TestFramework,
  Data.FmtBcd,
  BcdNullableUnit,
  BcdTestSupportUnit,
  ParameterValueUnit,
  ISqlLoggerUnit,
  BaseSqlLoggerUnit;

type
  [TestFixture]
  TTestBaseSqlLoggerBcd = class
  public
    [Test]
    procedure DeveRegistrarParametroBcdSemUnknown;
  end;

implementation

uses
  System.Classes,
  System.SysUtils;

type
  TSqlLoggerSpy = class(BaseSqlLogger)
  private
    FLinhas: TStringList;
  public
    constructor Create;
    destructor Destroy; override;
    procedure WriteToLog(const Content: string); override;
    property Linhas: TStringList read FLinhas;
  end;

constructor TSqlLoggerSpy.Create;
begin
  inherited Create;
  FLinhas := TStringList.Create;
end;

destructor TSqlLoggerSpy.Destroy;
begin
  FLinhas.Free;
  inherited;
end;

procedure TSqlLoggerSpy.WriteToLog(const Content: string);
begin
  FLinhas.Add(Content);
end;

procedure TTestBaseSqlLoggerBcd.DeveRegistrarParametroBcdSemUnknown;
var
  Logger: TSqlLoggerSpy;
  Parametros: ParametersValues;
  Log: string;
begin
  Logger := TSqlLoggerSpy.Create;
  try
    Logger.SetOptions([loQuery, loParam]);
    Parametros := ParametersBuilder.Create(3)
      .ByName('ALIQUOTA', BcdNullableDe('1.23456'))
      .ByName('AUSENTE', BcdNullable.NullInstance())
      .ByName('ZERO', BcdNullableDe('0'))
      .Build();

    Logger.BeginQuery('SELECT 1', Parametros);

    Log := Logger.Linhas.Text;

    Assert.IsTrue(Pos('ALIQUOTA = ' + BcdToStr(BcdDe('1.23456')), Log) > 0);
    Assert.IsTrue(Pos('AUSENTE = NULL', Log) > 0);
    Assert.IsTrue(Pos('ZERO = ' + BcdToStr(BcdDe('0')), Log) > 0);
    Assert.IsFalse(Pos('UNKNOWN', Log) > 0);
  finally
    Logger.Free;
  end;
end;

initialization
  TDUnitX.RegisterTestFixture(TTestBaseSqlLoggerBcd);

end.
