import 'package:flutter/material.dart';
import 'package:expensetrack/services/userService.dart';
import '../../services/pdfService.dart';
import 'transactionformpage.dart';
import 'package:intl/intl.dart'; // N'oublie pas d'ajouter intl dans ton pubspec.yaml

class TransactionListPage extends StatefulWidget {
  final int userId;
  const TransactionListPage({super.key, required this.userId});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  List transactions = [];
  List categories = [];
  String filterType = "ALL";
  int? selectedCategoryId;
  DateTime? selectedMonth;

  double totalCredit = 0.0;
  double totalDebit = 0.0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() async {
    setState(() => isLoading = true);
    categories = await userService.getCategoriesByUser(widget.userId);
    await _refreshData();
  }

  void _applyAdvancedFilterDate() async {
    if (selectedMonth == null) return;

    setState(() => isLoading = true);
    try {
      String formattedDate = DateFormat('yyyy-MM-dd').format(selectedMonth!);

      final data = await userService.getFilteredDate(
        userId: widget.userId,
        date: formattedDate,
      );

      setState(() {
        transactions = data;
        isLoading = false;
      });
    } catch (e) {
      print("Erreur filtrage: $e");
      setState(() => isLoading = false);
    }
  }

  void _applyAdvancedFilterCategory() async {
    if (selectedCategoryId == null) return;
    print(selectedCategoryId);
    setState(() => isLoading = true);
    try {

      final data = await userService.getFilteredCategory(
        userId: widget.userId,
        categoryId: selectedCategoryId,
      );

      setState(() {
        transactions = data;
        isLoading = false;
      });
    } catch (e) {
      print("Erreur filtrage: $e");
      setState(() => isLoading = false);
    }
  }

