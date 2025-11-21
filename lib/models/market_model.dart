class MarketModel {
  final String id;
  final String cropName;
  final String marketName;
  final double price;
  final String unit;
  final String date;
  final String trend; // 'up', 'down', 'stable'
  final double? changePercentage;

  MarketModel({
    required this.id,
    required this.cropName,
    required this.marketName,
    required this.price,
    required this.unit,
    required this.date,
    this.trend = 'stable',
    this.changePercentage,
  });

  factory MarketModel.fromJson(Map<String, dynamic> json) {
    return MarketModel(
      id: json['id']?.toString() ?? '',
      cropName: json['crop_name'] ?? json['cropName'] ?? '',
      marketName: json['market_name'] ?? json['marketName'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      unit: json['unit'] ?? 'quintal',
      date: json['date'] ?? DateTime.now().toString().split(' ')[0],
      trend: json['trend'] ?? 'stable',
      changePercentage: json['change_percentage']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'crop_name': cropName,
      'market_name': marketName,
      'price': price,
      'unit': unit,
      'date': date,
      'trend': trend,
      'change_percentage': changePercentage,
    };
  }
}