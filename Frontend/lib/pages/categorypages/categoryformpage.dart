import 'package:flutter/material.dart';
import 'package:expensetrack/services/userService.dart';

class CategoryFormPage extends StatefulWidget {
  final int userId;
  final dynamic category;
  const CategoryFormPage({super.key, required this.userId, this.category});

  @override
  State<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends State<CategoryFormPage> {
  final TextEditingController nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      nameController.text = widget.category["name"];
    }
  }

  void saveCategory() async {
    String name = nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le nom ne peut pas être vide")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (widget.category != null) {
        int categoryId = widget.category["id"];
        await userService.editCategory(categoryId, name);
      } else {
        await userService.addCategory({
          "name": nameController.text.trim(),
          "user": {"id": widget.userId}
        });
      }
      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de l'enregistrement")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEditing = widget.category != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isEditing ? "Modifier Catégorie" : "Nouvelle Catégorie",
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                color: Colors.green.shade700,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: Icon(
                isEditing ? Icons.edit_note_rounded : Icons.grid_view_rounded,
                size: 80,
                color: Colors.white,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(30.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEditing ? "Modifier le nom" : "Créer une nouvelle catégorie",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 35),
                  TextField(
                    controller: nameController,
                    autofocus: !isEditing,
                    decoration: InputDecoration(
                      labelText: "Nom de la catégorie",
                      prefixIcon: Icon(Icons.label_outline, color: Colors.green.shade700),
                      filled: true,
                      fillColor: Colors.green.shade50.withOpacity(0.3),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: _isLoading ? null : saveCategory,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(isEditing ? "METTRE À JOUR" : "CONFIRMER",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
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
