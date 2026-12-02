class ItemReport {
  const ItemReport({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.location,
    required this.date,
    required this.isLost,
    required this.createdAt,
    this.imagePath,
  });

  final String id;
  final String name;
  final String description;
  final String category;
  final String location;
  final DateTime date;
  final bool isLost;
  final DateTime createdAt;
  final String? imagePath;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'category': category,
    'location': location,
    'date': date.toIso8601String(),
    'isLost': isLost,
    'createdAt': createdAt.toIso8601String(),
    'imagePath': imagePath,
  };

  factory ItemReport.fromJson(Map<String, Object?> json) => ItemReport(
    id: json['id']! as String,
    name: json['name']! as String,
    description: json['description']! as String,
    category: json['category']! as String,
    location: json['location']! as String,
    date: DateTime.parse(json['date']! as String),
    isLost: json['isLost']! as bool,
    createdAt: DateTime.parse(json['createdAt']! as String),
    imagePath: json['imagePath'] as String?,
  );
}

class ClaimRequest {
  const ClaimRequest({
    required this.id,
    required this.itemId,
    required this.claimantName,
    required this.contact,
    required this.message,
    required this.createdAt,
    this.status = 'Pending',
  });

  final String id;
  final String itemId;
  final String claimantName;
  final String contact;
  final String message;
  final DateTime createdAt;
  final String status;

  Map<String, Object?> toJson() => {
    'id': id,
    'itemId': itemId,
    'claimantName': claimantName,
    'contact': contact,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
    'status': status,
  };

  factory ClaimRequest.fromJson(Map<String, Object?> json) => ClaimRequest(
    id: json['id']! as String,
    itemId: json['itemId']! as String,
    claimantName: json['claimantName']! as String,
    contact: json['contact']! as String,
    message: json['message']! as String,
    createdAt: DateTime.parse(json['createdAt']! as String),
    status: json['status'] as String? ?? 'Pending',
  );
}

class StudentProfile {
  const StudentProfile({this.name = '', this.contact = ''});

  final String name;
  final String contact;

  bool get isComplete => name.trim().isNotEmpty && contact.trim().isNotEmpty;

  Map<String, Object?> toJson() => {'name': name, 'contact': contact};

  factory StudentProfile.fromJson(Map<String, Object?> json) => StudentProfile(
    name: json['name'] as String? ?? '',
    contact: json['contact'] as String? ?? '',
  );
}
