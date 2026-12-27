/// The presets of a period kept as dates (Cliente 360, Fiscal y proveedores).
/// [wire] is the URL value `period`, there only when the dates alone would
/// mean another preset: in December this year and the last 12 months are the
/// same dates (#564).
enum RangePeriod {
  lastMonth('last-month'),
  year('this-year'),
  last12('last-12-months');

  const RangePeriod(this.wire);

  final String wire;

  static RangePeriod? fromWire(String? value) =>
      values.where((p) => p.wire == value).firstOrNull;
}
