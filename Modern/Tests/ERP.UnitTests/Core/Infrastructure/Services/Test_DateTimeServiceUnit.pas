unit Test_DateTimeServiceUnit;

interface

uses
  DUnitX.TestFramework,
  SysUtils,
  DateUtils,
  DateTimeServiceUnit;

type
  [TestFixture]
  TTestDateTimeService = class
  public
    [Test]
    procedure DeveReconhecerDataIso;

    [Test]
    procedure DeveRejeitarDataIsoInvalida;

    [Test]
    procedure DeveReconhecerDataHoraIso;

    [Test]
    procedure DeveRejeitarDataHoraIsoInvalida;

    [Test]
    procedure DeveConverterDataHoraIso;

    [Test]
    procedure DeveRejeitarConversaoDataHoraIsoInvalida;

    [Test]
    procedure DeveConverterDataIso;

    [Test]
    procedure DeveRejeitarConversaoDataIsoInvalida;

    [Test]
    procedure DeveLevantarAoConverterDataHoraInvalida;
  end;

implementation

procedure TTestDateTimeService.DeveReconhecerDataIso;
begin
  Assert.IsTrue(DateService.IsISODate('2026-11-28'));
end;

procedure TTestDateTimeService.DeveRejeitarDataIsoInvalida;
begin
  Assert.IsFalse(DateService.IsISODate(''));
  Assert.IsFalse(DateService.IsISODate('2026-11-2'));
  Assert.IsFalse(DateService.IsISODate('2026-11-288'));
  Assert.IsFalse(DateService.IsISODate('2026/11/28'));
  Assert.IsFalse(DateService.IsISODate('2026-11-2a'));
  Assert.IsFalse(DateService.IsISODate('2026-11-28 10:30:00'));
end;

procedure TTestDateTimeService.DeveReconhecerDataHoraIso;
begin
  Assert.IsTrue(DateService.IsISODateTime('2026-11-28 10:30:00'));
  Assert.IsTrue(DateService.IsISODateTime('2026-11-28 00:00:00'));
end;

procedure TTestDateTimeService.DeveRejeitarDataHoraIsoInvalida;
begin
  Assert.IsFalse(DateService.IsISODateTime(''));
  Assert.IsFalse(DateService.IsISODateTime('2026-11-28'));
  Assert.IsFalse(DateService.IsISODateTime('2026-11-28T10:30:00'));
  Assert.IsFalse(DateService.IsISODateTime('2026-11-28 10:30:00Z'));
  Assert.IsFalse(DateService.IsISODateTime('2026-11-28 10:30:00.000'));
  Assert.IsFalse(DateService.IsISODateTime('2026-11-28 10-30-00'));
  Assert.IsFalse(DateService.IsISODateTime('2026-11-28 10:3a:00'));
  Assert.IsFalse(DateService.IsISODateTime('2026-11-2810:30:00'));
end;

procedure TTestDateTimeService.DeveConverterDataHoraIso;
var
  Valor: TDateTime;
begin
  Assert.IsTrue(DateService.TryISOToDateTime('2026-11-28', Valor));
  Assert.IsTrue(SameDateTime(EncodeDate(2026, 11, 28), Valor));

  Assert.IsTrue(DateService.TryISOToDateTime('2026-11-28 10:30:15', Valor));
  Assert.IsTrue(SameDateTime(
    EncodeDate(2026, 11, 28) + EncodeTime(10, 30, 15, 0), Valor));
end;

procedure TTestDateTimeService.DeveRejeitarConversaoDataHoraIsoInvalida;
var
  Valor: TDateTime;
begin
  Assert.IsFalse(DateService.TryISOToDateTime('', Valor));
  Assert.IsFalse(DateService.TryISOToDateTime('ontem', Valor));
  Assert.IsFalse(DateService.TryISOToDateTime('2026-13-01', Valor));
  Assert.IsFalse(DateService.TryISOToDateTime('2026-11-28 25:00:00', Valor));
end;

procedure TTestDateTimeService.DeveConverterDataIso;
var
  Valor: TDate;
begin
  Assert.IsTrue(DateService.TryISOToDate('2026-11-28', Valor));
  Assert.IsTrue(SameDate(EncodeDate(2026, 11, 28), Valor));

  Assert.IsTrue(DateService.TryISOToDate('2026-11-28 10:30:15', Valor));
  Assert.IsTrue(SameDate(EncodeDate(2026, 11, 28), Valor));
end;

procedure TTestDateTimeService.DeveRejeitarConversaoDataIsoInvalida;
var
  Valor: TDate;
begin
  Assert.IsFalse(DateService.TryISOToDate('', Valor));
  Assert.IsFalse(DateService.TryISOToDate('ontem', Valor));
  Assert.IsFalse(DateService.TryISOToDate('2026-13-01', Valor));
end;

procedure TTestDateTimeService.DeveLevantarAoConverterDataHoraInvalida;
begin
  Assert.WillRaise(
    procedure
    begin
      DateService.ISOToDateTime('2026-13-01');
    end,
    Exception
  );
  Assert.WillRaise(
    procedure
    begin
      DateService.ISOToDateTime('ontem');
    end,
    Exception
  );
end;

initialization
  TDUnitX.RegisterTestFixture(TTestDateTimeService);

end.
