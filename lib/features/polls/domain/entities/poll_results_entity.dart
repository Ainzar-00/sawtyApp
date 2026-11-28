class PollResultOptionEntity {
  final String optionId;
  final String text;
  final int votes;
  final double percentage; // 0.0 - 100.0

  const PollResultOptionEntity({
    required this.optionId,
    required this.text,
    required this.votes,
    required this.percentage,
  });

  factory PollResultOptionEntity.fromJson(
    Map<String, dynamic> json, {
    int totalVotes = 0,
  }) {
    final votes = json['votes'] as int? ?? 0;
    final pct = totalVotes > 0 ? (votes / totalVotes) * 100.0 : 0.0;

    return PollResultOptionEntity(
      optionId: json['optionId'] as String? ?? json['_id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      votes: votes,
      percentage: pct,
    );
  }
}

class PollResultsEntity {
  final String pollId;
  final int totalVotes;
  final List<PollResultOptionEntity> options;

  const PollResultsEntity({
    required this.pollId,
    required this.totalVotes,
    required this.options,
  });

  factory PollResultsEntity.fromJson(Map<String, dynamic> json) {
    final pollId = json['pollId'] as String? ?? json['_id'] as String? ?? '';
    final rawOptions = json['options'] as List<dynamic>? ?? [];
    final totalVotes = json['totalVotes'] as int? ??
        rawOptions.fold<int>(
          0,
          (sum, opt) => sum + ((opt as Map<String, dynamic>)['votes'] as int? ?? 0),
        );

    final parsedOptions = rawOptions.map((opt) {
      final map = opt as Map<String, dynamic>;
      return PollResultOptionEntity.fromJson(map, totalVotes: totalVotes);
    }).toList();

    return PollResultsEntity(
      pollId: pollId,
      totalVotes: totalVotes,
      options: parsedOptions,
    );
  }
}
