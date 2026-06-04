import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/property.dart';
import '../services/property_service.dart';

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});
  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _bedroomsController = TextEditingController();
  final _bathroomsController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();

  String _offerType = 'sale';
  String _propertyType = 'apartment';
  bool _saving = false;
  final List<String> _selectedAmenities = [];

  final _propertyTypes = [
    'house', 'apartment', 'villa', 'penthouse', 'studio',
    'land', 'commercial', 'office', 'garage', 'industrial', 'building',
  ];

  final _amenitiesList = [
    'Aire Acondicionado', 'Piscina', 'Jardín', 'Garaje',
    'Seguridad 24/7', 'WiFi', 'Balcón', 'Terraza', 'Ascensor',
    'Chimenea', 'Calefacción', 'Amueblado',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _bedroomsController.dispose();
    _bathroomsController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final service = PropertyService();
      await service.createProperty({
        'title': _titleController.text,
        'description': _descriptionController.text,
        'price': double.parse(_priceController.text),
        'offer_type': _offerType,
        'property_type': _propertyType,
        'bedrooms': int.tryParse(_bedroomsController.text) ?? 0,
        'bathrooms': int.tryParse(_bathroomsController.text) ?? 0,
        'area_sqm': double.tryParse(_areaController.text) ?? 0,
        'location_city': _cityController.text,
        'location_address': _addressController.text,
        'amenities': _selectedAmenities,
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Propiedad publicada correctamente'), backgroundColor: Colors.green),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
    setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publicar Propiedad')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildSection('Tipo de operación'),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildToggle('Venta', 'sale')),
                const SizedBox(width: 12),
                Expanded(child: _buildToggle('Alquiler', 'rent')),
              ],
            ),
            const SizedBox(height: 20),
            _buildSection('Tipo de propiedad'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _propertyType,
              items: _propertyTypes.map((t) => DropdownMenuItem(value: t, child: Text(_typeLabel(t)))).toList(),
              onChanged: (v) => setState(() => _propertyType = v!),
              decoration: _inputDec(),
            ),
            const SizedBox(height: 20),
            TextFormField(controller: _titleController, decoration: _inputDec('Título de la propiedad'), validator: (v) => v!.isEmpty ? 'Requerido' : null),
            const SizedBox(height: 12),
            TextFormField(controller: _descriptionController, decoration: _inputDec('Descripción'), maxLines: 4),
            const SizedBox(height: 12),
            TextFormField(controller: _priceController, decoration: _inputDec('Precio (MAD)'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Requerido' : null),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: TextFormField(controller: _bedroomsController, decoration: _inputDec('Dormitorios'), keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _bathroomsController, decoration: _inputDec('Baños'), keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _areaController, decoration: _inputDec('m²'), keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(controller: _cityController, decoration: _inputDec('Ciudad')),
            const SizedBox(height: 12),
            TextFormField(controller: _addressController, decoration: _inputDec('Dirección')),
            const SizedBox(height: 20),
            _buildSection('Comodidades'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _amenitiesList.map((a) => FilterChip(
                label: Text(a, style: const TextStyle(fontSize: 12)),
                selected: _selectedAmenities.contains(a),
                onSelected: (s) {
                  setState(() {
                    if (s) { _selectedAmenities.add(a); } else { _selectedAmenities.remove(a); }
                  });
                },
              )).toList(),
            ),
            const SizedBox(height: 32),
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _saving
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('PUBLICAR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildToggle(String label, String value) {
    final selected = _offerType == value;
    return GestureDetector(
      onTap: () => setState(() => _offerType = value),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF2563EB) : Colors.grey.withAlpha(26),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : Colors.grey.shade700,
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title) {
    return Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.grey));
  }

  InputDecoration _inputDec([String? label]) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  String _typeLabel(String type) {
    return {
      'house': 'Casa', 'apartment': 'Apartamento', 'villa': 'Villa',
      'penthouse': 'Ático', 'studio': 'Estudio', 'land': 'Terreno',
      'commercial': 'Local Comercial', 'office': 'Oficina', 'garage': 'Garaje',
      'industrial': 'Nave Industrial', 'building': 'Edificio',
    }[type] ?? type;
  }
}