  void deleteTransaction(int id) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Supprimer la transaction"),
        content: const Text("Voulez-vous vraiment supprimer cette opération ? Cette action est irréversible."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("ANNULER", style: TextStyle(color: Colors.grey.shade600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;

    if (confirm) {
      try {
        await userService.deleteTransaction(id);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Transaction supprimée avec succès"),
            backgroundColor: Colors.black87,
          ),
        );

        fetchTransactions();

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors de la suppression : $e")),
        );
      }
    }
  }

  Future<void> _refreshData() async {
    setState(() => isLoading = true);
    await fetchTransactions();
    await fetchTotals();
    setState(() => isLoading = false);
  }

  Future<void> fetchTransactions() async {
    final data = await userService.getTransactionsByUser(widget.userId);
    Iterable filtered = data;
    if (selectedMonth != null) {
      filtered = filtered.where((tx) {
        DateTime date = DateTime.parse(tx["date"]);
        return date.month == selectedMonth!.month && date.year == selectedMonth!.year;
      });
    }

    setState(() => transactions = filtered.toList());
  }

  Future<void> fetchTotals() async {
    final credit = await userService.calculateTotalByType(widget.userId, "CREDIT");
    final debit = await userService.calculateTotalByType(widget.userId, "DEBIT");
    setState(() {
      totalCredit = credit;
      totalDebit = debit;
    });
  }

  // FILTRES

  void _showCategoryPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: categories.length,
        itemBuilder: (context, i) => ListTile(
          leading: const Icon(Icons.category_outlined, color: Colors.green),
          title: Text(categories[i]["name"]),
          onTap: () {
            Navigator.pop(context);
            setState(() => selectedCategoryId = categories[i]["id"]);
            _applyAdvancedFilterCategory();
          },
        ),
      ),
    );
  }

  void _pickMonth() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedMonth ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      helpText: "Sélectionner un mois",
    );
    if (picked != null) {
      setState(() => selectedMonth = picked);
      _applyAdvancedFilterDate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green.shade700,
        title: const Text("Transactions", style: TextStyle(fontWeight: FontWeight.bold)),foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(selectedMonth != null ? Icons.calendar_month : Icons.calendar_today_outlined),
            onPressed: _pickMonth,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: _showCategoryPicker,
          ),
          // Version icône plus compacte et robuste
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
            onPressed: () async {
              if (transactions.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Aucune donnée à exporter"))
                );
                return;
              }

              // On affiche un loader pendant la génération
              showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(child: CircularProgressIndicator())
              );

              try {
                await PdfService.generateTransactionReport(transactions);
              } finally {
                Navigator.pop(context); // Ferme le loader
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // HEADER
          _buildTopSummary(),

          // BARRE DE FILTRES
          _buildFilterBar(),

          if (transactions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextButton.icon(
                onPressed: () => PdfService.generateTransactionReport(transactions),
                icon: const Icon(Icons.picture_as_pdf, color: Colors.red),
                label: const Text("Générer un rapport des dépenses"),
              ),
            ),

          // LISTE
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : transactions.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              itemCount: transactions.length,
              itemBuilder: (context, index) => _buildTransactionCard(transactions[index]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => TransactionFormPage(userId: widget.userId)),
        ).then((_) => _refreshData()),
        backgroundColor: Colors.green.shade700,
        label: const Text("AJOUTER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildTopSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.green.shade700,
        borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Row(
        children: [
          _summaryBox("Revenus", totalCredit, Colors.white),
          const SizedBox(width: 15),
          _summaryBox("Dépenses", totalDebit, Colors.white),
        ],
      ),
    );
  }

  Widget _summaryBox(String label, double amount, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(15)),
        child: Column(
          children: [
            Text(label, style: TextStyle(color: color.withOpacity(0.8), fontSize: 12)),
            Text("${amount.toInt()} FCFA", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      height: 60, // On force une hauteur pour la barre de défilement
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListView( // ListView est plus simple pour un défilement horizontal simple
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _filterChip("ALL", "Tout"),
          _filterChip("CREDIT", "Revenus"),
          _filterChip("DEBIT", "Dépenses"),

          // Indicateurs visuels si des filtres externes sont actifs
          if (selectedCategoryId != null || selectedMonth != null)
            ActionChip(
              avatar: const Icon(Icons.close, size: 16, color: Colors.white),
              label: const Text("Effacer filtres", style: TextStyle(color: Colors.white)),
              backgroundColor: Colors.redAccent,
              onPressed: () {
                setState(() {
                  selectedCategoryId = null;
                  selectedMonth = null;
                  filterType = "ALL";
                });
                _refreshData();
              },
            ),
        ],
      ),
    );
  }

  Widget _filterChip(String type, String label) {
    bool isSelected = filterType == type;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (val) async {
          if (val) {
            setState(() {
              filterType = type;
              isLoading = true;
            });
            final data = (type == "ALL")
                ? await userService.getTransactionsByUser(widget.userId)
                : await userService.getTransactionsByType(type);
            setState(() {
              transactions = data;
              isLoading = false;
            });
          }
        },
        // --- STYLE AMÉLIORÉ POUR LA VISIBILITÉ ---
        selectedColor: Colors.green.shade700,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        elevation: 2,
        pressElevation: 4,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? Colors.green.shade700 : Colors.grey.shade300,
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionCard(dynamic tx) {
    bool isCredit = tx["type"].toString().toUpperCase() == "CREDIT";
    String categoryName = tx["category"]?["name"] ?? "Sans catégorie";

    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TransactionFormPage(
            userId: widget.userId,
            transaction: tx,
          ),
        ),
      ).then((_) => _refreshData()),

      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: isCredit ? Colors.green.shade50 : Colors.red.shade50,
              child: Icon(isCredit ? Icons.arrow_upward : Icons.arrow_downward,
                  color: isCredit ? Colors.green : Colors.red, size: 20),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("${tx["montant"]} FCFA",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 2),
                  if (tx["description"] != null && tx["description"].toString().trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        tx["description"],
                        style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                            fontWeight: FontWeight.bold
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(10)),
                    child: Text(categoryName,
                        style: TextStyle(color: Colors.blue.shade700, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(tx["date"] != null ? tx["date"].toString().split('T')[0] : "",
                    style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 20),
                  onPressed: () => deleteTransaction(tx["id"]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(child: Text("Aucune transaction ne correspond."));
  }

}