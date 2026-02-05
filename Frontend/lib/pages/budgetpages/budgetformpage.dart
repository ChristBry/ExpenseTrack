import 'package:flutter/material.dart';
import 'package:expensetrack/services/userService.dart';
import 'package:intl/intl.dart';

class BudgetFormPage extends StatefulWidget {
  final int userId;
  final dynamic budget;
  const BudgetFormPage({super.key, required this.userId, this.budget});

  @override
  State<BudgetFormPage> createState() => _BudgetFormPageState();
}

class _BudgetFormPageState extends State<BudgetFormPage> {
  final TextEditingController amountController = TextEditingController();
  int? selectedCategoryId;
  List categories = [];
  DateTime selectedMonth = DateTime.now();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.budget != null) {
      amountController.text = widget.budget['montantLimit'].toString();
      selectedCategoryId = widget.budget['category']['id'];
      selectedMonth = DateTime.parse(widget.budget['mois']);
    }
  }

  void _loadCategories() async {
    try {
      final data = await userService.getCategoriesByUser(widget.userId);
      setState(() => categories = data);
    } catch (e) {
      print("Erreur catégories: $e");
    }
  }

  void _showBudgetAlert(String categoryName, double currentSpent, double newLimit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.red.shade700, size: 30),
            const SizedBox(width: 10),
            const Text("Alerte Budget"),
          ],
        ),
        content: Text(
          "Attention ! Les dépenses actuelles pour '$categoryName' sont de ${currentSpent.toInt()} FCFA.\n\n"
              "La limite que vous fixez (${newLimit.toInt()} FCFA) est déjà atteinte ou dépassée.",
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Modifier la limite", style: TextStyle(color: Colors.green.shade700)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Fermer le dialog
              _proceedToSave(); // Continuer l'enregistrement malgré tout
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade600),
            child: const Text("Enregistrer quand même", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _saveBudget() async {
    if (amountController.text.isEmpty || selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    final double newLimit = double.parse(amountController.text);

    setState(() => isLoading = true);

    try {
      // 1. Vérifier les dépenses actuelles avant de sauvegarder
      double currentSpent = await userService.calculateTotalByCategoryAndType(
          widget.userId, selectedCategoryId!, "DEBIT");

      setState(() => isLoading = false);

      if (currentSpent >= newLimit) {
        // Si dépassé, on affiche l'alerte
        String catName = categories.firstWhere((c) => c['id'] == selectedCategoryId)['name'];
        _showBudgetAlert(catName, currentSpent, newLimit);
      } else {
        // Sinon, on enregistre directement
        _proceedToSave();
      }
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur : $e")));
    }
  }

  void _proceedToSave() async {
    setState(() => isLoading = true);
    try {
      final budgetData = {
        if (widget.budget != null) "id": widget.budget['id'],
        "montantLimit": double.parse(amountController.text),
        "mois": selectedMonth.toIso8601String(),
        "category": {"id": selectedCategoryId},
        "user": {"id": widget.userId},
      };

      if (widget.budget != null) {
        await userService.updateBudget(widget.budget["id"], budgetData);
      } else {
        await userService.addBudget(budgetData);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur : $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Fixer un Budget", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 30),
              decoration: BoxDecoration(
                color: Colors.green.shade700,
                borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30)
                ),
              ),
              child: Column(
                children: [
                  const Text("LIMITE DU BUDGET",
                      style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildAmountField(),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Détails",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 20),

                  // Sélecteur de Catégorie
                  _buildCategoryDropdown(),
                  const SizedBox(height: 20),

                  // Sélecteur de Mois
                  _buildMonthPicker(),
                  const SizedBox(height: 40),

                  // Bouton Enregistrer
                  _buildSubmitButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: TextField(
        controller: amountController,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 40, color: Colors.white, fontWeight: FontWeight.bold),
        decoration: const InputDecoration(
          hintText: "0.00",
          hintStyle: TextStyle(color: Colors.white54),
          suffixText: " FCFA",
          suffixStyle: TextStyle(fontSize: 18, color: Colors.white70),
          border: InputBorder.none,
        ),
      ),
    );
  }

  // Widget : Dropdown de catégories stylisé
  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<int>(
      value: selectedCategoryId,
      decoration: InputDecoration(
        labelText: "Choisir la catégorie",
        prefixIcon: Icon(Icons.category_rounded, color: Colors.green.shade700),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
      items: categories.map<DropdownMenuItem<int>>((cat) {
        return DropdownMenuItem<int>(value: cat["id"], child: Text(cat["name"]));
      }).toList(),
      onChanged: (value) => setState(() => selectedCategoryId = value),
    );
  }

  // Widget : Sélecteur de mois stylisé
  Widget _buildMonthPicker() {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: selectedMonth,
          firstDate: DateTime(2025),
          lastDate: DateTime(2030),
          helpText: "SÉLECTIONNER LE MOIS DU BUDGET",
        );
        if (date != null) setState(() => selectedMonth = date);
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
        child: Row(
          children: [
            Icon(Icons.calendar_month_rounded, color: Colors.green.shade700),
            const SizedBox(width: 15),
            Text(
                "Période : ${DateFormat('MMMM yyyy').format(selectedMonth)}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)
            ),
            const Spacer(),
            const Icon(Icons.arrow_drop_down, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // Widget : Bouton de validation
  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: isLoading ? null : _saveBudget,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green.shade700,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 5,
      ),
      child: isLoading
          ? const CircularProgressIndicator(color: Colors.white)
          : const Text("VALIDER LE BUDGET",
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

}