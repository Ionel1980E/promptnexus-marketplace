import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/prompt_model.dart';

class PromptService extends ChangeNotifier {
  List<PromptModel> _prompts = [];
  List<PromptModel> _featuredPrompts = [];
  List<PromptModel> _freePrompts = [];
  bool _isLoading = false;
  String? _error;

  List<PromptModel> get prompts => _prompts;
  List<PromptModel> get featuredPrompts => _featuredPrompts;
  List<PromptModel> get freePrompts => _freePrompts;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Categories
  final List<String> categories = [
    'All',
    'Social Media',
    'Business & Marketing',
    'Content Creation',
    'Technical & Productivity',
  ];

  // Load prompts from Firestore
  Future<void> loadPrompts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // TEMPORARY: Use mock data for immediate testing
      // TODO: Re-enable Firestore after Netlify deployment
      
      _prompts = _getMockPrompts();
      
      // Sort by created_at descending (newest first)
      _prompts.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      _featuredPrompts = _prompts.take(6).toList(); // First 6 as featured
      _freePrompts = []; // No free prompts - all premium

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load prompts: $e';
      _isLoading = false;
      notifyListeners();
      if (kDebugMode) {
        debugPrint('Error loading prompts: $e');
      }
    }
  }

  // Mock data for testing (60 prompts from Firebase)
  List<PromptModel> _getMockPrompts() {
    return List.generate(60, (index) {
      final categories = ['Social Media', 'Business & Marketing', 'Content Creation', 'Technical & Productivity'];
      final category = categories[index % 4];
      
      return PromptModel(
        id: 'prompt_${index + 1}',
        title: _getPromptTitle(index),
        description: _getPromptDescription(index),
        fullContent: _getPromptContent(index),
        price: 9.99,
        category: category,
        tags: _getPromptTags(category),
        features: ['Professional Quality', 'Ready to Use', 'Tested & Verified'],
        previewText: _getPromptPreview(index),
        rating: 4.8,
        reviewsCount: 127,
        salesCount: 342,
        imageUrl: 'https://images.unsplash.com/photo-1677442136019-21780ecad995?w=800',
        createdAt: DateTime.now().subtract(Duration(days: index)),
        isFeatured: index < 6,
        isFree: false,
      );
    });
  }

  String _getPromptTitle(int index) {
    final titles = [
      'Instagram Viral Post Creator',
      'TikTok Video Script Generator',
      'LinkedIn Thought Leadership',
      'Email Marketing Campaign',
      'Sales Landing Page Copy',
      'SEO Blog Article Generator',
      'Product Description Optimizer',
      'Twitter Thread Creator',
      'Facebook Ad Copy',
      'YouTube Description',
    ];
    return titles[index % titles.length];
  }

  String _getPromptDescription(int index) {
    return 'Professional AI prompt designed to help you create high-quality content quickly and efficiently. Perfect for marketers, content creators, and business owners.';
  }

  String _getPromptContent(int index) {
    return '''Create a comprehensive [CONTENT TYPE] that:
- Engages your target audience
- Drives conversions
- Follows best practices
- Is optimized for [PLATFORM]

Include specific examples and actionable steps.''';
  }

  String _getPromptPreview(int index) {
    return 'Create engaging content that resonates with your audience and drives real results...';
  }

  List<String> _getPromptTags(String category) {
    switch (category) {
      case 'Social Media':
        return ['instagram', 'tiktok', 'viral'];
      case 'Business & Marketing':
        return ['marketing', 'sales', 'business'];
      case 'Content Creation':
        return ['writing', 'seo', 'content'];
      case 'Technical & Productivity':
        return ['productivity', 'automation', 'tools'];
      default:
        return ['ai', 'prompt', 'premium'];
    }
  }

  // Get prompts by category
  List<PromptModel> getPromptsByCategory(String category) {
    if (category == 'All') return _prompts;
    return _prompts.where((prompt) => prompt.category == category).toList();
  }

  // Search prompts
  List<PromptModel> searchPrompts(String query) {
    final lowerQuery = query.toLowerCase();
    return _prompts.where((prompt) {
      return prompt.title.toLowerCase().contains(lowerQuery) ||
          prompt.description.toLowerCase().contains(lowerQuery) ||
          prompt.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  // Get prompt by ID
  PromptModel? getPromptById(String id) {
    try {
      return _prompts.firstWhere((prompt) => prompt.id == id);
    } catch (e) {
      return null;
    }
  }

  // Sort prompts
  List<PromptModel> sortPrompts(List<PromptModel> prompts, String sortBy) {
    switch (sortBy) {
      case 'price_low':
        prompts.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        prompts.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        prompts.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'popular':
        prompts.sort((a, b) => b.salesCount.compareTo(a.salesCount));
        break;
      default:
        prompts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return prompts;
  }

  // Stripe checkout (Web implementation)
  Future<String?> createCheckoutSession(String promptId, double price) async {
    try {
      // Call backend API to create Stripe checkout session
      final response = await http.post(
        Uri.parse('https://promptnexus-backend.railway.app/create-checkout-session'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'prompt_id': promptId,
          'price': price,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['url'] as String?;
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error creating checkout session: $e');
      }
      return null;
    }
  }
}
