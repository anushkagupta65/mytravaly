class CurrencyInfo {
  final String code;
  final String name;
  final String symbol;

  CurrencyInfo({required this.code, required this.name, required this.symbol});

  factory CurrencyInfo.fromJson(Map<String, dynamic> json) => CurrencyInfo(
    code: json['currencyCode'] as String,
    name: json['currencyName'] as String,
    symbol: json['currencySymbol'] as String,
  );
}
