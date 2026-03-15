class RendezVous {
  int? id;
  int idPatient;
  int idMedecin;
  String specialite;
  DateTime date;
  String heure;
  String statut; // 'programme', 'annule', 'termine'

  RendezVous({
    this.id,
    required this.idPatient,
    required this.idMedecin,
    required this.specialite,
    required this.date,
    required this.heure,
    this.statut = 'programme',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_patient': idPatient,
      'id_medecin': idMedecin,
      'specialite': specialite,
      'date': date.toIso8601String().split('T')[0], // YYYY-MM-DD
      'heure': heure,
      'statut': statut,
    };
  }

  factory RendezVous.fromMap(Map<String, dynamic> map) {
    return RendezVous(
      id: map['id'],
      idPatient: map['id_patient'],
      idMedecin: map['id_medecin'],
      specialite: map['specialite'],
      date: DateTime.parse(map['date']),
      heure: map['heure'],
      statut: map['statut'],
    );
  }
}