// lib/models/user_model.dart

// ─── Module definitions ────────────────────────────────────────────────────
//
// RULES:
// 1. Key must exactly match what dashboard_screen.dart checks with _can()
// 2. Only list modules that have a real working screen
// 3. Adding a new entry here automatically shows it in the admin user form
//    so admin can grant access to existing users without any code change

const List<Map<String, String>> kModuleDefinitions = [
  // ── Working screens ──────────────────────────────────────────────────────
  {
    'key': 'electricity',
    'levels': 'view,add,update,approve',
    'label': 'Electricity Meter Reading',
    'description': 'Submit and view daily electricity meter readings',
    'route': '/electricity',
    'icon': 'electric_bolt',
  },
  {
    'key': 'tractor',
    'levels': 'view,add,update,approve',
    'label': 'Factory Tractor Hours Reading',
    'description': 'Submit daily tractor meter readings and hours',
    'route': '/tractor',
    'icon': 'agriculture',
  },
  {
    'key': 'labour',
    'levels': 'view,add,update,delete',
    'label': 'Labour Management',
    'description': 'Add, edit and view labour attendance records',
    'route': '/labour',
    'icon': 'people',
  },
  {
    'key': 'factory',
    'levels': 'view,add,delete,approve',
    'label': 'Factory Run Hours',
    'description': 'Log machine start/stop times and downtime',
    'route': '/factory',
    'icon': 'factory',
  },
  {
    'key': 'farm_attendance',
    'levels': 'view,add,update,delete,approve,correct,reopen',
    'label': 'Farm Attendance',
    'description': 'Record daily attendance and wages for farm field workers',
    'route': '/farm-attendance',
    'icon': 'payments',
  },
  {
    'key': 'farm_masters',
    'levels': 'view,add,update,delete',
    'label': 'Farm Masters',
    'description':
        'Manage the farm and farm-worker master lists, and precision agriculture (boundary drawing, satellite/soil analysis) - separate from marking daily attendance. "view" = read-only, "add"/"update" = can also draw/edit boundaries and refresh analysis',
    'route': '/farm-masters',
    'icon': 'agriculture',
  },
  {
    'key': 'farm_tractor',
    'levels': 'view,add,update,delete',
    'label': 'Farm Tractor',
    'description':
        'Assign tractor field work and log hours, diesel and billing',
    'route': '/farm-tractor',
    'icon': 'agriculture',
  },
  {
    'key': 'agri',
    'levels': 'view,add,update,delete,reopen',
    'label': 'Crop Planning',
    'description':
        'Manage crop masters, orchard blocks and agronomy schedule templates',
    'route': '/agri',
    'icon': 'eco',
  },
  {
    'key': 'raw_material',
    'levels': 'view',
    'label': 'Raw Material & Supplier Dues',
    'description':
        'Raw material received and the amount owed to each supplier, with the supplier ledger (read from Tally)',
    'route': '/raw-material',
    'icon': 'scale',
  },
  {
    'key': 'inventory',
    'levels': 'view,add,update,delete',
    'label': 'Inventory',
    'description':
        'Spares and consumables with stock and wear-out alerts. Add = new items and stock in; Edit = use, fit / change a part, stock count; Delete = remove items and entries',
    'route': '/inventory',
    'icon': 'factory',
    'sensitive': 'true',
  },
  {
    'key': 'mandi_prices',
    'levels': 'view,add,update,delete',
    'label': 'Mandi Prices',
    'description':
        'Daily APMC prices for our crops, trends and the best time to sell. Add/update = manage tracked commodities, markets and MSP',
    'route': '/mandi-prices',
    'icon': 'show_chart',
  },
  {
    'key': 'machine',
    'levels': 'view,add,update,approve',
    'label': 'Machine Hours Reading',
    'description': 'Submit daily machine meter readings',
    'route': '/machine',
    'icon': 'precision_manufacturing',
  },
  {
    'key': 'machine_pf',
    'levels': 'view,add,update,approve',
    'label': 'Power Factor Reading',
    'description': 'Submit daily Power Factor (PF) meter readings',
    'route': '/machine-pf',
    'icon': 'bolt',
  },
  {
    'key': 'outward_register',
    'levels': 'view,add,update,approve',
    'label': 'Outward Sales Register',
    'description': 'Log truck dispatches: weighment, bhada, invoice & agent',
    'route': '/outward-register',
    'icon': 'local_shipping',
  },
  {
    'key': 'destinations',
    'levels': 'view,add,update,delete',
    'label': 'Destinations',
    'description':
        'Master list of dispatch destinations - kept separate from Outward Register so adding new ones needs a specifically-authorized person',
    'route': '/destinations',
    'icon': 'place',
  },
  {
    'key': 'parties',
    'levels': 'view,add,update,delete',
    'label': 'Parties',
    'description':
        'Master list of dispatch buyers - kept separate from Outward Register so adding new ones needs a specifically-authorized person',
    'route': '/parties',
    'icon': 'groups',
  },
  {
    'key': 'machine_maintenance',
    'levels': 'view,add,update,approve',
    'label': 'Machine Maintenance',
    'description': 'Machine maintenance schedule, alerts & history',
    'route': '/machine-maintenance',
    'icon': 'precision_manufacturing',
  },
  {
    'key': 'tractor_maintenance',
    'levels': 'view,add,update,approve',
    'label': 'Tractor Maintenance',
    'description': 'Maintenance schedule, alerts & history',
    'route': '/tractor-maintenance',
    'icon': 'build_circle',
  },
  // ── Planned screens (visible to admin, grantable in advance) ─────────────
  {
    'key': 'daily_report',
    'levels': 'view',
    'label': 'Daily Reports',
    'description': 'Submit and review daily field activity logs',
    'route': '/reports',
    'icon': 'assignment',
  },
  {
    'key': 'reports_analytics',
    'levels': 'view',
    'label': 'Reports & Analytics',
    'description': 'View charts, summaries, and data exports',
    'route': '/analytics',
    'icon': 'bar_chart',
  },
  {
    'key': 'payroll',
    'levels': 'view',
    'label': 'Payroll',
    'description': 'Manage worker wages and deductions',
    'route': '/payroll',
    'icon': 'payments',
  },
  // ── Administrative modules ─────────────────────────────────────────────
  {
    'key': 'transport',
    'levels': 'view,add,update,delete',
    'label': 'Transport Directory',
    'description': 'View and manage the transporter contact directory',
    'route': '/transport',
    'icon': 'local_shipping',
  },
  {
    'key': 'passwords',
    'levels': 'view',
    'label': 'Password Manager',
    'description':
        'Access the secure credential store (OTP required for non-admins)',
    'route': '/passwords',
    'icon': 'vpn_key',
  },
  // ── Accounts (Nov 2026): screens that read from / write to TallyPrime ──────
  // Nothing is ticked by default and only an admin can grant them. 'sensitive'
  // keeps "View everything" in the user form from ticking them. Daily expenses
  // and Pay suppliers have phone screens; the other four are web only for now
  // (the tick still applies to the same user on the web).
  {
    'key': 'daily_expenses',
    'levels': 'view,add,delete',
    'label': 'Daily Expenses',
    'description':
        'One Journal voucher per day in Tally: view the day, add expenses (typed or by voice), delete an entry',
    'route': '/daily-expenses',
    'icon': 'receipt_long',
    'sensitive': 'true',
  },
  {
    'key': 'bank_recon',
    'levels': 'view,add,delete',
    'label': 'Bank Statement Check',
    'description':
        'Compare bank statements with Tally (web only). Add = upload, run the check and add missing entries to Tally; Delete = delete a saved report',
    'route': '/bank-reconciliation',
    'icon': 'account_balance',
    'sensitive': 'true',
  },
  {
    'key': 'farm_books',
    'levels': 'view',
    'label': 'Farm Books',
    'description':
        'Cost and profit per farm and crop, read from the farm Tally company (web only; view only, set-up stays with admins)',
    'route': '/farm-books',
    'icon': 'agriculture',
    'sensitive': 'true',
  },
  {
    'key': 'factory_books',
    'levels': 'view',
    'label': 'Factory Books',
    'description':
        'Profit, cost per tonne and money owed for the pellet factory, read from Tally (web only; view only, set-up stays with admins)',
    'route': '/factory-books',
    'icon': 'factory',
    'sensitive': 'true',
  },
  {
    'key': 'purchase_bills',
    'levels': 'view,add',
    'label': 'Purchase Bills',
    'description':
        'Photo of a supplier bill to a Purchase voucher in Tally (web only). Add = read a bill and post it',
    'route': '/purchase-bills',
    'icon': 'receipt',
    'sensitive': 'true',
  },
  {
    'key': 'supplier_payments',
    'levels': 'view,add,update',
    'label': 'Pay Suppliers',
    'description':
        'Enter supplier payments (typed or by voice) and post them to Tally. Add = enter a payment; Edit = retry or cancel one waiting for Tally',
    'route': '/pay-suppliers',
    'icon': 'currency_rupee',
    'sensitive': 'true',
  },
];

