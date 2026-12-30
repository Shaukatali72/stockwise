class WorkspaceRecord {
  const WorkspaceRecord({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.status,
    required this.value,
    required this.detail,
    required this.revision,
  });
  factory WorkspaceRecord.fromJson(Map<String, dynamic> json) =>
      WorkspaceRecord(
        id: json['id'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        status: json['status'] as String,
        value: json['value'] as int,
        detail: json['detail'] as String,
        revision: (json['revision'] as int?) ?? 0,
      );
  final String id, title, subtitle, status, detail;
  final int value, revision;
  WorkspaceRecord update({required String status, required int value}) =>
      WorkspaceRecord(
        id: id,
        title: title,
        subtitle: subtitle,
        status: status,
        value: value,
        detail: detail,
        revision: revision + 1,
      );
}
