// ── models.dart ──────────────────────────────────────────────────────────────
// One file for all models — mirrors the Supabase schema exactly.
// Each model has:
//   • fromMap()   – parse a Supabase row
//   • toMap()     – send data back to Supabase (INSERT / UPDATE)

// ── Profile (maps to public.profiles) ────────────────────────────────────────
class Profile {
  final String id; // uuid – matches auth.users
  final String? fullName;
  final String? role; // 'admin' | 'faculty' | 'student'
  final String? email;
  final String? department;
  final String? avatarUrl;

  const Profile({
    required this.id,
    this.fullName,
    this.role,
    this.email,
    this.department,
    this.avatarUrl,
  });

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
    id: m['id'] as String,
    fullName: m['full_name'] as String?,
    role: m['role'] as String?,
    email: m['email'] as String?,
    department: m['department'] as String?,
    avatarUrl: m['avatar_url'] as String?,
  );

  Map<String, dynamic> toMap() => {
    'full_name': fullName,
    'role': role,
    'email': email,
    'department': department,
    'avatar_url': avatarUrl,
  };
}

// ── Innovation (maps to public.innovations) ───────────────────────────────────
class Innovation {
  final int? innovationId;
  final String title;
  final String? description;
  final String? department;
  final String status; // 'draft' | 'pending' | 'approved' | 'rejected'
  final String? type; // 'Research' | 'Patent' | 'Grant' | 'Startup' | …
  final double fundingAmount;
  final String? submittedBy; // uuid → profiles.id
  final String? submitterName; // joined from profiles.full_name
  final String? submitterRole;
  final String? reviewNote;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Innovation({
    this.innovationId,
    required this.title,
    this.description,
    this.department,
    this.status = 'draft',
    this.type,
    this.fundingAmount = 0,
    this.submittedBy,
    this.submitterName,
    this.submitterRole,
    this.reviewNote,
    this.createdAt,
    this.updatedAt,
  });

  factory Innovation.fromMap(Map<String, dynamic> m) => Innovation(
    innovationId: m['innovation_id'] as int?,
    title: m['title'] as String,
    description: m['description'] as String?,
    department: m['department'] as String?,
    status: (m['status'] as String?) ?? 'draft',
    type: m['type'] as String?,
    fundingAmount: double.tryParse(m['funding_amount']?.toString() ?? '0') ?? 0,
    submittedBy: m['submitted_by'] as String?,
    // Read from joined profiles first, fallback to stored submitter_name column
    submitterName:
        (m['profiles'] as Map<String, dynamic>?)?['full_name'] as String? ??
        m['submitter_name'] as String?,
    submitterRole:
        (m['profiles'] as Map<String, dynamic>?)?['role']
            as String?, // ADD THIS LINE
    reviewNote: m['review_note'] as String?,
    createdAt: m['created_at'] != null
        ? DateTime.parse(m['created_at'] as String)
        : null,
    updatedAt: m['updated_at'] != null
        ? DateTime.parse(m['updated_at'] as String)
        : null,
  );

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'department': department,
    'status': status,
    'type': type,
    'funding_amount': fundingAmount,
    'submitted_by': submittedBy,
    'submitter_name':
        submitterName, // FIX 1: persist name so it survives user deletion
    'review_note': reviewNote,
    'created_by':
        0, // legacy int column — keep as 0, real author tracked via submitted_by uuid
  };
}

// ── Report (maps to public.reports) ──────────────────────────────────────────
class Report {
  final int? reportId;
  final String? name;
  final String? reportType;
  final String? fileUrl;
  final String? dateRange;
  final String format;
  final String status;
  final Map<String, dynamic> metrics;
  final String? scopeRole;
  final String? generatedByUuid;
  final DateTime? createdAt;

  const Report({
    this.reportId,
    this.name,
    this.reportType,
    this.fileUrl,
    this.dateRange,
    this.format = 'PDF',
    this.status = 'Processing',
    this.metrics = const {},
    this.scopeRole,
    this.generatedByUuid,
    this.createdAt,
  });

  factory Report.fromMap(Map<String, dynamic> m) => Report(
    reportId: m['report_id'] as int?,
    name: m['name'] as String?,
    reportType: m['report_type'] as String?,
    fileUrl: m['file_url'] as String?,
    dateRange: m['date_range'] as String?,
    format: (m['format'] as String?) ?? 'PDF',
    status: (m['status'] as String?) ?? 'Processing',
    metrics: (m['metrics'] as Map<String, dynamic>?) ?? {},
    scopeRole: m['scope_role'] as String?,
    generatedByUuid: m['generated_by_uuid'] as String?,
    createdAt: m['created_at'] != null
        ? DateTime.parse(m['created_at'] as String)
        : null,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'report_type': reportType,
    'date_range': dateRange,
    'format': format,
    'status': status,
    'metrics': metrics,
    'scope_role': scopeRole,
    'generated_by_uuid': generatedByUuid,
    'generated_by': 0, // legacy int column
  };
}

