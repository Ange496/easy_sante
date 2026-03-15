class Utilisateur {
  int? id;
  String nom;
  String email;
  String motDePasse;
  String role; // 'patient' ou 'medecin'

  Utilisateur({
    this.id,
    required this.nom,
    required this.email,
    required this.motDePasse,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'email': email,
      'mot_de_passe': motDePasse,
      'role': role,
    };
  }

  factory Utilisateur.fromMap(Map<String, dynamic> map) {
    return Utilisateur(
      id: map['id'],
      nom: map['nom'],
      email: map['email'],
      motDePasse: map['mot_de_passe'],
      role: map['role'],
    );
  }
}