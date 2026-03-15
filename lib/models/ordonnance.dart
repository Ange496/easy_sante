class Ordonnance {
  int? id;
  int idPatient;
  int idMedecin;
  String nomMedicament;
  String posologie;
  DateTime datePrescription;

  Ordonnance({
    this.id,
    required this.idPatient,
    required this.idMedecin,
    required this.nomMedicament,
    required this.posologie,
    required this.datePrescription,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_patient': idPatient,
      'id_medecin': idMedecin,
      'nom_medicament': nomMedicament,
      'posologie': posologie,
      'date_prescription': datePrescription.toIso8601String(),
    };
  }

  factory Ordonnance.fromMap(Map<String, dynamic> map) {
    return Ordonnance(
      id: map['id'],
      idPatient: map['id_patient'],
      idMedecin: map['id_medecin'],
      nomMedicament: map['nom_medicament'],
      posologie: map['posologie'],
      datePrescription: DateTime.parse(map['date_prescription']),
    );
  }
}