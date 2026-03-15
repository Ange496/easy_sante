import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class PdfService {

  static Future<void> generateOrdonnance({
    required String patient,
    required String medecin,
    required String medicament,
    required String posologie,
    required String date,
  }) async {

    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [

              pw.Text(
                "ORDONNANCE MÉDICALE",
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 20),

              pw.Text("👨‍⚕️ Médecin : $medecin"),
              pw.Text("👤 Patient : $patient"),
              pw.Text("📅 Date : $date"),

              pw.Divider(height: 30),

              pw.Text(
                "Prescription",
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 10),

              pw.Bullet(text: "Médicament : $medicament"),
              pw.Bullet(text: "Posologie : $posologie"),

              pw.Spacer(),

              pw.Align(
                alignment: pw.Alignment.bottomRight,
                child: pw.Text(
                  "Signature du médecin",
                  style: const pw.TextStyle(fontSize: 12),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }
}