// ─── Section-scoped modules ──────────────────────────────────────────────
//
// Some modules have distinct sections/stages that need independently
// grantable access (confirmed directly, using dispatch and farm
// attendance as the named examples). Which levels can be granted per
// section is listed in kSectionLevels below (update + approve for the
// outward register; add + update + approve for farm attendance).
//
// A scoped grant is a permission entry like:
//   {module: 'outward_register', scope: 'bhada', level: 'update'}
//   {module: 'outward_register', scope: 'bhada', level: 'approve'}
// which restricts to ONLY that section. An unscoped module-level grant
// (no 'scope' field) continues to cover every section — scoping is an
// additional restriction someone opts into, never an automatic new
// limit on existing whole-module grants.
const kSectionedModules = <String, List<Map<String, String>>>{
  'outward_register': [
    {'key': 'bhada', 'label': 'Bhada'},
    {'key': 'halting', 'label': 'Halting'},
    {'key': 'invoice', 'label': 'Invoice'},
    {'key': 'agent', 'label': 'Agent'},
    {'key': 'weighment', 'label': 'Weighment'},
    {'key': 'deduction', 'label': 'Deduction'},
  ],
  'farm_attendance': [
    {'key': 'attendance', 'label': 'Stage A: Attendance Marking'},
    {'key': 'allocation', 'label': 'Stage B: Work Allocation'},
  ],
};

