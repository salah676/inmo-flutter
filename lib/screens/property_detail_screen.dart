import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/property.dart';
import '../providers/auth_provider.dart';
import '../providers/property_provider.dart';
import '../services/lead_service.dart';

class PropertyDetailScreen extends StatefulWidget {
  final Property property;
  const PropertyDetailScreen({super.key, required this.property});
  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  int _currentImage = 0;
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _contact() async {
    if (_nameController.text.isEmpty) return;
    setState(() => _sending = true);
    try {
      final leadService = LeadService();
      await leadService.createLead(
        propertyId: widget.property.id,
        name: _nameController.text,
        phone: _phoneController.text,
        message: _messageController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mensaje enviado al agente'), backgroundColor: Colors.green),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
    setState(() => _sending = false);
  }

  Future<void> _openWhatsApp() async {
    final phone = widget.property.agentPhone ?? '';
    if (phone.isEmpty) return;
    final message = 'Hola, estoy interesado en ${widget.property.title}';
    final url = 'https://wa.me/$phone?text=${Uri.encodeComponent(message)}';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  Future<void> _openMaps() async {
    final lat = widget.property.latitude;
    final lng = widget.property.longitude;
    if (lat == null || lng == null) return;
    final url = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.property;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: _buildImageGallery(p),
            ),
            actions: [
              Consumer<PropertyProvider>(
                builder: (_, provider, __) => IconButton(
                  icon: Icon(
                    provider.favorites.any((f) => f.id == p.id) ? Icons.favorite : Icons.favorite_border,
                    color: Colors.red,
                  ),
                  onPressed: () => provider.toggleFavorite(p.id),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (p.verifiedListing)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(6)),
                          child: const Text('VERIFICADA', style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      if (p.isPremium) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(6)),
                          child: const Text('PREMIUM', style: TextStyle(fontSize: 10, color: Colors.black, fontWeight: FontWeight.w700)),
                        ),
                      ],
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(p.offerLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(p.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          p.locationAddress ?? p.locationCity ?? '',
                          style: const TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(p.priceFormatted, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF2563EB))),
                  const SizedBox(height: 20),
                  _buildInfoRow(p),
                  const SizedBox(height: 24),
                  _buildSectionTitle('Descripción'),
                  const SizedBox(height: 8),
                  Text(p.description, style: TextStyle(fontSize: 14, height: 1.6, color: Colors.grey.shade700)),
                  if (p.amenities.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('Comodidades'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8, runSpacing: 8,
                      children: p.amenities.map((a) => Chip(
                        label: Text(a, style: const TextStyle(fontSize: 12)),
                        backgroundColor: const Color(0xFF2563EB).withAlpha(26),
                        side: BorderSide.none,
                      )).toList(),
                    ),
                  ],
                  if (p.latitude != null && p.longitude != null) ...[
                    const SizedBox(height: 24),
                    _buildSectionTitle('Ubicación'),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _openMaps,
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey.withAlpha(51),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.map, size: 48, color: Color(0xFF2563EB)),
                              const SizedBox(height: 8),
                              const Text('Ver en Google Maps', style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  _buildSectionTitle('Contactar Agente'),
                  const SizedBox(height: 12),
                  TextField(controller: _nameController, decoration: _inputDec('Tu nombre')),
                  const SizedBox(height: 8),
                  TextField(controller: _phoneController, decoration: _inputDec('Teléfono'), keyboardType: TextInputType.phone),
                  const SizedBox(height: 8),
                  TextField(controller: _messageController, decoration: _inputDec('Mensaje (opcional)'), maxLines: 3),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _sending ? null : _contact,
                          icon: _sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.send),
                          label: const Text('Enviar'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                      if (p.agentPhone != null && p.agentPhone!.isNotEmpty) ...[
                        const SizedBox(width: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF25D366),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: IconButton(
                            onPressed: _openWhatsApp,
                            icon: const Icon(Icons.chat, color: Colors.white),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGallery(Property p) {
    if (p.images.isEmpty) {
      return Container(color: Colors.grey.withAlpha(51), child: const Center(child: Icon(Icons.image, size: 64, color: Colors.grey)));
    }
    return Stack(
      children: [
        PageView.builder(
          onPageChanged: (i) => setState(() => _currentImage = i),
          itemCount: p.images.length,
          itemBuilder: (_, i) => Image.network(p.images[i], fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: Colors.grey.withAlpha(51))),
        ),
        Positioned(
          bottom: 16, left: 0, right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              p.images.length,
              (i) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _currentImage == i ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentImage == i ? Colors.white : Colors.white.withAlpha(102),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(Property p) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildInfoItem(Icons.bed_outlined, '${p.bedrooms}', 'Dormitorios'),
        _buildInfoItem(Icons.bathtub_outlined, '${p.bathrooms}', 'Baños'),
        _buildInfoItem(Icons.square_foot, '${p.areaSqm.toStringAsFixed(0)}', 'm²'),
        if (p.energyScore != null)
          _buildInfoItem(Icons.energy_savings_leaf, p.energyScore!, 'Energía'),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF2563EB), size: 24),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700));
  }

  InputDecoration _inputDec(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
