import 'package:flutter/material.dart';
import 'package:expensetrack/services/userService.dart';
import 'budgetformpage.dart';

class BudgetListPage extends StatefulWidget {
  final int userId;
  const BudgetListPage({super.key, required this.userId});

  @override
  State<BudgetListPage> createState() => _BudgetListPageState();
}

class _BudgetListPageState extends State<BudgetListPage> {
  List budgets = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBudgets();
  }

  void _loadBudgets() async {
    setState(() => isLoading = true);
    try {

      final data = await userService.getBudgetsByUser(widget.userId);

      setState(() {
        budgets = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur de chargement : $e")),
      );
    }
  }

  void _confirmDeletion(int budgetId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Supprimer le budget ?"),
        content: const Text("Cette action est irréversible."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await userService.deleteBudget(budgetId);
                _loadBudgets();
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e")));
              }
            },
            child: const Text("SUPPRIMER", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showBudgetDetails(dynamic budget) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        double reste = budget['montantLimit'] - budget['consommation'];
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Détails : ${budget['category']['name']}",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Divider(height: 30),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet, color: Colors.green),
                title: const Text("Montant alloué"),
                trailing: Text("${budget['montantLimit']} FCFA", style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: Icon(Icons.shopping_cart, color: Colors.orange.shade700),
                title: const Text("Total dépensé"),
                trailing: Text("${budget['consommation']} FCFA", style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              ListTile(
                leading: Icon(Icons.summarize, color: reste >= 0 ? Colors.blue : Colors.red),
                title: const Text("Solde disponible"),
                trailing: Text("${reste.toInt()} FCFA",
                    style: TextStyle(fontWeight: FontWeight.bold, color: reste >= 0 ? Colors.blue : Colors.red)),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700),
                  child: const Text("FERMER", style: TextStyle(color: Colors.white)),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Suivi Budgétaire", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : budgets.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: budgets.length,
        itemBuilder: (context, index) => _buildBudgetCard(budgets[index]),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          bool? refresh = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => BudgetFormPage(userId: widget.userId)),
          );
          if (refresh == true) _loadBudgets();
        },
        backgroundColor: Colors.green.shade700,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("FIXER UN BUDGET", style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildBudgetCard(dynamic budget) {
    double limite = (budget['montantLimit'] ?? 0).toDouble();
    double consommation = (budget['consommation'] ?? 0).toDouble();
    double rawRatio = limite > 0 ? consommation / limite : 0.0;
    double progressRatio = rawRatio.clamp(0.0, 1.0);
    int percentage = (rawRatio * 100).toInt();
    bool isOver = consommation > limite;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          _showBudgetDetails(budget);
        },
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      budget['category']['name'],
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_note, color: Colors.blue, size: 28),
                    onPressed: () async {
                      bool? refresh = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BudgetFormPage(userId: widget.userId, budget: budget),
                        ),
                      );
                      if (refresh == true) _loadBudgets();
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.redAccent, size: 24),
                    onPressed: () => _confirmDeletion(budget['id']),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildAmountDetails(consommation, limite),
                  _buildPercentageBadge(percentage, isOver),
                ],
              ),
              const SizedBox(height: 15),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progressRatio,
                  minHeight: 12,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isOver ? Colors.red : (progressRatio > 0.8 ? Colors.orange : Colors.green),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _buildStatusMessage(isOver, consommation, limite),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPercentageBadge(int percentage, bool isOver) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isOver ? Colors.red.shade50 : Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text("$percentage%",
          style: TextStyle(color: isOver ? Colors.red : Colors.green.shade700, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildAmountDetails(double consommation, double limite) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text("${consommation.toInt()} FCFA ", style: const TextStyle(fontWeight: FontWeight.w600)),
        Text("sur ${limite.toInt()} FCFA", style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildStatusMessage(bool isOver, double consommation, double limite) {
    return Text(
      isOver
          ? "Dépassement de ${(consommation - limite).toInt()} FCFA !"
          : "Il vous reste ${(limite - consommation).toInt()} FCFA",
      style: TextStyle(
          color: isOver ? Colors.red : Colors.green.shade700,
          fontSize: 13,
          fontWeight: FontWeight.bold
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance_wallet_outlined, size: 80, color: Colors.grey[300]),
          const Text("Aucun budget défini pour ce mois."),
        ],
      ),
    );
  }
}