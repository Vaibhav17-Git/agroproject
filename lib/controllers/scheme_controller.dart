import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/scheme_model.dart';
import '../services/api_service.dart';

class SchemeController extends GetxController {
  final ApiService _apiService = ApiService();

  // Observables
  final RxList<SchemeModel> schemes = <SchemeModel>[].obs;
  final RxList<SchemeModel> filteredSchemes = <SchemeModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSearching = false.obs;
  final RxnString errorMessage = RxnString();
  final RxString selectedCategory = 'All'.obs;
  final RxString searchQuery = ''.obs;

  // Categories list
  final List<String> categories = [
    'All',
    'Financial Support',
    'Crop Insurance',
    'Soil Health',
    'Irrigation',
    'Equipment',
    'Education',
    'Other'
  ];

  @override
  void onInit() {
    super.onInit();
    fetchSchemes();
  }

  // Fetch schemes from API
  Future<void> fetchSchemes({String? language}) async {
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final response = await _apiService.getSchemes(language: language);

      if (response.statusCode == 200) {
        final List data = response.data;
        schemes.assignAll(data.map((json) => SchemeModel.fromJson(json)).toList());
        filteredSchemes.assignAll(schemes);
      } else {
        errorMessage.value = 'Failed to load schemes: ${response.statusCode}';
        // Fallback to mock data on API error
        await _loadMockData();
      }
    } catch (e) {
      errorMessage.value = 'Network error: ${e.toString()}';
      // Fallback to mock data on network error
      await _loadMockData();
    } finally {
      isLoading.value = false;
    }
  }

  // Filter schemes by category
  void filterByCategory(String category) {
    selectedCategory.value = category;
    
    if (category == 'All') {
      filteredSchemes.assignAll(schemes);
    } else {
      filteredSchemes.assignAll(
        schemes.where((scheme) => scheme.category == category).toList()
      );
    }
    
    // Apply search filter if there's an active search query
    if (searchQuery.isNotEmpty) {
      _applySearchFilter(searchQuery.value);
    }
  }

  // Search schemes
  void searchSchemes(String query) {
    searchQuery.value = query;
    isSearching.value = query.isNotEmpty;

    if (query.isEmpty) {
      // If search query is empty, show filtered by category
      filterByCategory(selectedCategory.value);
    } else {
      _applySearchFilter(query);
    }
  }

  // Apply search filter
  void _applySearchFilter(String query) {
    final filtered = schemes.where((scheme) {
      final titleMatch = scheme.title?.toLowerCase().contains(query.toLowerCase()) ?? false;
      final descMatch = scheme.description?.toLowerCase().contains(query.toLowerCase()) ?? false;
      final categoryMatch = scheme.category?.toLowerCase().contains(query.toLowerCase()) ?? false;
      final benefitsMatch = scheme.benefits?.toLowerCase().contains(query.toLowerCase()) ?? false;
      
      return titleMatch || descMatch || categoryMatch || benefitsMatch;
    }).toList();

    // Also filter by selected category if not 'All'
    if (selectedCategory.value != 'All') {
      filteredSchemes.assignAll(
        filtered.where((scheme) => scheme.category == selectedCategory.value).toList()
      );
    } else {
      filteredSchemes.assignAll(filtered);
    }
  }

  // Clear search
  void clearSearch() {
    searchQuery.value = '';
    isSearching.value = false;
    filterByCategory(selectedCategory.value);
  }

  // Get scheme by ID
  SchemeModel? getSchemeById(String id) {
    try {
      return schemes.firstWhere((scheme) => scheme.id == id);
    } catch (e) {
      return null;
    }
  }

  // Launch scheme website
  Future<void> launchSchemeWebsite(SchemeModel scheme) async {
    if (scheme.websiteUrl == null || scheme.websiteUrl!.isEmpty) {
      errorMessage.value = 'Website URL not available for this scheme';
      return;
    }

    try {
      final Uri uri = Uri.parse(scheme.websiteUrl!);
      
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        errorMessage.value = 'Could not launch the website';
      }
    } catch (e) {
      errorMessage.value = 'Error launching website: ${e.toString()}';
    }
  }

  // Refresh schemes
  Future<void> refreshSchemes() async {
    await fetchSchemes();
  }

  // Get featured schemes (recent or popular)
  List<SchemeModel> getFeaturedSchemes({int count = 3}) {
    if (schemes.isEmpty) return [];
    
    // Sort by published date (most recent first)
    final sortedSchemes = List<SchemeModel>.from(schemes)
      ..sort((a, b) => (b.publishedAt ?? DateTime(2000)).compareTo(a.publishedAt ?? DateTime(2000)));
    
    return sortedSchemes.take(count).toList();
  }

  // Get schemes by category
  List<SchemeModel> getSchemesByCategory(String category) {
    return schemes.where((scheme) => scheme.category == category).toList();
  }

  // Clear error message
  void clearError() {
    errorMessage.value = null;
  }

  // Check if schemes list is empty
  bool get hasSchemes => schemes.isNotEmpty;

  // Get schemes count
  int get schemesCount => schemes.length;

  // Get filtered schemes count
  int get filteredSchemesCount => filteredSchemes.length;

  // Mock data for testing and fallback
  Future<void> _loadMockData() async {
    await Future.delayed(const Duration(seconds: 1));
    
    final mockSchemes = [
      SchemeModel(
        id: '1',
        title: 'PM-KISAN (Pradhan Mantri Kisan Samman Nidhi)',
        description: 'Income support of ₹6,000 per year to all farmer families in three equal installments. This scheme aims to provide financial assistance to farmers for their agricultural needs.',
        eligibility: 'All farmer families holding cultivable land. The land should be in the name of the farmer family.',
        benefits: '₹2,000 per installment, 3 times a year. Total ₹6,000 per year directly transferred to bank account.',
        howToApply: 'Apply online at pmkisan.gov.in or visit your nearest Common Service Center with required documents.',
        websiteUrl: 'https://pmkisan.gov.in/',
        publishedAt: DateTime.now().subtract(const Duration(days: 30)),
        category: 'Financial Support',
      ),
      SchemeModel(
        id: '2',
        title: 'Kisan Credit Card (KCC)',
        description: 'Provides adequate and timely credit support to farmers for agricultural needs including crop production, investment credit, and consumption needs.',
        eligibility: 'Farmers - individual/joint owners, tenant farmers, oral lessees, sharecroppers. All farmers engaged in agriculture and allied activities.',
        benefits: 'Easy access to credit with low interest rates. Credit limit based on land holding and crop pattern. Insurance coverage available.',
        howToApply: 'Apply at any nationalized bank or cooperative bank with land documents and identity proof.',
        websiteUrl: 'https://www.india.gov.in/kisan-credit-card-kcc',
        publishedAt: DateTime.now().subtract(const Duration(days: 45)),
        category: 'Financial Support',
      ),
      SchemeModel(
        id: '3',
        title: 'Pradhan Mantri Fasal Bima Yojana (PMFBY)',
        description: 'Crop insurance scheme providing financial support to farmers in case of crop failure due to natural calamities, pests, and diseases.',
        eligibility: 'All farmers growing notified crops in notified areas. Both loanee and non-loanee farmers can apply.',
        benefits: 'Premium subsidy and comprehensive risk coverage. Low premium rates: 2% for Kharif, 1.5% for Rabi, and 5% for commercial crops.',
        howToApply: 'Apply through banks, insurance companies, or online portal. Contact local agricultural office for details.',
        websiteUrl: 'https://pmfby.gov.in',
        publishedAt: DateTime.now().subtract(const Duration(days: 15)),
        category: 'Crop Insurance',
      ),
      SchemeModel(
        id: '4',
        title: 'Soil Health Card Scheme',
        description: 'Provides soil health cards to farmers every 2 years to check soil fertility and provide recommendations for appropriate fertilizer usage.',
        eligibility: 'All farmers across the country. Both individual and group of farmers can apply.',
        benefits: 'Free soil testing and recommendations for nutrient management. Improved soil health and increased productivity.',
        howToApply: 'Contact your local agricultural department or soil testing laboratory. Online registration available.',
        websiteUrl: 'https://soilhealth.dac.gov.in/home',
        publishedAt: DateTime.now().subtract(const Duration(days: 60)),
        category: 'Soil Health',
      ),
      SchemeModel(
        id: '5',
        title: 'National Mission on Micro Irrigation',
        description: 'Promotes micro irrigation systems like drip and sprinkler irrigation to optimize water usage and increase agricultural productivity.',
        eligibility: 'Farmers with land ownership. Priority to small and marginal farmers.',
        benefits: 'Subsidy up to 55% on micro irrigation systems. Water saving up to 40-50% and yield increase up to 45%.',
        howToApply: 'Apply through state agriculture department or authorized dealers.',
        websiteUrl: 'https://pmksy.gov.in/microirrigation/',
        publishedAt: DateTime.now().subtract(const Duration(days: 75)),
        category: 'Irrigation',
      ),
      SchemeModel(
        id: '6',
        title: 'Sub-Mission on Agricultural Mechanization',
        description: 'Promotes agricultural mechanization among small and marginal farmers through custom hiring centers and financial assistance.',
        eligibility: 'Individual farmers, groups, cooperatives, and entrepreneurs.',
        benefits: 'Subsidy on agricultural machinery. Establishment of custom hiring centers. Training on equipment operation.',
        howToApply: 'Apply through state agriculture department or online portal.',
        websiteUrl: 'https://agriculture.gov.in/subschemes/sub-mission-on-agricultural-mechanization',
        publishedAt: DateTime.now().subtract(const Duration(days: 90)),
        category: 'Equipment',
      ),
    ];

    schemes.assignAll(mockSchemes);
    filteredSchemes.assignAll(mockSchemes);
  }

  // Dispose controller
  @override
  void onClose() {
    schemes.clear();
    filteredSchemes.clear();
    super.onClose();
  }
}