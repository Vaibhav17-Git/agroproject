import 'package:flutter_application_1/models/market_model.dart';
import 'package:flutter_application_1/services/api_service.dart';
import 'package:get/get.dart';

class MarketController extends GetxController {
  final ApiService _apiService = ApiService();
  
  var marketPrices = <MarketModel>[].obs;
  var isLoading = false.obs;

  Future<void> fetchMarketPrices() async {
    try {
      isLoading.value = true;
      
      // Simulated API call - replace with actual API
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock data with all required fields
      final mockData = [
        {
          'id': '1',
          'crop_name': 'Rice',
          'market_name': 'Bangalore APMC',
          'price': 2150.0,
          'unit': 'quintal',
          'date': DateTime.now().toString().split(' ')[0],
          'trend': 'up',
          'change_percentage': 5.2,
        },
        {
          'id': '2',
          'crop_name': 'Wheat',
          'market_name': 'Mysore Market',
          'price': 2480.0,
          'unit': 'quintal',
          'date': DateTime.now().toString().split(' ')[0],
          'trend': 'up',
          'change_percentage': 3.1,
        },
        {
          'id': '3',
          'crop_name': 'Tomato',
          'market_name': 'Hubli Mandi',
          'price': 35.0,
          'unit': 'kg',
          'date': DateTime.now().toString().split(' ')[0],
          'trend': 'down',
          'change_percentage': -8.5,
        },
        {
          'id': '4',
          'crop_name': 'Onion',
          'market_name': 'Belgaum Market',
          'price': 28.0,
          'unit': 'kg',
          'date': DateTime.now().toString().split(' ')[0],
          'trend': 'up',
          'change_percentage': 12.3,
        },
        {
          'id': '5',
          'crop_name': 'Potato',
          'market_name': 'Bangalore APMC',
          'price': 22.0,
          'unit': 'kg',
          'date': DateTime.now().toString().split(' ')[0],
          'trend': 'stable',
          'change_percentage': 0.5,
        },
      ];
      
      marketPrices.value = mockData
          .map((json) => MarketModel.fromJson(json))
          .toList();
      
      // Uncomment below for real API call
      // final response = await _apiService.get('/api/market-prices');
      // marketPrices.value = (response['data'] as List)
      //     .map((json) => MarketModel.fromJson(json))
      //     .toList();
      
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to fetch market prices: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchMarketPrices();
  }
}