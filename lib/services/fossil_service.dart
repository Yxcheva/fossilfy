import '../models/fossil.dart';

class FossilService {
  static final List<Fossil> _allFossils = [
    Fossil(
      id: '1',
      name: "Heart urchin",
      scientificName: "Echinocardium cordatum",
      finderName: "Mike",
      dateSubmitted: "20/08/2024",
      status: FossilStatus.approved,
      colorSeed: 0xFF8D6E63,
      isMyCollection: false,
    ),
    Fossil(
      id: '2',
      name: "Ammonite",
      scientificName: "Perisphinctes tenuiplicatus",
      finderName: "Sarah",
      dateSubmitted: "18/08/2024",
      status: FossilStatus.approved,
      colorSeed: 0xFFA1887F,
      isMyCollection: true,
    ),
    Fossil(
      id: '3',
      name: "Ammonite",
      scientificName: "Perisphinctes tenuiplicatus",
      finderName: "Emma",
      dateSubmitted: "10/08/2024",
      status: FossilStatus.approved,
      colorSeed: 0xFFBCAAA4,
      isMyCollection: false,
    ),
    Fossil(
      id: '4',
      name: "Belemnite",
      scientificName: "Cylindroteuthis",
      finderName: "You",
      dateSubmitted: "05/08/2024",
      status: FossilStatus.approved,
      colorSeed: 0xFFD7CCC8,
      isMyCollection: true,
    ),
    Fossil(
      id: '5',
      name: "Trilobite",
      scientificName: "Phacops rana",
      finderName: "John",
      dateSubmitted: "01/08/2024",
      status: FossilStatus.approved,
      colorSeed: 0xFF795548,
      isMyCollection: false,
    ),
    Fossil(
      id: '99',
      name: "Unknown Bone",
      scientificName: "Unidentified",
      finderName: "You",
      dateSubmitted: "15/08/2024",
      status: FossilStatus.pending,
      colorSeed: 0xFF5D4037,
      isMyCollection: true,
    ),
    Fossil(
      id: '100',
      name: "Shell Fragment",
      scientificName: "Bivalvia",
      finderName: "You",
      dateSubmitted: "22/08/2024",
      status: FossilStatus.pending,
      colorSeed: 0xFF4E342E,
      isMyCollection: true,
    ),
  ];
  
  List<Fossil> getAllApproved() => 
      _allFossils.where((f) => f.status == FossilStatus.approved).toList();
  
  List<Fossil> getMyCollection() => 
      _allFossils.where((f) => f.status == FossilStatus.approved && f.isMyCollection).toList();
  
  List<Fossil> getPending() => 
      _allFossils.where((f) => f.status == FossilStatus.pending).toList();
}
