import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/providers/onboarding_provider.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../theme/app_colors.dart';

class BusinessProfileScreen extends ConsumerStatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  ConsumerState<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends ConsumerState<BusinessProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _sloganController;
  late TextEditingController _rucController;
  late TextEditingController _addressController;
  
  String? _logoPath;
  Color _selectedColor = AppColors.primaryContainer;
  bool _isLoading = false;

  final List<Color> _brandColors = [
    AppColors.primaryContainer, // Azul ObrasCheck
    const Color(0xFF0F172A), // Slate 900
    const Color(0xFF059669), // Emerald 600
    const Color(0xFFDC2626), // Red 600
    const Color(0xFFD97706), // Amber 600
    const Color(0xFF7C3AED), // Violet 600
  ];

  @override
  void initState() {
    super.initState();
    final profile = ref.read(onboardingProvider);
    _nameController = TextEditingController(text: profile.companyName);
    _sloganController = TextEditingController(text: profile.companySlogan);
    _rucController = TextEditingController(text: profile.companyRuc);
    _addressController = TextEditingController(text: profile.companyAddress);
    _logoPath = profile.companyLogoPath.isNotEmpty ? profile.companyLogoPath : null;
    _selectedColor = profile.corporateColor;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _sloganController.dispose();
    _rucController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      // Guardar localmente
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = pickedFile.name;
      final savedImage = await File(pickedFile.path).copy('${appDir.path}/$fileName');
      
      setState(() {
        _logoPath = savedImage.path;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    await ref.read(onboardingProvider.notifier).updateBusinessProfile(
      name: _nameController.text.trim(),
      color: _selectedColor,
      currency: 'S/', // Mantener fijo por ahora
      slogan: _sloganController.text.trim(),
      ruc: _rucController.text.trim(),
      address: _addressController.text.trim(),
      logoPath: _logoPath ?? '',
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Perfil de negocio actualizado'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Mi Perfil de Negocio', style: TextStyle(fontWeight: FontWeight.w700)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppColors.paddingPage),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- SECCIÓN DE LOGO ---
                    Center(
                      child: GestureDetector(
                        onTap: _pickLogo,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(AppColors.radiusMd),
                            border: Border.all(color: AppColors.border, width: 2),
                            image: _logoPath != null
                                ? DecorationImage(
                                    image: FileImage(File(_logoPath!)),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child: _logoPath == null
                              ? const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo_outlined, color: AppColors.outline),
                                    SizedBox(height: 8),
                                    Text('Subir Logo', style: TextStyle(fontSize: 12, color: AppColors.outline)),
                                  ],
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // --- DATOS PRINCIPALES ---
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DATOS PÚBLICOS', style: theme.textTheme.labelMedium?.copyWith(letterSpacing: 1.5, color: AppColors.onSurface, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(height: 1, color: AppColors.border),
                      ],
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      controller: _nameController,
                      label: 'Nombre de la Empresa / Contratista',
                      prefixIcon: Icons.business_outlined,
                      validator: (value) => value!.isEmpty ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _sloganController,
                      label: 'Eslogan o Descripción corta',
                      prefixIcon: Icons.format_quote_outlined,
                    ),
                    const SizedBox(height: 32),

                    // --- DATOS LEGALES ---
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DATOS DE FACTURACIÓN / LEGALES', style: theme.textTheme.labelMedium?.copyWith(letterSpacing: 1.5, color: AppColors.onSurface, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(height: 1, color: AppColors.border),
                      ],
                    ),
                    const SizedBox(height: 20),
                    AppTextField(
                      controller: _rucController,
                      label: 'RUC / DNI',
                      prefixIcon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      controller: _addressController,
                      label: 'Dirección (Aparecerá en los PDF)',
                      prefixIcon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 32),

                    // --- COLOR CORPORATIVO ---
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('COLOR CORPORATIVO PARA PDFs', style: theme.textTheme.labelMedium?.copyWith(letterSpacing: 1.5, color: AppColors.onSurface, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(height: 1, color: AppColors.border),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 60,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _brandColors.length,
                        itemBuilder: (context, index) {
                          final color = _brandColors[index];
                          final isSelected = _selectedColor == color;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedColor = color),
                            child: Container(
                              width: 48,
                              height: 48,
                              margin: const EdgeInsets.only(right: 12),
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(AppColors.radiusSm),
                                border: Border.all(
                                  color: isSelected ? AppColors.onSurface : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 48),

                    // --- BOTÓN GUARDAR ---
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryContainer,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppColors.radiusMd)),
                        ),
                        child: const Text('Guardar Perfil', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
    );
  }
}
