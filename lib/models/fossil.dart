enum FossilStatus { approved, pending }

class Fossil {
  final String id;
  final String name;
  final String scientificName;
  final String finderName;
  final String dateSubmitted;
  final FossilStatus status;
  final int colorSeed;
  final bool isMyCollection;
  
  Fossil({
    required this.id,
    required this.name,
    required this.scientificName,
    required this.finderName,
    required this.dateSubmitted,
    required this.status,
    required this.colorSeed,
    required this.isMyCollection,
  });
}
