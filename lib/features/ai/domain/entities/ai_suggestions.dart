class AiPollSuggestion {
  final String title;
  final String description;
  final List<String> options;

  const AiPollSuggestion({
    required this.title,
    required this.description,
    required this.options,
  });

  factory AiPollSuggestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'] as List<dynamic>? ?? const [];
    return AiPollSuggestion(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      options: rawOptions.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList(),
    );
  }
}

class AiPetitionSuggestion {
  final String title;
  final String description;

  const AiPetitionSuggestion({
    required this.title,
    required this.description,
  });

  factory AiPetitionSuggestion.fromJson(Map<String, dynamic> json) {
    return AiPetitionSuggestion(
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
    );
  }
}

class AiImprovedTextSuggestion {
  final String text;
  final String original;

  const AiImprovedTextSuggestion({
    required this.text,
    required this.original,
  });

  factory AiImprovedTextSuggestion.fromJson(Map<String, dynamic> json) {
    return AiImprovedTextSuggestion(
      text: json['text'] as String? ?? '',
      original: json['original'] as String? ?? '',
    );
  }
}
