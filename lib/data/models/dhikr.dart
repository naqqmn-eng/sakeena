class Dhikr {
  const Dhikr({
    required this.id,
    required this.text,
    this.description,
    required this.isBuiltIn,
  });

  final String id;
  final String text;
  final String? description;
  final bool isBuiltIn;

  String get buttonLabel {
    final String trimmed = text.trim();
    if (trimmed.length <= 22) {
      return trimmed;
    }
    return 'تسبيح';
  }

  Dhikr copyWith({
    String? id,
    String? text,
    String? description,
    bool? isBuiltIn,
    bool clearDescription = false,
  }) {
    return Dhikr(
      id: id ?? this.id,
      text: text ?? this.text,
      description: clearDescription ? null : (description ?? this.description),
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'text': text,
      'description': description,
      'isBuiltIn': isBuiltIn,
    };
  }

  factory Dhikr.fromJson(Map<String, dynamic> json) {
    return Dhikr(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      description: json['description'] as String?,
      isBuiltIn: json['isBuiltIn'] as bool? ?? false,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Dhikr &&
        other.id == id &&
        other.text == text &&
        other.description == description &&
        other.isBuiltIn == isBuiltIn;
  }

  @override
  int get hashCode => Object.hash(id, text, description, isBuiltIn);
}
