enum DrillStatus { planned, completed }

class DrillRole {
  const DrillRole({
    required this.id,
    required this.person,
    required this.task,
    this.done = false,
  });
  final String id;
  final String person;
  final String task;
  final bool done;
  DrillRole validated() {
    if (id.trim().isEmpty ||
        person.trim().isEmpty ||
        task.trim().isEmpty ||
        person.length > 60 ||
        task.length > 100) {
      throw const FormatException('Rol inválido');
    }
    return this;
  }

  DrillRole copyWith({bool? done}) =>
      DrillRole(id: id, person: person, task: task, done: done ?? this.done);
}

class DrillResult {
  const DrillResult({
    required this.completedAt,
    required this.durationSeconds,
    required this.worked,
    required this.improve,
  });
  final DateTime completedAt;
  final int durationSeconds;
  final String worked;
  final String improve;
  DrillResult validated() {
    if (durationSeconds < 1 ||
        durationSeconds > 86400 ||
        improve.trim().isEmpty ||
        improve.length > 240 ||
        worked.length > 240) {
      throw const FormatException('Resultado inválido');
    }
    return this;
  }
}

class FamilyDrill {
  const FamilyDrill({
    required this.id,
    required this.title,
    required this.hazard,
    required this.meetingPoint,
    required this.route,
    required this.scheduledFor,
    this.status = DrillStatus.planned,
    this.roles = const [],
    this.result,
  });
  final String id;
  final String title;
  final String hazard;
  final String meetingPoint;
  final String route;
  final DateTime scheduledFor;
  final DrillStatus status;
  final List<DrillRole> roles;
  final DrillResult? result;
  FamilyDrill validated() {
    if (id.trim().isEmpty ||
        title.trim().isEmpty ||
        hazard.trim().isEmpty ||
        meetingPoint.trim().isEmpty ||
        route.trim().isEmpty ||
        title.length > 80) {
      throw const FormatException('Simulacro inválido');
    }
    for (final role in roles) {
      role.validated();
    }
    if (roles.map((role) => role.id).toSet().length != roles.length) {
      throw const FormatException('Roles duplicados');
    }
    if ((status == DrillStatus.completed) != (result != null)) {
      throw const FormatException('Estado y resultado no coinciden');
    }
    result?.validated();
    return this;
  }

  FamilyDrill upsertRole(DrillRole role) {
    role.validated();
    final next = [...roles];
    final index = next.indexWhere((value) => value.id == role.id);
    if (index < 0) {
      next.add(role);
    } else {
      next[index] = role;
    }
    return copyWith(roles: next).validated();
  }

  FamilyDrill toggleRole(String id) {
    if (!roles.any((role) => role.id == id)) {
      throw StateError('El rol ya no existe');
    }
    return copyWith(
      roles: roles
          .map((role) => role.id == id ? role.copyWith(done: !role.done) : role)
          .toList(),
    ).validated();
  }

  FamilyDrill complete(DrillResult value) {
    if (status == DrillStatus.completed) {
      throw StateError('El simulacro ya fue cerrado');
    }
    return copyWith(
      status: DrillStatus.completed,
      result: value.validated(),
    ).validated();
  }

  FamilyDrill copyWith({
    String? title,
    String? hazard,
    String? meetingPoint,
    String? route,
    DateTime? scheduledFor,
    DrillStatus? status,
    List<DrillRole>? roles,
    DrillResult? result,
  }) => FamilyDrill(
    id: id,
    title: title ?? this.title,
    hazard: hazard ?? this.hazard,
    meetingPoint: meetingPoint ?? this.meetingPoint,
    route: route ?? this.route,
    scheduledFor: scheduledFor ?? this.scheduledFor,
    status: status ?? this.status,
    roles: roles ?? this.roles,
    result: result ?? this.result,
  );
}

abstract interface class DrillRepository {
  Future<List<FamilyDrill>> getAll();
  Future<FamilyDrill> save(FamilyDrill drill);
  Future<void> remove(String id);
}
