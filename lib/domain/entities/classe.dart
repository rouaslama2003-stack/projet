class Classe {
  final String id, nom, niveau;
  final String? profPrincipalId;
  final List<String> professeursIds;

  const Classe({
    required this.id,
    required this.nom,
    this.niveau = '',
    this.profPrincipalId,
    this.professeursIds = const [],
  });
}
