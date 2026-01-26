import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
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
    'Email Marketing',
    'Social Media',
    'AI Art',
    'Sales & Copywriting',
    'LinkedIn Professional',
  ];

  // Load prompts from JSON
  Future<void> loadPrompts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load from assets
      final String response =
          await rootBundle.loadString('assets/prompts/prompts_data.json');
      final data = json.decode(response);

      _prompts = (data['prompts'] as List)
          .map((json) => PromptModel.fromJson(json))
          .toList();

      _featuredPrompts =
          _prompts.where((prompt) => prompt.isFeatured).toList();
      _freePrompts = _prompts.where((prompt) => prompt.isFree).toList();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load prompts: $e';
      _isLoading = false;
      notifyListeners();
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
  Future<String?> createCheckoutSession(String promptId) async {
    try {
      // For now, return a mock success URL
      // In production, this would call your backend API
      await Future.delayed(const Duration(seconds: 1));
      return 'https://promptnexus.com/success?prompt_id=$promptId';
    } catch (e) {
      return null;
    }
  }
}
