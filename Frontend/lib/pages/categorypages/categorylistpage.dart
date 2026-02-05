import 'package:flutter/material.dart';
import 'package:expensetrack/services/userService.dart';
import 'categoryformpage.dart';

class CategoryListPage extends StatefulWidget {
  final int userId;
  const CategoryListPage({super.key, required this.userId});

  @override
  State<CategoryListPage> createState() => _CategoryListPageState();
}

class _CategoryListPageState extends State<CategoryListPage> {
  List categories = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  void fetchCategories() async {
    setState(() => isLoading = true);
    try {
      final data = await userService.getCategoriesByUser(widget.userId);
      setState(() {
        categories = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void deleteCategory(int id) async {
    // Confirmation avant suppression pour le côté Premium/Sécurité
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer ?"),
        content: const Text("Voulez-vous vraiment supprimer cette catégorie ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("Annuler")),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text("Supprimer", style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await userService.deleteCategory(id);
      fetchCategories();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        title: const Text("Mes Catégories", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Petit bandeau d'info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.green.shade700,
            child: Text(
              "${categories.length} catégories enregistrées",
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ),

          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : categories.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.only(top: 10, bottom: 80),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return _buildCategoryCard(category);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CategoryFormPage(userId: widget.userId),
          ),
        ).then((_) => fetchCategories()),
        backgroundColor: Colors.green.shade700,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text("AJOUTER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildCategoryCard(dynamic category) {
    final Color categoryColor = _generateColorFromName(category["name"]);

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CategoryFormPage(
            userId: widget.userId,
            category: category,
          ),
        ),
      ).then((_) => fetchCategories()),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(width: 6, color: categoryColor),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: CircleAvatar(
                    backgroundColor: categoryColor.withOpacity(0.1),
                    radius: 25,
                    child: Icon(Icons.folder_rounded, color: categoryColor),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Text(
                    category["name"],
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),

                Icon(Icons.edit_outlined, color: Colors.grey.shade400, size: 20),
                const SizedBox(width: 10),

                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                  onPressed: () => deleteCategory(category["id"]),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.category_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            "Aucune catégorie",
            style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          const Text("Commencez par en ajouter une !"),
        ],
      ),
    );
  }

  Color _generateColorFromName(String name) {
    final List<Color> palette = [
      Colors.blue, Colors.orange, Colors.purple, Colors.teal,
      Colors.pink, Colors.indigo, Colors.amber
    ];
    return palette[name.length % palette.length];
  }
}