// Levels that can be granted for a single section ("only these parts").
// An unscoped grant of the same level covers every section. Mirrors
// SECTION_LEVELS in the website's api/moduleDefinitions.js.
const Map<String, List<String>> kSectionLevels = {
  'outward_register': ['update', 'approve'],
  'farm_attendance': ['add', 'update', 'approve'],
};

// ─── Per-module supported levels ────────────────────────────────────────
//
// Not every module supports every mutation level - confirmed directly
// against each module's actual backend routes (e.g. electricity has no
// delete route at all; readings get corrected via update, not removed,
// for audit-trail reasons). Returns the set of levels this module's
// screens/backend actually have wired up, so the user form only shows
// chips that would do something if granted. Always includes 'view'
// even if the 'levels' field is missing or malformed.
Set<String> moduleSupportedLevels(String moduleKey) {
  final def = kModuleDefinitions.firstWhere(
    (m) => m['key'] == moduleKey,
    orElse: () => const {},
  );
  final raw = def['levels'];
  if (raw == null || raw.isEmpty) return {'view'};
  return raw.split(',').map((s) => s.trim()).toSet();
}

// ─── Sector categorization ──────────────────────────────────────────────
//
// Agreed design: every module belongs to exactly one business sector,
// except a small cross-cutting set (passwords, plus admin/settings
// screens that aren't module-gated at all — Manage Users, Language,
// Logout) that stays visible regardless of which sector is selected.
//
// 'passwords' deliberately appears in NEITHER list below — it's the
// one module-gated screen that's cross-cutting, so it's excluded from
// both sector checks and always shown on its own.
const List<String> kFactoryModuleKeys = [
  'electricity',
  'tractor',
  'labour',
  'factory',
  'machine',
  'machine_pf',
  'outward_register',
  'daily_report',
  'raw_material',
  'reports_analytics',
  'payroll',
  'transport',
  'machine_maintenance',
  'tractor_maintenance',
];

