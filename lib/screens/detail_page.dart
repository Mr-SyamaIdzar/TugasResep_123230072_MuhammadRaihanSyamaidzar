import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;

class MealDetail {
  final String id;
  final String name;
  final String category;
  final String area;
  final String instructions;
  final String thumbnail;
  final List<String> ingredients;

  MealDetail({
    required this.id,
    required this.name,
    required this.category,
    required this.area,
    required this.instructions,
    required this.thumbnail,
    required this.ingredients,
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    List<String> ingredients = [];

    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'];
      final measure = json['strMeasure$i'];

      if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
        ingredients.add('$ingredient - $measure');
      }
    }

    return MealDetail(
      id: json['idMeal'],
      name: json['strMeal'],
      category: json['strCategory'],
      area: json['strArea'],
      instructions: json['strInstructions'],
      thumbnail: json['strMealThumb'],
      ingredients: ingredients,
    );
  }
}

class DetailPage extends StatefulWidget {
  const DetailPage({super.key});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  static const Color kOrange = Color(0xFFF5A623);

  MealDetail? meal;
  bool isLoading = true;

  late String mealId;

  final box = Hive.box('favorites');

  bool get isFavorite => box.containsKey(mealId);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    mealId = ModalRoute.of(context)!.settings.arguments as String;

    fetchDetail();
  }

  Future<void> fetchDetail() async {
    setState(() => isLoading = true);

    final url = Uri.parse(
      'https://www.themealdb.com/api/json/v1/1/lookup.php?i=$mealId',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        meal = MealDetail.fromJson(data['meals'][0]);
        isLoading = false;
      });
    }
  }

  void toggleFavorite() {
    if (isFavorite) {
      box.delete(mealId);
    } else {
      box.put(mealId, {
        'id': meal!.id,
        'name': meal!.name,
        'thumbnail': meal!.thumbnail,
      });
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kOrange,
        title: const Text('Detail Resep'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.network(
                    meal!.thumbnail,
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meal!.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Chip(label: Text(meal!.category)),
                            const SizedBox(width: 8),
                            Chip(label: Text(meal!.area)),
                          ],
                        ),

                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: toggleFavorite,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isFavorite
                                  ? Colors.red
                                  : kOrange,
                            ),
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                            ),
                            label: Text(
                              isFavorite
                                  ? 'Hapus dari Favorit'
                                  : 'Tambah ke Favorit',
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        const Text(
                          'Bahan-bahan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        ...meal!.ingredients.map(
                          (e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2),
                            child: Text('• $e'),
                          ),
                        ),

                        const SizedBox(height: 24),

                        const Text(
                          'Instruksi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          meal!.instructions,
                          style: const TextStyle(height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
