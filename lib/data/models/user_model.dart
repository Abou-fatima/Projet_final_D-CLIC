import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

@immutable
class UserModel {
  final String uid;
  final String email;
  final String fullName;
  final SchoolLevel schoolLevel;
  final SchoolOption? schoolOption;
  final String? schoolName;
  final DateTime createdAt;
  final bool isPremium;
   final String? profileImageUrl;
  final Map<String, dynamic> progress;
  final List<String> recentQuestions;
  final Map<String, double> subjectScores;

  const UserModel({
    required this.uid,
    required this.email,
    required this.fullName,
    required this.schoolLevel,
    this.schoolOption,
    this.schoolName,
    required this.createdAt,
    this.isPremium = false,
    this.profileImageUrl, 
    this.progress = const {},
    this.recentQuestions = const [],
    this.subjectScores = const {},
  });

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      email: data['email'] ?? '',
      fullName: data['fullName'] ?? '',
      schoolLevel: SchoolLevel.values.firstWhere(
        (e) => e.toString().split('.').last == data['schoolLevel'],
        orElse: () => SchoolLevel.primary,
      ),
      schoolOption: data['schoolOption'] != null
          ? SchoolOption.values.firstWhere(
              (e) => e.toString().split('.').last == data['schoolOption'],
            )
          : null,
      schoolName: data['schoolName'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      isPremium: data['isPremium'] ?? false,
      progress: Map<String, dynamic>.from(data['progress'] ?? {}),
      recentQuestions: List<String>.from(data['recentQuestions'] ?? []),
      subjectScores: Map<String, double>.from(data['subjectScores'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      'fullName': fullName,
      'schoolLevel': schoolLevel.toString().split('.').last,
      'schoolOption': schoolOption?.toString().split('.').last,
      'schoolName': schoolName,
      'createdAt': Timestamp.fromDate(createdAt),
      'isPremium': isPremium,
      'progress': progress,
      'recentQuestions': recentQuestions,
      'subjectScores': subjectScores,
    };
  }

  UserModel copyWith({
    String? uid,
    String? email,
    String? fullName,
    SchoolLevel? schoolLevel,
    SchoolOption? schoolOption,
    String? schoolName,
    DateTime? createdAt,
    bool? isPremium,
    Map<String, dynamic>? progress,
    List<String>? recentQuestions,
    Map<String, double>? subjectScores,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      schoolLevel: schoolLevel ?? this.schoolLevel,
      schoolOption: schoolOption ?? this.schoolOption,
      schoolName: schoolName ?? this.schoolName,
      createdAt: createdAt ?? this.createdAt,
      isPremium: isPremium ?? this.isPremium,
      progress: progress ?? this.progress,
      recentQuestions: recentQuestions ?? this.recentQuestions,
      subjectScores: subjectScores ?? this.subjectScores,
    );
  }
}

enum SchoolLevel { primary, middle, high }

enum SchoolOption { experimentalSciences, mathematics, social }
