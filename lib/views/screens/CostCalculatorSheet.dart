import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../controllers/cost_calculator_controller.dart';
import '../../../models/cost_calculator_model.dart';

class CostCalculatorSheet extends StatefulWidget {
  const CostCalculatorSheet({super.key});

  @override
  State<CostCalculatorSheet> createState() => _CostCalculatorSheetState();
}

class _CostCalculatorSheetState extends State<CostCalculatorSheet> {
  final TextEditingController _cropController = TextEditingController();
  final TextEditingController _acreController = TextEditingController();
  final CostCalculatorController _controller = CostCalculatorController();

  CostCalculatorModel? _result;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                height: 5,
                width: 60,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Text(
              "Crop Cost Calculator",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green[800],
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _cropController,
              decoration: const InputDecoration(
                labelText: "Crop Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _acreController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Total Acres",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _calculateCost,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Calculate Cost"),
            ),
            const SizedBox(height: 20),
            if (_result != null) _buildResultCard(),
          ],
        ),
      ),
    );
  }

  void _calculateCost() {
    final crop = _cropController.text.trim();
    final acres = double.tryParse(_acreController.text.trim()) ?? 0;

    if (crop.isEmpty || acres <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid crop and acres")),
      );
      return;
    }

    setState(() {
      _result = _controller.calculateCosts(crop, acres);
    });
  }

  Widget _buildResultCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Crop: ${_result!.cropName}",
            style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text("Fertilizer Cost: ₹${_result!.fertilizerCost.toStringAsFixed(2)}"),
          Text("Seed Cost: ₹${_result!.seedCost.toStringAsFixed(2)}"),
          Text("Planting Cost: ₹${_result!.plantingCost.toStringAsFixed(2)}"),
          const Divider(height: 20),
          Text(
            "Total Cost: ₹${_result!.totalCost.toStringAsFixed(2)}",
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.green[800],
            ),
          ),
        ],
      ),
    );
  }
}
