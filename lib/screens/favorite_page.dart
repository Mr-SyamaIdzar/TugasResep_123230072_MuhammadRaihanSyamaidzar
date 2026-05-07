import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box('favorites');

    return ValueListenableBuilder(
      valueListenable: box.listenable(),
      builder: (context, Box box, _) {
        final favorites = box.values.toList();

        if (favorites.isEmpty) {
          return const Center(
            child: Text(
              'Belum ada resep favorit',
              style: TextStyle(fontSize: 16),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            final meal = favorites[index];

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.all(8),

                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    meal['thumbnail'],
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                  ),
                ),

                title: Text(
                  meal['name'],
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    box.delete(meal['id']);
                  },
                ),

                onTap: () {
                  Navigator.pushNamed(
                    context,
                    '/detail',
                    arguments: meal['id'],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
