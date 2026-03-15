class Antecedent {
  int? id;
  int idPatient;
  String description;
  DateTime date;

  Antecedent({
    this.id,
    required this.idPatient,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'id_patient': idPatient,
      'description': description,
      'date': date.toIso8601String(),
    };
  }

  factory Antecedent.fromMap(Map<String, dynamic> map) {
    return Antecedent(
      id: map['id'],
      idPatient: map['id_patient'],
      description: map['description'],
      date: DateTime.parse(map['date']),
    );
  }
}