class OfficeVisit {
  final String id;
  final String name;
  final String destination;
  final DateTime date;
  final double busCost;
  final double trainCost;
  final double taxiCost;
  final double foodCost;
  final double accommodationCost;
  final double miscellaneousCost;
  final double otherCost;

  const OfficeVisit({
    required this.id,
    required this.name,
    required this.destination,
    required this.date,
    this.busCost = 0,
    this.trainCost = 0,
    this.taxiCost = 0,
    this.foodCost = 0,
    this.accommodationCost = 0,
    this.miscellaneousCost = 0,
    this.otherCost = 0,
  });

  double get totalCost =>
      busCost +
      trainCost +
      taxiCost +
      foodCost +
      accommodationCost +
      miscellaneousCost +
      otherCost;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'destination': destination,
        'date': date.toIso8601String(),
        'busCost': busCost,
        'trainCost': trainCost,
        'taxiCost': taxiCost,
        'foodCost': foodCost,
        'accommodationCost': accommodationCost,
        'miscellaneousCost': miscellaneousCost,
        'otherCost': otherCost,
      };

  factory OfficeVisit.fromJson(Map<String, dynamic> json) => OfficeVisit(
        id: json['id'] as String,
        name: json['name'] as String,
        destination: json['destination'] as String,
        date: DateTime.parse(json['date'] as String),
        busCost: (json['busCost'] as num?)?.toDouble() ?? 0,
        trainCost: (json['trainCost'] as num?)?.toDouble() ?? 0,
        taxiCost: (json['taxiCost'] as num?)?.toDouble() ?? 0,
        foodCost: (json['foodCost'] as num?)?.toDouble() ?? 0,
        accommodationCost: (json['accommodationCost'] as num?)?.toDouble() ?? 0,
        miscellaneousCost: (json['miscellaneousCost'] as num?)?.toDouble() ?? 0,
        otherCost: (json['otherCost'] as num?)?.toDouble() ?? 0,
      );
}
