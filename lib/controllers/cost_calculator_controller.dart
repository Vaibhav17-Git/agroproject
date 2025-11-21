import '../models/cost_calculator_model.dart';

class CostCalculatorController {
  CostCalculatorModel calculateCosts(String cropName, double totalAcres) {
    double fertilizerRate = 0;
    double seedRate = 0;
    double plantingRate = 0;

    switch (cropName.toLowerCase()) {
      case 'wheat':
        fertilizerRate = 1200;
        seedRate = 800;
        plantingRate = 600;
        break;
      case 'rice':
        fertilizerRate = 1500;
        seedRate = 900;
        plantingRate = 700;
        break;
      case 'cotton':
        fertilizerRate = 2000;
        seedRate = 1200;
        plantingRate = 800;
        break;
      default:
        fertilizerRate = 1000;
        seedRate = 700;
        plantingRate = 500;
    }

    final model = CostCalculatorModel(cropName: cropName, totalAcres: totalAcres);
    model.fertilizerCost = fertilizerRate * totalAcres;
    model.seedCost = seedRate * totalAcres;
    model.plantingCost = plantingRate * totalAcres;

    return model;
  }
}
