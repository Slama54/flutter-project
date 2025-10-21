class Club {
  final String id;
  final String libelle;

  Club({required this.id, required this.libelle});

  Map<String, dynamic> toMap() {
    return {'id': id, 'libelle': libelle};
  }

  factory Club.fromMap(String id, Map<String, dynamic> map) {
    return Club(id: id, libelle: map['libelle']);
  }
}