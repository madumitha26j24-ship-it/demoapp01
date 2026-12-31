class OfficeVisit {
  final String id;
  final String name;
  final String destination;
  final DateTime date;
  final double busCost;
  final double trainCost;
  final double taxiCost;
  final double foodCost;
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
    this.otherCost = 0,
  });

  double get totalCost => busCost + trainCost + taxiCost + foodCost + otherCost;
}
