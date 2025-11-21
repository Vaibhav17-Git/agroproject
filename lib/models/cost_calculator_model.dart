class CostCalculatorModel {
  final String cropName;
  final double totalAcres;
  double fertilizerCost;
  double seedCost;
  double plantingCost;

  CostCalculatorModel({
    required this.cropName,
    required this.totalAcres,
    this.fertilizerCost = 0,
    this.seedCost = 0,
    this.plantingCost = 0,
  });

  double get totalCost => fertilizerCost + seedCost + plantingCost;
}
