import 'package:flutter/material.dart';
import 'package:flutter_application_1/controllers/market_controller.dart';
import 'package:flutter_application_1/views/screens/colors/app_colors.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final MarketController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.fetchMarketPrices();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        title: Text('market_prices'.tr),
        backgroundColor: AppColors.primaryGreen,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller.fetchMarketPrices(),
          ),
        ],
      ),
      body: Obx(() {
        if (_controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_controller.marketPrices.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_basket, size: 80, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'no_market_data'.tr,
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => _controller.fetchMarketPrices(),
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _controller.marketPrices.length,
            itemBuilder: (context, index) {
              final market = _controller.marketPrices[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
                    child: Icon(
                      Icons.agriculture,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  title: Text(
                    market.cropName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('📍 ${market.marketName}'),
                      Text('💰 ₹${market.price} per ${market.unit}'),
                      Text(
                        '📅 ${market.date}',
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                  trailing: market.trend == 'up'
                      ? const Icon(Icons.trending_up, color: Colors.green)
                      : market.trend == 'down'
                          ? const Icon(Icons.trending_down, color: Colors.red)
                          : const Icon(Icons.trending_flat, color: Colors.grey),
                ),
              );
            },
          ),
        );
      }),
    );
  }
}