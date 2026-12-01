import '../domain/drill.dart';

class DrillDto {
  const DrillDto(this.drill);
  final FamilyDrill drill;
  factory DrillDto.fromJson(Map<String, dynamic> json) {
    final roles = (json['roles'] as List<dynamic>? ?? const []).map((raw) {
      final value = raw as Map<String, dynamic>;
      return DrillRole(
        id: value['id'] as String,
        person: value['person'] as String,
        task: value['task'] as String,
        done: value['done'] as bool? ?? false,
      );
    }).toList();
    final rawResult = json['result'];
    final result = rawResult == null
        ? null
        : DrillResult(
            completedAt: DateTime.parse(
              (rawResult as Map<String, dynamic>)['completedAt'] as String,
            ),
            durationSeconds: (rawResult['durationSeconds'] as num).toInt(),
            worked: rawResult['worked'] as String? ?? '',
            improve: rawResult['improve'] as String,
          );
    return DrillDto(
      FamilyDrill(
        id: json['id'] as String,
        title: json['title'] as String,
        hazard: json['hazard'] as String,
        meetingPoint: json['meetingPoint'] as String,
        route: json['route'] as String,
        scheduledFor: DateTime.parse(json['scheduledFor'] as String),
        status: DrillStatus.values.byName(
          json['status'] as String? ?? 'planned',
        ),
        roles: roles,
        result: result,
      ).validated(),
    );
  }
  Map<String, dynamic> toJson() => {
    'id': drill.id,
    'title': drill.title,
    'hazard': drill.hazard,
    'meetingPoint': drill.meetingPoint,
    'route': drill.route,
    'scheduledFor': drill.scheduledFor.toIso8601String(),
    'status': drill.status.name,
    'roles': drill.roles
        .map(
          (role) => {
            'id': role.id,
            'person': role.person,
            'task': role.task,
            'done': role.done,
          },
        )
        .toList(),
    'result': drill.result == null
        ? null
        : {
            'completedAt': drill.result!.completedAt.toUtc().toIso8601String(),
            'durationSeconds': drill.result!.durationSeconds,
            'worked': drill.result!.worked,
            'improve': drill.result!.improve,
          },
  };
}
