import 'package:expensetrack/pages/budgetpages/budgetlistpage.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:expensetrack/services/userService.dart';
import 'package:expensetrack/pages/categorypages/categorylistpage.dart';
import 'package:expensetrack/pages/transactionpages/transactionlistpage.dart';

class HomePage extends StatefulWidget {
  final int userId;
  final String username;

  const HomePage({super.key, required this.userId, required this.username});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double totalDepenses = 0.0;
  double totalBudgets = 0.0;
  Map<String, double> categoryData = {};
  bool isLoading = true;
  List<dynamic> budgetsData = [];
  List<dynamic> monthlyStats = [];
  Map<String, double> expenseCategoryData = {};
  Map<String, double> incomeCategoryData = {};

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text("Déconnexion"),
          content: const Text("Êtes-vous sûr de vouloir vous déconnecter ?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Annuler", style: TextStyle(color: Colors.grey.shade600)),
            ),
            ElevatedButton(
              onPressed: () {
                // On ferme la boîte de dialogue
                Navigator.pop(context);
                // On redirige vers la page de login en vidant la pile de navigation
                Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade400,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("Déconnexion", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _fetchDashboardData() async {
    setState(() => isLoading = true);
    try {
      final double credit = await userService.calculateTotalByType(widget.userId, "CREDIT");
      final double debit = await userService.calculateTotalByType(widget.userId, "DEBIT");
      final List<dynamic> categories = await userService.getCategoriesByUser(widget.userId);
      final List<dynamic> budgets = await userService.getBudgetsByUser(widget.userId);
      final stats = await userService.getMonthlyStats(widget.userId);

      Map<String, double> tempCategoryData = {};
      Map<String, double> tempExpenseData = {};
      Map<String, double> tempIncomeData = {};

      for (var cat in categories) {
        String catName = cat["name"];
        int catId = cat["id"];

        double totalForCat = await userService.calculateTotalByCategory(widget.userId, catId);
        double totalDebit = await userService.calculateTotalByCategoryAndType(widget.userId, catId, "DEBIT");
        double totalCredit = await userService.calculateTotalByCategoryAndType(widget.userId, catId, "CREDIT");

        if (totalDebit > 0) tempExpenseData[catName] = totalDebit;
        if (totalCredit > 0) tempIncomeData[catName] = totalCredit;

        if (totalForCat > 0) {
          tempCategoryData[catName] = totalForCat;
        }
      }

      setState(() {
        totalBudgets = credit;
        totalDepenses = debit;
        categoryData = tempCategoryData;
        isLoading = false;
        budgetsData = budgets;
        monthlyStats = stats;
        expenseCategoryData = tempExpenseData;
        incomeCategoryData = tempIncomeData;
      });

    } catch (e) {
      print("Erreur lors de la récupération des données : $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.green.shade700,
        title: Text("Bonjour, ${widget.username.toUpperCase()} 👋",
            style: TextStyle(fontSize: 22, color: Colors.white, fontWeight: FontWeight.bold)
        ),
        actions: [
          IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _fetchDashboardData,
              color: Colors.white
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => _showLogoutDialog(context),
            color: Colors.white,
            tooltip: "Se déconnecter",
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        child: Column(
          children: [
            _buildHeaderSection(),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- SECTION 1 : ANALYSE DES FLUX (Histogramme + Ligne) ---
                  const Text("Analyse des Flux", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  _buildBarTrendChart(),
                  const SizedBox(height: 15),

                  // Graphique des Dépenses
                  _buildPieCard("Répartition des Dépenses", expenseCategoryData, totalDepenses, Colors.redAccent),
                  const SizedBox(height: 15),

                  // Graphique des Entrées
                  _buildPieCard("Sources de Revenus", incomeCategoryData, totalBudgets, Colors.blueAccent),
                  const SizedBox(height: 15),

                  // --- SECTION 2 : ÉTAT DES BUDGETS (Tableau) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Suivi des Budgets", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => BudgetListPage(userId: widget.userId))),
                        child: const Text("Voir tout"),
                      )
                    ],
                  ),
                  _buildBudgetSummaryTable(),

                  const SizedBox(height: 25),

                  // --- SECTION 3 : ACTIONS RAPIDES ---
                  const Text("Actions Rapides", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  _buildMenuGrid(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- LE WIDGET HEADER (SOLDE + STATS) ---
  Widget _buildHeaderSection() {
    final double soldeRestant = totalBudgets - totalDepenses;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: BoxDecoration(
        color: Colors.green.shade700,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Column(
        children: [
          const Text("Solde Restant", style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 5),
          Text("${soldeRestant.toInt()} FCFA",
              style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildHeaderStat("Dépenses", "${totalDepenses.toInt()}", Icons.arrow_downward, Colors.redAccent),
              const SizedBox(width: 15),
              _buildHeaderStat("Revenus", "${totalBudgets.toInt()}", Icons.account_balance_wallet, Colors.blueAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat(String title, String value, IconData icon, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
        child: Row(
          children: [
            CircleAvatar(backgroundColor: Colors.white, radius: 18, child: Icon(icon, size: 18, color: iconColor)),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  Text("$value FCFA", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBarTrendChart() {
    // 1. Calcul dynamique du plafond du graphique (Max Y)
    double maxVal = 0;
    for (var stat in monthlyStats) {
      if (stat['income'] > maxVal) maxVal = stat['income'].toDouble();
      if (stat['expense'] > maxVal) maxVal = stat['expense'].toDouble();
    }

    return Container(
      height: 250,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: monthlyStats.isEmpty
          ? const Center(child: Text("Chargement des analyses..."))
          : BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxVal * 1.3, // 30% d'espace au-dessus pour la clarté
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(

              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  "${rod.toY.toInt()} FCFA",
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            // --- AXE DES X (MOIS DYNAMIQUES) ---
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  int index = value.toInt();
                  if (index >= 0 && index < monthlyStats.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                          monthlyStats[index]['month'].toString(),
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 10, fontWeight: FontWeight.bold)
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          // --- GÉNÉRATION DES GROUPES DE BARRES ---
          barGroups: monthlyStats.asMap().entries.map((entry) {
            int index = entry.key;
            var data = entry.value;
            return _generateGroup(
                index,
                data['income'].toDouble(),
                data['expense'].toDouble()
            );
          }).toList(),
          // --- LIGNE DE TENDANCE (EXTRA LINES) ---
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: totalDepenses, // Moyenne ou seuil critique
                color: Colors.red.withOpacity(0.2),
                strokeWidth: 1,
                dashArray: [5, 5],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  labelResolver: (line) => 'Seuil actuel',
                  style: const TextStyle(fontSize: 9, color: Colors.red),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  BarChartGroupData _generateGroup(int x, double income, double expense) {
    return BarChartGroupData(
      x: x,
      barRods: [
        // Barre Revenu (Bleue)
        BarChartRodData(
          toY: income,
          color: Colors.blueAccent.shade200,
          width: 10,
          borderRadius: BorderRadius.circular(4),
          backDrawRodData: BackgroundBarChartRodData(show: true, toY: 0, color: Colors.grey.shade100),
        ),
        // Barre Dépense (Rouge)
        BarChartRodData(
          toY: expense,
          color: Colors.redAccent.shade200,
          width: 10,
          borderRadius: BorderRadius.circular(4),
          backDrawRodData: BackgroundBarChartRodData(show: true, toY: 0, color: Colors.grey.shade100),
        ),
      ],
    );
  }

  Widget _buildBudgetSummaryTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: budgetsData.length > 3 ? 3 : budgetsData.length, // On affiche les 3 premiers
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final b = budgetsData[index];
          double limite = b['montantLimit'].toDouble();
          double conso = b['consommation']?.toDouble() ?? 0.0;
          double percent = (conso / limite).clamp(0.0, 1.0);

          return Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(b['category']['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    Text("${(percent * 100).toInt()}%",
                        style: TextStyle(color: percent > 0.9 ? Colors.red : Colors.green, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 6,
                    backgroundColor: Colors.grey.shade200,
                    color: percent > 0.9 ? Colors.red : Colors.green,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("${conso.toInt()} FCFA", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    Text("Limite: ${limite.toInt()} FCFA", style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildVisualAnalysis() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: categoryData.isEmpty
            ? const SizedBox(height: 150, child: Center(child: Text("Aucune donnée disponible")))
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Répartition par catégorie",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            Row(
              children: [
                // --- LE GRAPHIQUE ---
                SizedBox(
                  height: 140,
                  width: 140,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 30,
                      sections: categoryData.entries.map((entry) {
                        final index = categoryData.keys.toList().indexOf(entry.key);
                        return PieChartSectionData(
                          value: entry.value,
                          title: '', // On cache le titre sur le graphe pour la clarté
                          color: Colors.primaries[index % Colors.primaries.length],
                          radius: 40,
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                // --- LA LÉGENDE DYNAMIQUE ---
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: categoryData.entries.map((entry) {
                      final index = categoryData.keys.toList().indexOf(entry.key);
                      final double percentage = (entry.value / totalDepenses) * 100;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: Colors.primaries[index % Colors.primaries.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                entry.key,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              "${percentage.toStringAsFixed(1)}%",
                              style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieCard(String title, Map<String, double> data, double total, Color themeColor) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: data.isEmpty
            ? SizedBox(height: 100, child: Center(child: Text("Aucune donnée pour $title")))
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 20),
            Row(
              children: [
                SizedBox(
                  height: 130,
                  width: 130,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 35,
                      sections: data.entries.map((entry) {
                        final index = data.keys.toList().indexOf(entry.key);
                        return PieChartSectionData(
                          value: entry.value,
                          title: '',
                          color: Colors.primaries[index % Colors.primaries.length],
                          radius: 35,
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    children: data.entries.map((entry) {
                      final index = data.keys.toList().indexOf(entry.key);
                      final double percentage = total > 0 ? (entry.value / total) * 100 : 0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Container(width: 8, height: 8, decoration: BoxDecoration(
                              color: Colors.primaries[index % Colors.primaries.length],
                              shape: BoxShape.circle,
                            )),
                            const SizedBox(width: 8),
                            Expanded(child: Text(entry.key, style: const TextStyle(fontSize: 11))),
                            Text("${percentage.toStringAsFixed(1)}%", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.3,
      children: [
        _buildMenuCard(context, "Transactions", Icons.receipt_long_rounded, Colors.orange, TransactionListPage(userId: widget.userId)),
        _buildMenuCard(context, "Catégories", Icons.grid_view_rounded, Colors.purple, CategoryListPage(userId: widget.userId)),
        _buildMenuCard(context, "Budget", Icons.monetization_on, Colors.green, BudgetListPage(userId: widget.userId)),
      ],
    );
  }

  Widget _buildMenuCard(BuildContext context, String title, IconData icon, Color color, Widget page) {
    return InkWell(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => page)).then((_) => _fetchDashboardData()),
      child: Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 5))]),
        child: Column(mainAxisAlignment: MainAxisAlignment.center,
            children: [Icon(icon, size: 35, color: color), const SizedBox(height: 10), Text(title, style: const TextStyle(fontWeight: FontWeight.bold))]),
      ),
    );
  }
}