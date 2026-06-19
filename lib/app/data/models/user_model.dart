List<String> _strList(dynamic v) =>
    v is List ? v.map((e) => e.toString()).toList() : const [];

/// Authenticated user profile, returned by `/api/auth/login/` (embedded under
/// `user`) and by `/api/users/me/`. Mirrors the backend `UserSerializer`.
class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final String? avatar;
  final String role;
  final String roleDisplay;
  final String? company;
  final String? companyName;
  final String? shop;
  final bool isActive;
  final bool isSuperAdmin;
  final List<String>? menuPermissions; // per-user override; null = role defaults
  final List<String> effectivePermissions; // resolved menu keys this user has
  final String? createdAt;

  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    this.avatar,
    required this.role,
    required this.roleDisplay,
    this.company,
    this.companyName,
    this.shop,
    this.isActive = true,
    this.isSuperAdmin = false,
    this.menuPermissions,
    this.effectivePermissions = const [],
    this.createdAt,
  });

  /// True if this user can see the menu/feature identified by [key].
  bool can(String key) => isSuperAdmin || effectivePermissions.contains(key);

  /// First name only — handy for greetings like "Hello, {name}".
  String get firstName =>
      fullName.trim().isEmpty ? email : fullName.trim().split(' ').first;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id']?.toString() ?? '',
        email: json['email'] as String? ?? '',
        fullName: json['full_name'] as String? ?? '',
        phone: json['phone'] as String?,
        avatar: json['avatar'] as String?,
        role: json['role'] as String? ?? '',
        roleDisplay: json['role_display'] as String? ?? '',
        company: json['company']?.toString(),
        companyName: json['company_name'] as String?,
        shop: json['shop']?.toString(),
        isActive: json['is_active'] as bool? ?? true,
        isSuperAdmin: json['is_super_admin'] as bool? ?? false,
        menuPermissions: json['menu_permissions'] == null
            ? null
            : _strList(json['menu_permissions']),
        effectivePermissions: _strList(json['effective_permissions']),
        createdAt: json['created_at'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
        'phone': phone,
        'avatar': avatar,
        'role': role,
        'role_display': roleDisplay,
        'company': company,
        'company_name': companyName,
        'shop': shop,
        'is_active': isActive,
        'is_super_admin': isSuperAdmin,
        'menu_permissions': menuPermissions,
        'effective_permissions': effectivePermissions,
        'created_at': createdAt,
      };
}
