import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/news_model.dart';

class ApiService {
  final String apiKey = dotenv.env['NEWS_API_KEY'] ?? "";

  Future<NewsResponse> fetchNews() async {
    final url = Uri.parse(
        "https://newsapi.org/v2/top-headlines?country=us&category=business&apiKey=$apiKey"
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      return NewsResponse.fromJson(jsonDecode(response.body));
      //(converts Map → Dart object(converts string → Map( raw JSON string))imp

    } else {
      throw Exception("Failed to load news");
    }
  }
}