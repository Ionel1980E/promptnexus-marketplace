class PromptModel {
  final String id;
  final String title;
  final String description;
  final String fullContent;
  final double price;
  final String category;
  final List<String> tags;
  final List<String> features;
  final String previewText;
  final double rating;
  final int reviewsCount;
  final int salesCount;
  final String imageUrl;
  final DateTime createdAt;
  final bool isFeatured;
  final bool isFree;

  PromptModel({
    required this.id,
    required this.title,
    required this.description,
    required this.fullContent,
    required this.price,
    required this.category,
    required this.tags,
    required this.features,
    required this.previewText,
    required this.rating,
    required this.reviewsCount,
    required this.salesCount,
    required this.imageUrl,
    required this.createdAt,
    this.isFeatured = false,
    this.isFree = false,
  });

  factory PromptModel.fromJson(Map<String, dynamic> json) {
    return PromptModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      fullContent: json['fullContent'] as String,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      tags: List<String>.from(json['tags'] as List),
      features: List<String>.from(json['features'] as List),
      previewText: json['previewText'] as String,
      rating: (json['rating'] as num).toDouble(),
      reviewsCount: json['reviewsCount'] as int,
      salesCount: json['salesCount'] as int,
      imageUrl: json['imageUrl'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isFeatured: json['isFeatured'] as bool? ?? false,
      isFree: json['isFree'] as bool? ?? false,
    );
  }

  // Factory constructor for Firestore data
  factory PromptModel.fromFirestore(Map<String, dynamic> data, String docId) {
    return PromptModel(
      id: data['id'] as String? ?? docId,
      title: data['Titolo'] as String? ?? data['title'] as String? ?? 'Untitled',
      description: data['Descrizione'] as String? ?? data['description'] as String? ?? '',
      fullContent: data['prompt_text'] as String? ?? '',
      price: (data['Prezzo'] as num?)?.toDouble() ?? (data['price'] as num?)?.toDouble() ?? 9.99,
      category: data['Categoria'] as String? ?? data['category'] as String? ?? 'General',
      tags: List<String>.from((data['Tag'] as List?)?.map((e) => e.toString()) ?? []),
      features: List<String>.from((data['use_cases'] as List?)?.map((e) => e.toString()) ?? []),
      previewText: _extractPreview(data['prompt_text'] as String? ?? ''),
      rating: 4.8, // Default rating
      reviewsCount: 0,
      salesCount: 0,
      imageUrl: 'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=800',
      createdAt: (data['created_at'] as dynamic) != null 
          ? DateTime.parse(data['created_at'].toString())
          : DateTime.now(),
      isFeatured: false,
      isFree: false,
    );
  }

  // Extract preview text (first 200 characters)
  static String _extractPreview(String fullText) {
    if (fullText.isEmpty) return 'No preview available';
    return fullText.length > 200 
        ? '${fullText.substring(0, 200)}...' 
        : fullText;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'fullContent': fullContent,
      'price': price,
      'category': category,
      'tags': tags,
      'features': features,
      'previewText': previewText,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'salesCount': salesCount,
      'imageUrl': imageUrl,
      'createdAt': createdAt.toIso8601String(),
      'isFeatured': isFeatured,
      'isFree': isFree,
    };
  }

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';
  
  String get formattedRating => rating.toStringAsFixed(1);
  
  bool get hasDiscount => false; // Can be extended for discount logic
}
