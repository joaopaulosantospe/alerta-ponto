class AlertConfig {
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  AlertConfig({required this.isActive, required this.createdAt, required this.updatedAt});

  Map<String, dynamic> toJson() => {
    'isActive': isActive,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory AlertConfig.fromJson(Map<String, dynamic> json) => AlertConfig(
    isActive: json['isActive'] as bool,
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );

  AlertConfig copyWith({bool? isActive, DateTime? createdAt, DateTime? updatedAt}) => AlertConfig(
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
