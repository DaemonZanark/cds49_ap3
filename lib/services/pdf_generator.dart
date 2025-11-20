import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:mobil_cds49/models/user.dart';
import 'package:mobil_cds49/models/score.dart';
import 'package:mobil_cds49/models/categorie.dart';

class PdfGenerator {
  static Future<void> generateAndShowPdf(User user, List<Score> scores, List<DateTime> lessons, List<Categorie> categories) async {
    final pdf = pw.Document();

    // CORRIGÉ : Charge les polices directement depuis les assets de l'application
    final fontData = await rootBundle.load("assets/fonts/Roboto-Regular.ttf");
    final boldFontData = await rootBundle.load("assets/fonts/Roboto-Bold.ttf");
    final font = pw.Font.ttf(fontData);
    final boldFont = pw.Font.ttf(boldFontData);

    final categoryMap = {for (var cat in categories) cat.id: cat.libelle};

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return [
            _buildHeader(user, font, boldFont),
            pw.SizedBox(height: 20),
            _buildScoresSection(scores, categoryMap, font, boldFont),
            pw.SizedBox(height: 20),
            _buildLessonsSection(lessons, font, boldFont),
          ];
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static pw.Widget _buildHeader(User user, pw.Font font, pw.Font boldFont) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Rapport de Données Utilisateur', style: pw.TextStyle(font: boldFont, fontSize: 24)),
        pw.SizedBox(height: 10),
        pw.Text('${user.nomeleve?.toUpperCase() ?? ''} ${user.prenomeleve ?? ''}', style: pw.TextStyle(font: boldFont, fontSize: 18)),
        pw.Text('Email: ${user.emaileleve ?? 'Non renseigné'}', style: pw.TextStyle(font: font)),
        pw.Text('Date de naissance: ${user.datenaissanceeleve ?? 'Non renseigné'}', style: pw.TextStyle(font: font)),
      ],
    );
  }

  static pw.Widget _buildScoresSection(List<Score> scores, Map<int, String> categoryMap, pw.Font font, pw.Font boldFont) {
    if (scores.isEmpty) {
      return pw.Text('Aucun score enregistré.', style: pw.TextStyle(font: font));
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Historique des Scores', style: pw.TextStyle(font: boldFont, fontSize: 18)),
        pw.SizedBox(height: 10),
        // CORRIGÉ : Utilisation de pw.Table.fromTextArray
        pw.TableHelper.fromTextArray(
          headers: ['Date', 'Score', 'Catégorie'],
          data: scores.map((score) {
            final date = DateFormat('dd/MM/yyyy HH:mm').format(score.date.toLocal());
            final categoryName = score.categorieId != null ? categoryMap[score.categorieId] : 'Aléatoire';
            return [date, '${score.score}/${score.nbQuestions}', categoryName ?? 'Inconnue'];
          }).toList(),
          headerStyle: pw.TextStyle(font: boldFont),
          cellStyle: pw.TextStyle(font: font),
          border: pw.TableBorder.all(),
          headerDecoration: pw.BoxDecoration(color: PdfColors.grey300),
        ),
      ],
    );
  }

  static pw.Widget _buildLessonsSection(List<DateTime> lessons, pw.Font font, pw.Font boldFont) {
    if (lessons.isEmpty) {
      return pw.Text('Aucune leçon planifiée.', style: pw.TextStyle(font: font));
    }

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text('Historique des Leçons', style: pw.TextStyle(font: boldFont, fontSize: 18)),
        pw.SizedBox(height: 10),
        ...lessons.map((lesson) {
          final date = DateFormat('EEEE d MMMM y à HH:mm', 'fr_FR').format(lesson.toLocal());
          return pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 2),
            child: pw.Text('- $date', style: pw.TextStyle(font: font)),
          );
        }).toList(),
      ],
    );
  }
}
