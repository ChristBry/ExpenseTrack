import 'package:flutter/material.dart';
import 'package:expensetrack/services/userService.dart';
import 'package:intl/intl.dart';

class TransactionFormPage extends StatefulWidget {
  final int userId;
  final dynamic transaction;
  const TransactionFormPage({super.key, required this.userId, this.transaction});

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  String transactionType = "CREDIT"; // Valeur par défaut en MAJUSCULES
  int? selectedCategoryId;
  List categories = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchCategories();
    if (widget.transaction != null) {
      amountController.text = widget.transaction["montant"].toString();
      descriptionController.text = widget.transaction["description"] ?? "";
      selectedDate = DateTime.parse(widget.transaction["date"]);
      transactionType = widget.transaction["type"].toString().toUpperCase();
      selectedCategoryId = widget.transaction["category"]?["id"];
    }

  }

  void fetchCategories() async {
    final data = await userService.getCategoriesByUser(widget.userId);
    setState(() => categories = data);
  }

  void saveTransaction() async {
    if (amountController.text.isEmpty) return;

    setState(() => isLoading = true);
    double inputAmount = double.parse(amountController.text);

    try {
      if (transactionType == "DEBIT" && selectedCategoryId != null) {

        final List budgets = await userService.getBudgetsByUser(widget.userId);

        final categoryBudget = budgets.firstWhere(
              (b) => b["category"] != null && b["category"]["id"] == selectedCategoryId,
          orElse: () => null,
        );

        if (categoryBudget != null) {
          double montantAlloue = (categoryBudget["montant"] ?? 0).toDouble();
          double consommationActuelle = (categoryBudget["consommation"] ?? 0).toDouble();

          if (widget.transaction != null && widget.transaction["type"] == "DEBIT") {
            consommationActuelle -= widget.transaction["montant"];
          }

          if (consommationActuelle + inputAmount > montantAlloue) {
            bool confirm = await _showBudgetWarning();
            if (!confirm) {
              setState(() => isLoading = false);
              return;
            }
          }
        }
      }

      final txData = {
        "montant": inputAmount,
        "description": descriptionController.text.trim(),
        "date": selectedDate.toIso8601String(),
        "type": transactionType.toUpperCase(),
        "user": {"id": widget.userId},
      };

      if (selectedCategoryId != null) {
        txData["category"] = {"id": selectedCategoryId};
      }

      if (widget.transaction != null) {
        await userService.updateTransaction(widget.transaction["id"], txData);
      } else {
        await userService.addTransaction(txData);
      }

      if (!mounted) return;
      Navigator.pop(context);
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Ajouter une opération", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 20),
              decoration: BoxDecoration(
                color: Colors.green.shade700,
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  _buildTypeSelector(),
                  const SizedBox(height: 25),
                  _buildAmountField(),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Détails de la transaction", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
                  const SizedBox(height: 15),

                  _buildTextField(
                    controller: descriptionController,
                    label: "Description de la transaction",
                    icon: Icons.notes_rounded,
                  ),
                  const SizedBox(height: 20),

                  _buildDatePicker(),
                  const SizedBox(height: 20),

                  _buildCategoryDropdown(),
                  const SizedBox(height: 40),

                  _buildSubmitButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 30),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _typeButton(
            type: "CREDIT",
            label: "REVENU",
            icon: Icons.add_circle_outline,
            activeColor: Colors.green.shade400,
          ),
          const SizedBox(width: 4),
          _typeButton(
            type: "DEBIT",
            label: "DÉPENSE",
            icon: Icons.remove_circle_outline,
            activeColor: Colors.red.shade400,
          ),
        ],
      ),
    );
  }

  Widget _typeButton({
    required String type,
    required String label,
    required IconData icon,
    required Color activeColor,
  }) {
    bool isSelected = transactionType == type;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            transactionType = type;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            boxShadow: isSelected
                ? [BoxShadow(color: activeColor.withOpacity(0.4), blurRadius: 8, offset: const Offset(0, 4))]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : Colors.white70,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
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

  // Widget : TextField stylisé
  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.green.shade700),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }

  // Widget : Sélecteur de date moderne
  Widget _buildDatePicker() {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(context: context, initialDate: selectedDate, firstDate: DateTime(2020), lastDate: DateTime(2030));
        if (date != null) setState(() => selectedDate = date);
      },
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(15)),
        child: Row(
          children: [
            Icon(Icons.calendar_today_rounded, color: Colors.green.shade700),
            const SizedBox(width: 15),
            Text("Date : ${DateFormat('dd MMMM yyyy').format(selectedDate)}", style: const TextStyle(fontSize: 16)),
            const Spacer(),
            const Icon(Icons.edit, size: 18, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  // Widget : Dropdown de catégories avec icônes
  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<int>(
      value: selectedCategoryId,
      decoration: InputDecoration(
        labelText: "Choisir une catégorie",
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

  // Widget : Bouton de validation
  Widget _buildSubmitButton() {
    Color btnColor = transactionType == "CREDIT" ? Colors.green.shade700 : Colors.red.shade700;

    return ElevatedButton(
      onPressed: isLoading ? null : saveTransaction,
      style: ElevatedButton.styleFrom(
        backgroundColor: btnColor,
        minimumSize: const Size(double.infinity, 60),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 5,
      ),
      child: isLoading
          ? const CircularProgressIndicator(color: Colors.white)
          : const Text("ENREGISTRER L'OPÉRATION",
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }

  Future<bool> _showBudgetWarning() async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 30),
            SizedBox(width: 10),
            Text("Budget Dépassé"),
          ],
        ),
        content: const Text(
          "Cette dépense va dépasser votre budget mensuel défini. Souhaitez-vous tout de même l'enregistrer ?",
          style: TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text("ANNULER", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("CONTINUER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ) ?? false;
  }

}