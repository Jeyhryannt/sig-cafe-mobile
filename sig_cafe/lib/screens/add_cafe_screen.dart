// lib/screens/add_cafe_screen.dart
// Form tambah cafe baru dengan input GPS otomatis
import '../services/cloudinary_service.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../models/cafe_model.dart';
import '../services/cafe_provider.dart';
import '../services/location_service.dart';

class AddCafeScreen extends StatefulWidget {
  const AddCafeScreen({super.key});

  @override
  State<AddCafeScreen> createState() => _AddCafeScreenState();
}

class _AddCafeScreenState extends State<AddCafeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationService = LocationService();

  // Controllers
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _igCtrl = TextEditingController();
  final _jamBukaCtrl = TextEditingController();
  final _jamTutupCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _priceMinCtrl = TextEditingController();
  final _priceMaxCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();

  String _selectedCategory = 'Specialty Coffee';
  String _selectedDistrict = 'Medan Baru';
  String _selectedHarga = 'sedang';
  List<String> _selectedFacilities = [];
  bool _isOpen = true;
  bool _loadingGps = false;
  bool _submitting = false;
  File? _pickedImage;

  @override
  void dispose() {
    for (final c in [
      _nameCtrl,
      _addressCtrl,
      _descCtrl,
      _phoneCtrl,
      _igCtrl,
      _hoursCtrl,
      _priceMinCtrl,
      _priceMaxCtrl,
      _latCtrl,
      _lngCtrl,
      _jamBukaCtrl,
      _jamTutupCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _getGpsLocation() async {
    setState(() => _loadingGps = true);
    final pos = await _locationService.getCurrentLocation();
    setState(() => _loadingGps = false);

    if (pos != null) {
      _latCtrl.text = pos.latitude.toStringAsFixed(6);
      _lngCtrl.text = pos.longitude.toStringAsFixed(6);
    } else {
      _showSnack('GPS tidak tersedia. Aktifkan GPS dan coba lagi.');
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (img != null) setState(() => _pickedImage = File(img.path));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    // Upload foto ke Cloudinary dulu jika ada
    String? photoUrl;
    if (_pickedImage != null) {
      _showSnack('Mengupload foto...');
      photoUrl = await CloudinaryService.uploadImage(_pickedImage!);
      if (photoUrl == null) {
        _showSnack('Gagal upload foto. Coba lagi.');
        setState(() => _submitting = false);
        return;
      }
    }

    final cafe = CafeModel(
      id: 0,
      name: _nameCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      district: _selectedDistrict,
      kecamatanId: AppConstants.kecamatanMedan.indexOf(_selectedDistrict) + 1,
      latitude: double.tryParse(_latCtrl.text) ?? AppConstants.medanLat,
      longitude: double.tryParse(_lngCtrl.text) ?? AppConstants.medanLng,
      categoryName: _selectedCategory,
      color: '#c8963e',
      priceLabel: _selectedHarga,
      rentangHargaId: AppConstants.rentangHarga.indexOf(_selectedHarga) + 1,
      phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
      instagram: _igCtrl.text.trim().isEmpty ? null : _igCtrl.text.trim(),
      avgRating: 0,
      reviewCount: 0,
      status: _isOpen ? 'aktif' : 'tutup',
      jamBuka: _jamBukaCtrl.text.trim().isEmpty
          ? '08:00'
          : _jamBukaCtrl.text.trim(),
      jamTutup: _jamTutupCtrl.text.trim().isEmpty
          ? '22:00'
          : _jamTutupCtrl.text.trim(),
      facilities: _selectedFacilities,
      description: _descCtrl.text.trim(),
      photoUrl: photoUrl,
    );

    final ok = await context.read<CafeProvider>().addCafe(cafe);
    setState(() => _submitting = false);

    if (ok && mounted) {
      _showSnack('Cafe berhasil ditambahkan!');
      _resetForm();
    } else if (mounted) {
      _showSnack('Gagal menambahkan cafe. Coba lagi.');
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    for (final c in [
      _nameCtrl,
      _addressCtrl,
      _descCtrl,
      _phoneCtrl,
      _igCtrl,
      _hoursCtrl,
      _priceMinCtrl,
      _priceMaxCtrl,
      _latCtrl,
      _lngCtrl,
    ]) {
      c.clear();
    }
    setState(() {
      _selectedCategory = 'Specialty Coffee';
      _selectedDistrict = 'Medan Baru';
      _selectedFacilities = [];
      _isOpen = true;
      _pickedImage = null;
    });
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: const Text(
          'Tambah Cafe',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto
              _buildSection('Foto Cafe', _buildPhotoPicker()),
              const SizedBox(height: 16),

              // Info dasar
              _buildSection(
                'Informasi Dasar',
                Column(
                  children: [
                    _buildField(
                      'Nama Cafe *',
                      _nameCtrl,
                      'contoh: Rumah Kopi Siantar',
                      validator: (v) =>
                          (v?.isEmpty ?? true) ? 'Nama wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    _buildField(
                      'Alamat *',
                      _addressCtrl,
                      'contoh: Jl. Sekip No. 12',
                      validator: (v) =>
                          (v?.isEmpty ?? true) ? 'Alamat wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    _buildDropdown(
                      'Kecamatan *',
                      _selectedDistrict,
                      AppConstants.kecamatanMedan,
                      (v) => setState(() => _selectedDistrict = v!),
                    ),
                    const SizedBox(height: 12),
                    _buildDropdown(
                      'Kategori *',
                      _selectedCategory,
                      AppConstants.categories.skip(1).toList(),
                      (v) => setState(() => _selectedCategory = v!),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Koordinat GPS
              _buildSection(
                'Koordinat (GPS)',
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildField('Latitude', _latCtrl, '3.5952'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildField('Longitude', _lngCtrl, '98.6722'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _loadingGps ? null : _getGpsLocation,
                        icon: _loadingGps
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.my_location, size: 16),
                        label: const Text('Gunakan Lokasi GPS Saat Ini'),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.accent),
                          foregroundColor: AppColors.accent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Operasional
              _buildSection(
                'Operasional',
                Column(
                  children: [
                    _buildField(
                      'Jam Buka',
                      _hoursCtrl,
                      'contoh: 08.00 – 23.00',
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildField(
                            'Harga Min (Rp)',
                            _priceMinCtrl,
                            '25000',
                            type: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildField(
                            'Harga Max (Rp)',
                            _priceMaxCtrl,
                            '55000',
                            type: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text(
                          'Status Sekarang:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        Switch(
                          value: _isOpen,
                          onChanged: (v) => setState(() => _isOpen = v),
                          activeColor: AppColors.accent,
                        ),
                        Text(
                          _isOpen ? 'Buka' : 'Tutup',
                          style: TextStyle(
                            color: _isOpen
                                ? AppColors.success
                                : AppColors.error,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Fasilitas
              _buildSection('Fasilitas', _buildFacilityCheckboxes()),
              const SizedBox(height: 16),

              // Kontak
              _buildSection(
                'Kontak (Opsional)',
                Column(
                  children: [
                    _buildField(
                      'Nomor Telepon',
                      _phoneCtrl,
                      '+62-61-XXX-XXXX',
                      type: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    _buildField('Instagram', _igCtrl, '@username'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Deskripsi
              _buildSection(
                'Deskripsi',
                _buildField(
                  'Deskripsi Cafe',
                  _descCtrl,
                  'Ceritakan tentang cafe ini...',
                  maxLines: 4,
                ),
              ),
              const SizedBox(height: 24),

              // Submit
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Simpan Cafe',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController ctrl,
    String hint, {
    int maxLines = 1,
    TextInputType? type,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          keyboardType: type,
          validator: validator,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.textMuted.withOpacity(0.5),
              fontSize: 12,
            ),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppColors.textMuted,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: value,
          onChanged: onChanged,
          items: items
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(e, style: const TextStyle(fontSize: 13)),
                ),
              )
              .toList(),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFacilityCheckboxes() {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: AppConstants.allFacilities.map((f) {
        final selected = _selectedFacilities.contains(f);
        return FilterChip(
          label: Text(
            f,
            style: TextStyle(
              fontSize: 12,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
          selected: selected,
          onSelected: (v) {
            setState(() {
              if (v)
                _selectedFacilities.add(f);
              else
                _selectedFacilities.remove(f);
            });
          },
          selectedColor: AppColors.accent,
          checkmarkColor: Colors.white,
          backgroundColor: AppColors.background,
          side: BorderSide(
            color: selected ? AppColors.accent : AppColors.border,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPhotoPicker() {
    return GestureDetector(
      onTap: _pickImage,
      child: Container(
        height: 130,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border, style: BorderStyle.solid),
        ),
        child: _pickedImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  _pickedImage!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              )
            : const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    color: AppColors.textMuted,
                    size: 32,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Tap untuk pilih foto',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                  Text(
                    'Dari galeri',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
      ),
    );
  }
}
