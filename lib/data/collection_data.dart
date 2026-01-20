import '../models/collection_item.dart';

class CollectionData {
  static final List<CollectionItem> items = [
    CollectionItem(
      id: '1',
      name: 'T-Rex',
      imageUrl: 'assets/images/collection/trex.png',
      description: 'Tyrannosaurus Rex - King of the dinosaurs',
      isUnlocked: true,
    ),
    CollectionItem(
      id: '2',
      name: 'Mosasaur',
      imageUrl: '',
      description: 'Marine reptile from the Late Cretaceous',
      isUnlocked: false,
    ),
    CollectionItem(
      id: '3',
      name: 'Megalodon Tooth',
      imageUrl: '',
      description: 'Tooth from the largest shark that ever lived',
      isUnlocked: false,
    ),
    CollectionItem(
      id: '4',
      name: 'Triceratops',
      imageUrl: '',
      description: 'Three-horned dinosaur from the Late Cretaceous',
      isUnlocked: false,
    ),
    CollectionItem(
      id: '5',
      name: 'Ammonite',
      imageUrl: '',
      description: 'Spiral-shelled marine mollusk',
      isUnlocked: false,
    ),
    CollectionItem(
      id: '6',
      name: 'Pteranodon',
      imageUrl: '',
      description: 'Flying reptile with impressive wingspan',
      isUnlocked: false,
    ),
    CollectionItem(
      id: '7',
      name: 'Stegosaurus',
      imageUrl: '',
      description: 'Plated dinosaur from the Jurassic period',
      isUnlocked: false,
    ),
    CollectionItem(
      id: '8',
      name: 'Plesiosaur',
      imageUrl: '',
      description: 'Long-necked marine reptile',
      isUnlocked: false,
    ),
  ];
}