const List<String> kAgricultureModuleKeys = [
  'farm_attendance',
  'farm_masters',
  'farm_tractor',
  'agri',
  'mandi_prices',
];

// ─── AppUser ───────────────────────────────────────────────────────────────

// ─── Permission entries ──────────────────────────────────────────────────
//
// Mirrors the backend's exact format (see src/middleware/auth.js) —
// historically a flat list of module-key strings ("has access", no
// view/edit distinction — master-data editing was ALWAYS admin-only
// everywhere). Now a list of {module, level} objects, level =
// 'view'|'edit'. An old-format string entry reads as level='view' —
// deliberate, so no existing grant silently gains edit rights just
// because this code shipped.
//
// parsePermissions() is the ONE safe way to read a raw permissions
// list from JSON — a naive `List<String>.from(json['permissions'])`
// THROWS the instant any entry is a {module,level} object rather than
// a plain string. Every call site that used to do that cast directly
// (api_service.dart, dashboard_screen.dart) needs to go through this
// instead.
class PermissionEntry {
  final String module;
  final String
      level; // 'view' | 'add' | 'update' | 'delete' | 'approve' | 'correct' | 'reopen' | (legacy) 'edit'
  // Optional - restricts this grant to one section/stage of the module
  // (e.g. 'bhada' for outward_register). Null means "applies to every
  // section" - see kSectionedModules for which modules have sections.
  final String? scope;
  const PermissionEntry(this.module, this.level, [this.scope]);

  Map<String, String> toJson() =>
      {'module': module, 'level': level, if (scope != null) 'scope': scope!};
}

List<PermissionEntry> parsePermissions(dynamic raw) {
  if (raw is! List) return [];
  return raw
      .map<PermissionEntry?>((p) {
        if (p is String) return PermissionEntry(p, 'view');
        if (p is Map)
          return PermissionEntry('${p['module']}', '${p['level'] ?? 'view'}',
              p['scope'] as String?);
        return null;
      })
      .whereType<PermissionEntry>()
      .toList();
}

bool hasModuleAccess(List<PermissionEntry> perms, String moduleKey) =>
    perms.any((p) => p.module == moduleKey);

// True if the user holds ANY mutation-level access to this module -
// the old combined 'edit' level, or any of the three new granular
// levels (add/update/delete). Matches the backend's _hasEditAccess
// exactly, so a screen still using this broad check (not yet migrated
// to the specific hasAddAccess/hasUpdateAccess/hasDeleteAccess below)
// behaves consistently with what the backend will actually allow.
bool hasEditAccess(List<PermissionEntry> perms, String moduleKey) =>
    perms.any((p) =>
        p.module == moduleKey &&
        ['edit', 'add', 'update', 'delete'].contains(p.level));

bool hasAddAccess(List<PermissionEntry> perms, String moduleKey) => perms.any(
    (p) => p.module == moduleKey && (p.level == 'add' || p.level == 'edit'));

bool hasUpdateAccess(List<PermissionEntry> perms, String moduleKey) =>
    perms.any((p) =>
        p.module == moduleKey && (p.level == 'update' || p.level == 'edit'));

bool hasDeleteAccess(List<PermissionEntry> perms, String moduleKey) =>
    perms.any((p) =>
        p.module == moduleKey && (p.level == 'delete' || p.level == 'edit'));

