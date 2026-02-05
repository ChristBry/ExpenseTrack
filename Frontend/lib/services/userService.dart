import 'dart:convert';
import 'package:http/http.dart' as http;

class userService {
  static const String baseUrl = "http://172.20.10.3:8081/api";

  // ENDPOINTS : USERS
  /// Endpoint: /api/users/login
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/users/login?email=$email&password=$password"),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      return null;
    }
  }

  /// Endpoint: /api/users/register
  static Future<bool> register(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse("$baseUrl/users/register"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": username,
        "email": email,
        "password": password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return true;
    } else {
      return false;
    }
  }

  // ENDPOINTS : CATEGORIES
  /// Endpoint: /api/users/categories (Listes des categories pour l'utilisateur)
  static Future<List<dynamic>> getCategoriesByUser(int userId) async {
    final response = await http.get(Uri.parse("$baseUrl/categories/user/$userId"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors du chargement des catégories");
    }
  }

  /// Endpoint: /api/users/categories/{id} (Récupérer les infos d'une categorie)
  static Future<List<dynamic>> getCategoryById(int categoryId) async {
      final response = await http.get(Uri.parse("$baseUrl/categories/$categoryId"));
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Erreur lors du chargement des données");
      }
  }

  /// Endpoint: /api/categories/add (Ajouter une catégorie)
  static Future<dynamic> addCategory(Map<String, dynamic> categoryData) async {
    final response = await http.post(
      Uri.parse("$baseUrl/categories/add"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(categoryData),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors de l'ajout de la catégorie");
    }
  }

  /// Endpoint: /api/users/catgories/edit (Modifier une catégorie)
  static Future<dynamic> editCategory(int id, String newName) async {
    final response = await http.put(
      Uri.parse("$baseUrl/categories/edit/$id?newName=$newName"),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors de la modification de la catégorie");
    }
  }

  /// Endpoint: /api/users/catgories/delete (Supprimer une catégorie)
  static Future<void> deleteCategory(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/categories/delete/$id"));
    if (response.statusCode != 200) {
      throw Exception("Erreur lors de la suppression de la catégorie");
    }
  }

  // ENDPOINT : TRANSACTIONS
  /// Récuperer la liste des transactions pour un utilisateur
  static Future<List<dynamic>> getTransactionsByUser(int userId) async {
    final response = await http.get(Uri.parse("$baseUrl/transactions/user/$userId"));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors du chargement des transactions");
    }
  }

  /// Ajouter une transaction
  static Future<dynamic> addTransaction(Map<String, dynamic> txData) async {
    final response = await http.post(
      Uri.parse("$baseUrl/transactions/create"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(txData),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors de l'ajout de la transaction : ${response.body}");
    }
  }

  /// Modifier une transaction
  static Future<dynamic> updateTransaction(int id, Map<String, dynamic> transactionData) async {
    final response = await http.put(
      Uri.parse("$baseUrl/transactions/edit/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(transactionData),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors de la modification de la transaction");
    }
  }

  /// Supprimer une transaction
  static Future<void> deleteTransaction(int id) async {
    final response = await http.delete(
      Uri.parse("$baseUrl/transactions/delete/$id"),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception("Erreur lors de la suppression de la transaction : ${response.body}");
    }
  }

  /// Récupérer les transactions par catégorie
  static Future<List<dynamic>> getTransactionsByCategory(int categoryId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/transactions/category/$categoryId"),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors du chargement des transactions par catégorie : ${response.body}");
    }
  }

  /// Récupérer les transactions par type (CREDIT ou DEBIT)
  static Future<List<dynamic>> getTransactionsByType(String type) async {
    final response = await http.get(
      Uri.parse("$baseUrl/transactions/type/$type"),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors du chargement des transactions par type : ${response.body}");
    }
  }

  /// Total par utilisateur et type (CREDIT ou DEBIT)
  static Future<double> calculateTotalByType(int userId, String type) async {
    final response = await http.get(
      Uri.parse("$baseUrl/transactions/total/$userId/type/$type"),
    );
    if (response.statusCode == 200) {
      return double.tryParse(response.body) ?? 0.0;
    } else {
      throw Exception("Erreur lors du calcul du total par type : ${response.body}");
    }
  }

  /// Total par utilisateur et catégorie
  static Future<double> calculateTotalByCategory(int userId, int categoryId) async {
    final response = await http.get(
      Uri.parse("$baseUrl/transactions/total/$userId/category/$categoryId"),
    );
    if (response.statusCode == 200) {
      return double.tryParse(response.body) ?? 0.0;
    } else {
      throw Exception("Erreur lors du calcul du total par catégorie : ${response.body}");
    }
  }

  /// Transactions par catégorie et type
  static Future<List<dynamic>> getTransactionsByCategoryAndType(int categoryId, String type) async {
    final response = await http.get(
      Uri.parse("$baseUrl/transactions/category/$categoryId/type/$type"),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors du chargement des transactions par catégorie et type : ${response.body}");
    }
  }

  /// Filtrer les transactions par categories et dates
  static Future<List<dynamic>> getFilteredDate({required int userId, required String date}) async {

    final response = await http.get(Uri.parse("$baseUrl/transactions/filter?userId=$userId&date=$date"));

    print(date);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors du filtrage des transactions");
    }
  }

  /// Filtrer les transactions par categories et dates
  static Future<List<dynamic>> getFilteredCategory({required int userId, int? categoryId}) async {

    final response = await http.get(Uri.parse("$baseUrl/transactions/filter?userId=$userId&categoryId=$categoryId"));

    print(categoryId);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur lors du filtrage des transactions");
    }
  }

  /// Repartitions des transactions par mois et categories
  static Future<List<dynamic>> getMonthlyStats(int userId) async {
    final response = await http.get(Uri.parse("$baseUrl/transactions/stats/$userId"));
    if (response.statusCode == 200) return jsonDecode(response.body);
    return [];
  }

  static Future<double> calculateTotalByCategoryAndType(int userId, int categoryId, String type) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/transactions/total/$userId/$categoryId/$type"),
      );

      if (response.statusCode == 200) {
        // On convertit la réponse (String/Double) en double
        return double.parse(response.body);
      } else {
        print("Erreur serveur : ${response.statusCode}");
        return 0.0;
      }
    } catch (e) {
      print("Erreur lors de l'appel calculateTotalByCategoryAndType : $e");
      return 0.0;
    }
  }

  // ENDPOINT : BUDGET
  /// Lister les budgets par utilisateur
  static Future<List<dynamic>> getBudgetsByUser(int userId) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/budgets/user/$userId"),
        headers: {"Content-Type": "application/json"},
      );

      if (response.statusCode == 200) {
        // Le JSON contient maintenant le champ 'consommation' calculé par Spring Boot
        return jsonDecode(response.body);
      } else {
        throw Exception("Erreur serveur : ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Impossible de charger les budgets : $e");
    }
  }

  /// Ajouter un budget
  static Future<void> addBudget(Map<String, dynamic> budgetData) async {
    final response = await http.post(
      Uri.parse("$baseUrl/budgets/create"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(budgetData),
    );
    if (response.statusCode != 200) throw Exception("Erreur de création du budget");
  }

  /// Modifier un budget
  static Future<void> updateBudget(int id, Map<String, dynamic> data) async {
    final response = await http.put(
      Uri.parse("$baseUrl/budgets/edit/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(data),
    );
    print(response.statusCode);
    if (response.statusCode != 200) throw Exception("Erreur de modification");
  }

  /// Supprimer un budget établie
  static Future<void> deleteBudget(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/budgets/delete/$id"));
    if (response.statusCode != 200) throw Exception("Erreur de suppression");
  }

}