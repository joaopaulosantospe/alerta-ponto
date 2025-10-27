class UserProfile {
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile({required this.name, required this.createdAt, required this.updatedAt});

  Map<String, dynamic> toJson() => {
    'name': name,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  UserProfile copyWith({String? name, DateTime? createdAt, DateTime? updatedAt}) => UserProfile(
    name: name ?? this.name,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