// 'approve' is deliberately its own, narrower privilege - NOT folded
// into hasEditAccess above, matching the backend's _hasApproveAccess
// exactly. Someone granted only approval rights (to sign off on
// submitted daily entries) shouldn't thereby count as able to edit
// regular records too. Legacy 'edit' still grants it, same as add/
// update/delete, since 'edit' has always meant "full access" from
// before this granular system existed.
bool hasApproveAccess(List<PermissionEntry> perms, String moduleKey) =>
    perms.any((p) =>
        p.module == moduleKey && (p.level == 'approve' || p.level == 'edit'));

// 'reopen' (Oct 2026): reopen a closed day / allocation, backfill a past
// day, cancel or restore a crop cycle, link unassigned work. Was
// admin-only. Legacy 'edit' covers it, like every other level.
bool hasReopenAccess(List<PermissionEntry> perms, String moduleKey) =>
    perms.any((p) =>
        p.module == moduleKey && (p.level == 'reopen' || p.level == 'edit'));

// 'correct' (Oct 2026): change an approved attendance day (half day, left early,
// remove / add workers, change work) - the changes go back to the approver.
// Reopen implies it. Legacy 'edit' covers it too.
bool hasCorrectAccess(List<PermissionEntry> perms, String moduleKey) =>
    perms.any((p) =>
        p.module == moduleKey &&
        (p.level == 'correct' || p.level == 'reopen' || p.level == 'edit'));

// Section-aware check: an unscoped grant covers every section, a scoped
// one only its own. Matches the backend's _hasScopedLevel.
bool hasScopedLevel(List<PermissionEntry> perms, String moduleKey, String scope,
        String level) =>
    perms.any((p) =>
        p.module == moduleKey &&
        (p.level == level || p.level == 'edit') &&
        (p.scope == null || p.scope == scope));

class AppUser {
  final String? id;
  final String username;
  final String displayName;
  final bool isAdmin;
  final bool isActive;
  final List<PermissionEntry> permissions;

  const AppUser({
    this.id,
    required this.username,
    required this.displayName,
    this.isAdmin = false,
    this.isActive = true,
    required this.permissions,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id']?.toString(),
        username: json['username'] ?? '',
        displayName: json['display_name'] ?? json['name'] ?? '',
        isAdmin: json['is_admin'] == true || json['role'] == 'admin',
        isActive: json['is_active'] ?? true,
        permissions: parsePermissions(json['permissions']),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'username': username,
        'display_name': displayName,
        'is_admin': isAdmin,
        'is_active': isActive,
        'permissions':
            isAdmin ? [] : permissions.map((p) => p.toJson()).toList(),
      };

  List<Map<String, String>> get accessibleModules {
    if (isAdmin) return List.from(kModuleDefinitions);
    return kModuleDefinitions
        .where((m) => hasModuleAccess(permissions, m['key']!))
        .toList();
  }

  bool canAccess(String moduleKey) =>
      isAdmin || hasModuleAccess(permissions, moduleKey);

  bool canEdit(String moduleKey) =>
      isAdmin || hasEditAccess(permissions, moduleKey);

  bool canAdd(String moduleKey) =>
      isAdmin || hasAddAccess(permissions, moduleKey);

  bool canUpdate(String moduleKey) =>
      isAdmin || hasUpdateAccess(permissions, moduleKey);

  bool canDelete(String moduleKey) =>
      isAdmin || hasDeleteAccess(permissions, moduleKey);

  bool canApprove(String moduleKey) =>
      isAdmin || hasApproveAccess(permissions, moduleKey);

  bool canReopen(String moduleKey) =>
      isAdmin || hasReopenAccess(permissions, moduleKey);

  bool canCorrect(String moduleKey) =>
      isAdmin || hasCorrectAccess(permissions, moduleKey);

  AppUser copyWith({
    String? username,
    String? displayName,
    bool? isActive,
    List<PermissionEntry>? permissions,
  }) =>
      AppUser(
        id: id,
        username: username ?? this.username,
        displayName: displayName ?? this.displayName,
        isAdmin: isAdmin,
        isActive: isActive ?? this.isActive,
        permissions: permissions ?? this.permissions,
      );
}
