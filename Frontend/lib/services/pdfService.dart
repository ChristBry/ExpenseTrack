import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';

class PdfService {
  static Future<void> generateTransactionReport(List<dynamic> transactions) async {
    final pdf = pw.Document();
    final dateStr = DateFormat('dd/MM/yyyy').format(DateTime.now());

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          // En-tête du rapport
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text("Rapport de Depenses", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.Text("Date: $dateStr"),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // Tableau des transactions
          pw.TableHelper.fromTextArray(
            headers: ['Date', 'Description', 'Catégorie', 'Type', 'Montant'],
            data: transactions.map((tx) {
              return [
                tx['date'] != null
                    ? DateFormat('dd/MM/yy').format(DateTime.parse(tx['date']))
                    : 'N/A',
                tx['description']?.toString() ?? '',
                tx['category']?['name']?.toString() ?? 'N/A',
                tx['type']?.toString() ?? '',
                "${tx['montant'] ?? 0} FCFA",
              ];
            }).toList(),
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.green700),
            cellHeight: 30,
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              4: pw.Alignment.centerRight,
            },
          ),

          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 20),
            child: pw.Divider(),
          ),

          // Total
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text(
              "Total: ${calculateTotal(transactions)} FCFA",
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    // Afficher l'aperçu avant impression ou enregistrement
    await Printing.layoutPdf(onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static String calculateTotal(List<dynamic> transactions) {
    double total = 0;
    for (var tx in transactions) {
      if (tx['type'] == "DEBIT") total += tx['montant'];
    }
    return total.toStringAsFixed(2);
  }
}