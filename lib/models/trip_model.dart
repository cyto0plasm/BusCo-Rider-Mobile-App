class Trip {
  final String bus;
  final String line;
  final String driver;
  final String from;
  final String to;
  final String time;
  final double price;
  final String date;
  final bool isToday;

  const Trip({
    required this.bus,
    required this.line,
    required this.driver,
    required this.from,
    required this.to,
    required this.time,
    required this.price,
    required this.date,
    this.isToday = false,
  });

  Map<String, dynamic> toMap() => {
        'bus': bus,
        'line': line,
        'driver': driver,
        'from': from,
        'to': to,
        'time': time,
        'price': price,
        'date': date,
        'isToday': isToday,
      };

  factory Trip.fromMap(Map<String, dynamic> map) => Trip(
        bus: map['bus'],
        line: map['line'],
        driver: map['driver'],
        from: map['from'],
        to: map['to'],
        time: map['time'],
        price: map['price'],
        date: map['date'],
        isToday: map['isToday'] ?? false,
      );
}
