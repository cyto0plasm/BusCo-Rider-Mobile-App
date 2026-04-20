class Bus {
  final String id;
  final String line;
  final String route;
  final String driver;
  final double price;
  final bool isFavorite;
  final String? lastUsed;
  final List<String> departures;
  final int busCount;

  const Bus({
    required this.id,
    required this.line,
    required this.route,
    required this.driver,
    required this.price,
    this.isFavorite = false,
    this.lastUsed,
    this.departures = const [],
    this.busCount = 0,
  });

  String get lineNumber => line.replaceAll('Line ', '');
}
