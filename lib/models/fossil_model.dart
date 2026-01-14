import 'package:cloud_firestore/cloud_firestore.dart';

class FossilModel {
  final String id;
  final String name;
  final String? scientificName;
  final String location;
  final List<String> imageUrls;
  final String submittedBy;
  final DateTime submittedAt;
  final String status;
  
  final String aiDescription;
  final int matchPercent;
  final List<String> tags;
  final Map<String, String> userAnswers;
  
  final String? expertId;
  final DateTime? reviewedAt;
  final String? correctedName;
  final String? expertComments;

  FossilModel({
    required this.id,
    required this.name,
    this.scientificName,
    required this.location,
    required this.imageUrls,
    required this.submittedBy,
    required this.submittedAt,
    required this.status,
    required this.aiDescription,
    required this.matchPercent,
    required this.tags,
    required this.userAnswers,
    this.expertId,
    this.reviewedAt,
    this.correctedName,
    this.expertComments,
  });

  factory FossilModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FossilModel(
      id: doc.id,
      name: data['name'] ?? '',
      scientificName: data['scientificName'],
      location: data['location'] ?? '',
      imageUrls: List<String>.from(data['imageUrls'] ?? []),
      submittedBy: data['submittedBy'] ?? '',
      submittedAt: (data['submittedAt'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      aiDescription: data['aiDescription'] ?? '',
      matchPercent: data['matchPercent'] ?? 0,
      tags: List<String>.from(data['tags'] ?? []),
      userAnswers: Map<String, String>.from(data['userAnswers'] ?? {}),
      expertId: data['expertId'],
      reviewedAt: data['reviewedAt'] != null 
          ? (data['reviewedAt'] as Timestamp).toDate() 
          : null,
      correctedName: data['correctedName'],
      expertComments: data['expertComments'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'scientificName': scientificName,
      'location': location,
      'imageUrls': imageUrls,
      'submittedBy': submittedBy,
      'submittedAt': Timestamp.fromDate(submittedAt),
      'status': status,
      'aiDescription': aiDescription,
      'matchPercent': matchPercent,
      'tags': tags,
      'userAnswers': userAnswers,
      'expertId': expertId,
      'reviewedAt': reviewedAt != null ? Timestamp.fromDate(reviewedAt!) : null,
      'correctedName': correctedName,
      'expertComments': expertComments,
    };
  }

  FossilModel copyWith({
    String? name,
    String? correctedName,
    String? expertComments,
    String? expertId,
    DateTime? reviewedAt,
    String? status,
  }) {
    return FossilModel(
      id: id,
      name: name ?? this.name,
      scientificName: scientificName,
      location: location,
      imageUrls: imageUrls,
      submittedBy: submittedBy,
      submittedAt: submittedAt,
      status: status ?? this.status,
      aiDescription: aiDescription,
      matchPercent: matchPercent,
      tags: tags,
      userAnswers: userAnswers,
      expertId: expertId ?? this.expertId,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      correctedName: correctedName ?? this.correctedName,
      expertComments: expertComments ?? this.expertComments,
    );
  }
}
