class Lead {
  final int id;
  final int? propertyId;
  final int? agentId;
  final String name;
  final String? email;
  final String? phone;
  final String? message;
  final String source;
  final String status;
  final String? propertyTitle;
  final String? createdAt;

  Lead({
    required this.id,
    this.propertyId,
    this.agentId,
    required this.name,
    this.email,
    this.phone,
    this.message,
    this.source = 'mobile_app',
    this.status = 'new',
    this.propertyTitle,
    this.createdAt,
  });

  factory Lead.fromJson(Map<String, dynamic> json) {
    return Lead(
      id: json['id'] ?? 0,
      propertyId: json['property_id'],
      agentId: json['agent_id'],
      name: json['name'] ?? '',
      email: json['email'],
      phone: json['phone'],
      message: json['message'],
      source: json['source'] ?? 'mobile_app',
      status: json['status'] ?? 'new',
      propertyTitle: json['property_title'],
      createdAt: json['created_at'],
    );
  }

  String get statusLabel {
    final labels = {
      'new': 'Nuevo',
      'contacted': 'Contactado',
      'visiting': 'Visita',
      'negotiating': 'Negociando',
      'closed': 'Cerrado',
      'lost': 'Perdido',
    };
    return labels[status] ?? status;
  }
}
