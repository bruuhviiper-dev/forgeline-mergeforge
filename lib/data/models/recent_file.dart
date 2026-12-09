class RecentFile {
  final int? id;
  final String path;
  final String name;
  final int sizeBytes;
  final int pageCount;
  final String operation; // 'merge', 'split', 'reorder', 'remove'
  final DateTime createdAt;

  const RecentFile({
    this.id,
    required this.path,
    required this.name,
    required this.sizeBytes,
    required this.pageCount,
    required this.operation,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'path': path,
    'name': name,
    'size_bytes': sizeBytes,
    'page_count': pageCount,
    'operation': operation,
    'created_at': createdAt.toIso8601String(),
  };

  factory RecentFile.fromMap(Map<String, dynamic> m) => RecentFile(
    id: m['id'] as int?,
    path: m['path'] as String,
    name: m['name'] as String,
    sizeBytes: m['size_bytes'] as int,
    pageCount: m['page_count'] as int,
    operation: m['operation'] as String,
    createdAt: DateTime.parse(m['created_at'] as String),
  );

  String get sizeLabel {
    if (sizeBytes < 1024) return '${sizeBytes}B';
    if (sizeBytes < 1024 * 1024) return '${(sizeBytes / 1024).toStringAsFixed(1)}KB';
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)}MB';
  }
}
