class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final String? avatar;
  final String role;
  final int? tenantId;
  final String? cinNumber;
  final bool identityVerified;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.avatar,
    required this.role,
    this.tenantId,
    this.cinNumber,
    this.identityVerified = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      avatar: json['avatar'],
      role: json['role'] ?? 'client',
      tenantId: json['tenant_id'],
      cinNumber: json['cin_number'],
      identityVerified: json['identity_verified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'phone': phone,
    'avatar': avatar,
    'role': role,
    'tenant_id': tenantId,
    'cin_number': cinNumber,
    'identity_verified': identityVerified,
  };

  bool get isAgency => role == 'agency_admin';
  bool get isAgent => role == 'agent';
  bool get isSuperAdmin => role == 'super_admin';
}
