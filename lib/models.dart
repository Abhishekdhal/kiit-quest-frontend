class User {
  final String id;
  final String name;
  final String email;
  final String school;
  final String branch;
  final String semester;
  final String phone;
  final String? role;
  final String? profilePictureUrl;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.school,
    required this.branch,
    required this.semester,
    required this.phone,
    this.role,
    this.profilePictureUrl,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      school: (json['school'] ?? '').toString(),
      branch: (json['branch'] ?? '').toString(),
      semester: (json['semester'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      role: json['role']?.toString(),
      profilePictureUrl: json['profilePictureUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'school': school,
      'branch': branch,
      'semester': semester,
      'phone': phone,
      'role': role,
      'profilePictureUrl': profilePictureUrl,
    };
  }
}

class CommunityPost {
  final String id;
  final String authorName;
  final String content;
  final int likesCount;
  final List<String> likedBy;
  final DateTime createdAt;

  CommunityPost({
    required this.id,
    required this.authorName,
    required this.content,
    required this.likesCount,
    required this.likedBy,
    required this.createdAt,
  });

  factory CommunityPost.fromJson(Map<String, dynamic> json) {
    return CommunityPost(
      id: (json['_id'] ?? '').toString(),
      authorName: (json['authorName'] ?? 'Admin').toString(),
      content: (json['content'] ?? '').toString(),
      likesCount: json['likesCount'] ?? 0,
      likedBy: List<String>.from(json['likedBy'] ?? []),
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  bool isLikedByUser(String userId) => likedBy.contains(userId);
}

class Subject {
  final String id;
  final String name;

  const Subject({required this.id, required this.name});

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Unknown Subject').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Subject && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class Year {
  final String year;
  final String semester;

  const Year({required this.year, required this.semester});

  factory Year.fromJson(Map<String, dynamic> json) {
    return Year(
      year: (json['year'] ?? '').toString(),
      semester: (json['semester'] ?? '').toString(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Year &&
          runtimeType == other.runtimeType &&
          year == other.year &&
          semester == other.semester;

  @override
  int get hashCode => year.hashCode ^ semester.hashCode;
}

class Pyq {
  final String id;
  final String subjectId;
  final String year;
  final String url;

  const Pyq({
    required this.id,
    required this.subjectId,
    required this.year,
    required this.url,
  });

  factory Pyq.fromJson(Map<String, dynamic> json) {
    return Pyq(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      subjectId: (json['subjectId'] ?? '').toString(),
      year: (json['year'] ?? '').toString(),
      url: (json['url'] ?? '').toString(),
    );
  }
}

class StudyMaterial {
  final String id;
  final String title;
  final String category;
  final String fileUrl;
  final String subjectName;
  final String subjectId;

  StudyMaterial({
    required this.id,
    required this.title,
    required this.category,
    required this.fileUrl,
    required this.subjectName,
    required this.subjectId,
  });

  factory StudyMaterial.fromJson(Map<String, dynamic> json) {
    return StudyMaterial(
      id: (json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? 'Notes').toString(),
      fileUrl: (json['fileUrl'] ?? '').toString(),
      subjectName: (json['subjectName'] ?? '').toString(),
      subjectId: (json['subjectId'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'fileUrl': fileUrl,
      'subjectName': subjectName,
      'subjectId': subjectId,
    };
  }
}
