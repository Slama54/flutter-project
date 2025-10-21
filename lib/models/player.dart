class Player {
  final String id;
  final String nom;
  final String prenom;
  final String dateNaiss;
  final String tel;
  final String photoUrl;
  final String clubId;

  Player({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.dateNaiss,
    required this.tel,
    required this.photoUrl,
    required this.clubId,
  });

  factory Player.fromMap(String id, Map<String, dynamic> map) {
    return Player(
      id: id,
      nom: map['nom'] ?? '',
      prenom: map['prenom'] ?? '',
      dateNaiss: map['dateNaiss'] ?? '',
      tel: map['tel'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      clubId: map['clubId'] ?? '',
    );
  }
}