// ── Certificate (maps to public.certificates) ─────────────────────────────────
class Certificate {
  final String? id;
  final String? recipientId; // uuid
  final String awardType;
  final String? issuedBy; // uuid
  final String? fileUrl;
  final DateTime? createdAt;

  const Certificate({
    this.id,
    this.recipientId,
    required this.awardType,
    this.issuedBy,
    this.fileUrl,
    this.createdAt,
  });

  factory Certificate.fromMap(Map<String, dynamic> m) => Certificate(
    id: m['id'] as String?,
    recipientId: m['recipient_id'] as String?,
    awardType: m['award_type'] as String,
    issuedBy: m['issued_by'] as String?,
    fileUrl: m['file_url'] as String?,
    createdAt: m['created_at'] != null
        ? DateTime.parse(m['created_at'] as String)
        : null,
  );

  Map<String, dynamic> toMap() => {
    'recipient_id': recipientId,
    'award_type': awardType,
    'issued_by': issuedBy,
    'file_url': fileUrl,
  };
}

// ── UserPreferences (maps to public.user_preferences) ─────────────────────────
class UserPreferences {
  final String userId;
  final bool darkMode;
  final bool pushNotifications;
  final bool emailDigest;
  final bool systemAlerts;
  final String language;

  const UserPreferences({
    required this.userId,
    this.darkMode = false,
    this.pushNotifications = true,
    this.emailDigest = false,
    this.systemAlerts = true,
    this.language = 'English (US)',
  });

  factory UserPreferences.fromMap(Map<String, dynamic> m) => UserPreferences(
    userId: m['user_id'] as String,
    darkMode: (m['dark_mode'] as bool?) ?? false,
    pushNotifications: (m['push_notifications'] as bool?) ?? true,
    emailDigest: (m['email_digest'] as bool?) ?? false,
    systemAlerts: (m['system_alerts'] as bool?) ?? true,
    language: (m['language'] as String?) ?? 'English (US)',
  );

  Map<String, dynamic> toMap() => {
    'user_id': userId,
    'dark_mode': darkMode,
    'push_notifications': pushNotifications,
    'email_digest': emailDigest,
    'system_alerts': systemAlerts,
    'language': language,
  };
}

// ── LeaderboardEntry (maps to public.leaderboard) ─────────────────────────────
class LeaderboardEntry {
  final int? leaderboardId;
  final String? userUuid;
  final double totalPoints;
  final int? rank;
  // Joined from profiles
  final String? fullName;
  final String? department;
  final String? role;

  const LeaderboardEntry({
    this.leaderboardId,
    this.userUuid,
    this.totalPoints = 0,
    this.rank,
    this.fullName,
    this.department,
    this.role,
  });

  factory LeaderboardEntry.fromMap(Map<String, dynamic> m) => LeaderboardEntry(
    leaderboardId: m['leaderboard_id'] as int?,
    userUuid: m['user_uuid'] as String?,
    totalPoints: double.tryParse(m['total_points']?.toString() ?? '0') ?? 0,
    rank: m['rank'] as int?,
    // joined via ?select=*,profiles(full_name,department,role)
    fullName: (m['profiles'] as Map<String, dynamic>?)?['full_name'] as String?,
    department:
        (m['profiles'] as Map<String, dynamic>?)?['department'] as String?,
    role: (m['profiles'] as Map<String, dynamic>?)?['role'] as String?,
  );
}

// ── Indicator (maps to public.indicators) ────────────────────────────────────
class Indicator {
  final int? indicatorId;
  final String name;
  final String? description;
  final double weight;
  final String category;
  final bool isActive;

  const Indicator({
    this.indicatorId,
    required this.name,
    this.description,
    this.weight = 1.0,
    this.category = 'RESEARCH',
    this.isActive = true,
  });

  factory Indicator.fromMap(Map<String, dynamic> m) => Indicator(
    indicatorId: m['indicator_id'] as int?,
    name: m['name'] as String,
    description: m['description'] as String?,
    weight: double.tryParse(m['weight']?.toString() ?? '1') ?? 1.0,
    category: (m['category'] as String?) ?? 'RESEARCH',
    isActive: (m['is_active'] as bool?) ?? true,
  );

  Map<String, dynamic> toMap() => {
    'name': name,
    'description': description,
    'weight': weight,
    'category': category,
    'is_active': isActive,
  };
}

// ── Notification (maps to public.notifications) ───────────────────────────────
class AppNotification {
  final String? id;
  final String? userId;
  final String title;
  final String body;
  final bool isRead;
  final DateTime? createdAt;

  const AppNotification({
    this.id,
    this.userId,
    required this.title,
    required this.body,
    this.isRead = false,
    this.createdAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> m) => AppNotification(
    id: m['id'] as String?,
    userId: m['user_id'] as String?,
    title: m['title'] as String,
    body: m['body'] as String,
    isRead: (m['is_read'] as bool?) ?? false,
    createdAt: m['created_at'] != null
        ? DateTime.parse(m['created_at'] as String)
        : null,
  );
}
