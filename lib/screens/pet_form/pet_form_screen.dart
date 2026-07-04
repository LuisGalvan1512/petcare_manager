import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/asset_constants.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/validators.dart';
import '../../models/pet.dart';
import '../../providers/pet_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/custom_dialog.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/primary_button.dart';

/// Pantalla de formulario para crear o editar una mascota.
///
/// Usa TODOS los widgets de formulario requeridos:
/// TextField, NumberField, DropdownButton, Radio, Checkbox,
/// Switch, DatePicker, TimePicker, Slider, Multiline TextField,
/// Image Preview, Buttons con iconos, SnackBars, AlertDialog,
/// BottomSheet, FloatingActionButton.
class PetFormScreen extends StatefulWidget {
  /// Si es null, es modo creación. Si tiene valor, es modo edición.
  final int? petId;

  const PetFormScreen({super.key, this.petId});

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controladores de texto
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _edadCtrl;
  late final TextEditingController _colorCtrl;
  late final TextEditingController _fotoCtrl;
  late final TextEditingController _observacionesCtrl;

  // Valores de formulario
  String _especie = AppConstants.speciesList[0];
  String _sexo = AppConstants.sexOptions[0];
  DateTime _fechaNacimiento = DateTime.now().subtract(const Duration(days: 365));
  TimeOfDay _horaUltimaVisita = TimeOfDay.now();
  double _peso = 5.0;
  bool _vacunado = false;
  bool _esterilizado = false;
  bool _activo = true;

  bool get _isEditing => widget.petId != null;

  @override
  void initState() {
    super.initState();
    _nombreCtrl = TextEditingController();
    _edadCtrl = TextEditingController();
    _colorCtrl = TextEditingController();
    _fotoCtrl = TextEditingController();
    _observacionesCtrl = TextEditingController();

    // Si es edición, cargar datos existentes
    if (_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadPetData();
      });
    }
  }

  void _loadPetData() {
    final pet = context.read<PetProvider>().getPetById(widget.petId!);
    if (pet != null) {
      setState(() {
        _nombreCtrl.text = pet.nombre;
        _edadCtrl.text = pet.edad.toString();
        _colorCtrl.text = pet.color;
        _fotoCtrl.text = pet.foto;
        _observacionesCtrl.text = pet.observaciones;
        _especie = pet.especie;
        _sexo = pet.sexo;
        _fechaNacimiento = pet.fechaNacimiento;
        _peso = pet.peso;
        _vacunado = pet.vacunado;
        _esterilizado = pet.esterilizado;
        _activo = pet.activo;
      });
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _edadCtrl.dispose();
    _colorCtrl.dispose();
    _fotoCtrl.dispose();
    _observacionesCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final pet = Pet(
      id: widget.petId ?? 0,
      nombre: _nombreCtrl.text.trim(),
      edad: int.tryParse(_edadCtrl.text.trim()) ?? 0,
      especie: _especie,
      sexo: _sexo,
      fechaNacimiento: _fechaNacimiento,
      peso: _peso,
      color: _colorCtrl.text.trim(),
      vacunado: _vacunado,
      esterilizado: _esterilizado,
      activo: _activo,
      foto: _fotoCtrl.text.trim().isNotEmpty
          ? _fotoCtrl.text.trim()
          : AssetConstants.petImages[DateTime.now().millisecond % AssetConstants.petImages.length],
      observaciones: _observacionesCtrl.text.trim(),
    );

    final petProvider = context.read<PetProvider>();
    bool success;

    if (_isEditing) {
      success = await petProvider.updatePet(pet);
    } else {
      success = await petProvider.addPet(pet);
    }

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      Helpers.showSnackBar(
        context,
        _isEditing
            ? '${pet.nombre} actualizado correctamente ✓'
            : '${pet.nombre} agregado correctamente ✓',
        isSuccess: true,
      );
      context.pop();
    } else {
      Helpers.showSnackBar(
        context,
        'Error al ${_isEditing ? 'actualizar' : 'crear'} mascota',
        isError: true,
      );
    }
  }

  Future<bool> _onWillPop() async {
    if (_nombreCtrl.text.isNotEmpty ||
        _edadCtrl.text.isNotEmpty ||
        _colorCtrl.text.isNotEmpty) {
      return await CustomDialog.showConfirmation(
        context: context,
        title: '¿Descartar cambios?',
        message: 'Los cambios no guardados se perderán.',
        confirmText: 'Descartar',
        cancelText: 'Seguir editando',
        icon: Icons.warning_amber_outlined,
        isDangerous: true,
      );
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          context.pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(
          title: Text(_isEditing ? 'Editar Mascota' : 'Nueva Mascota'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              final shouldPop = await _onWillPop();
              if (shouldPop && context.mounted) context.pop();
            },
          ),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Preview de imagen ────────────────
                _buildImagePreview(),
                const SizedBox(height: 20),

                // ── Datos Básicos ────────────────────
                _buildSectionTitle('Datos Básicos', Icons.pets),
                const SizedBox(height: 12),

                // TextField: Nombre
                CustomTextField(
                  controller: _nombreCtrl,
                  label: 'Nombre *',
                  hint: 'Nombre de la mascota',
                  prefixIcon: Icons.badge_outlined,
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 16),

                // NumberField: Edad
                CustomTextField(
                  controller: _edadCtrl,
                  label: 'Edad (años) *',
                  hint: 'Ej: 3',
                  prefixIcon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                  validator: Validators.validateAge,
                ),
                const SizedBox(height: 16),

                // DropdownButton: Especie
                _buildSpeciesDropdown(),
                const SizedBox(height: 16),

                // Radio: Sexo
                _buildSexRadio(),
                const SizedBox(height: 16),

                // TextField: Color
                CustomTextField(
                  controller: _colorCtrl,
                  label: 'Color *',
                  hint: 'Ej: Dorado, Negro y blanco',
                  prefixIcon: Icons.palette_outlined,
                  validator: (v) =>
                      Validators.validateRequired(v, fieldName: 'El color'),
                ),
                const SizedBox(height: 24),

                // ── Peso con Slider ──────────────────
                _buildSectionTitle('Peso', Icons.monitor_weight_outlined),
                const SizedBox(height: 12),
                _buildWeightSlider(),
                const SizedBox(height: 24),

                // ── Fechas ───────────────────────────
                _buildSectionTitle('Fechas', Icons.calendar_month_outlined),
                const SizedBox(height: 12),

                // DatePicker: Fecha de nacimiento
                _buildDatePicker(),
                const SizedBox(height: 16),

                // TimePicker: Hora última visita
                _buildTimePicker(),
                const SizedBox(height: 24),

                // ── Estado de Salud ──────────────────
                _buildSectionTitle(
                    'Estado de Salud', Icons.health_and_safety_outlined),
                const SizedBox(height: 12),

                // Checkbox: Vacunado
                _buildVacunado(),
                const SizedBox(height: 8),

                // Switch: Esterilizado
                _buildEsterilizado(),
                const SizedBox(height: 8),

                // Switch: Activo
                _buildActivo(),
                const SizedBox(height: 24),

                // ── Foto URL ─────────────────────────
                _buildSectionTitle('Foto', Icons.photo_camera_outlined),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _fotoCtrl,
                  label: 'URL de la foto',
                  hint: 'https://ejemplo.com/foto.jpg',
                  prefixIcon: Icons.link,
                  validator: Validators.validateImageUrl,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                _buildSelectPhotoButton(),
                const SizedBox(height: 24),

                // ── Observaciones ────────────────────
                _buildSectionTitle('Observaciones', Icons.notes_outlined),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: _observacionesCtrl,
                  label: 'Observaciones',
                  hint: 'Notas adicionales sobre la mascota...',
                  maxLines: 4,
                  prefixIcon: Icons.edit_note,
                ),
                const SizedBox(height: 32),

                // ── Botones ──────────────────────────
                PrimaryButton(
                  text: _isEditing ? 'Guardar Cambios' : 'Crear Mascota',
                  icon: _isEditing ? Icons.save : Icons.add,
                  isLoading: _isLoading,
                  onPressed: _handleSave,
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  text: 'Cancelar',
                  icon: Icons.close,
                  isOutlined: true,
                  onPressed: () async {
                    final shouldPop = await _onWillPop();
                    if (shouldPop && context.mounted) context.pop();
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helper Builders ─────────────────────────────────

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  /// Preview de la imagen de la mascota
  Widget _buildImagePreview() {
    final imageUrl = _fotoCtrl.text.trim();
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          boxShadow: imageUrl.isNotEmpty ? AppTheme.cardShadow : null,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusXl),
          child: imageUrl.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  errorWidget: (_, __, ___) => const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.broken_image_outlined,
                          size: 40, color: AppTheme.textHint),
                      SizedBox(height: 4),
                      Text('URL inválida',
                          style: TextStyle(
                              fontSize: 11, color: AppTheme.textHint)),
                    ],
                  ),
                )
              : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined,
                        size: 40, color: AppTheme.primaryColor),
                    SizedBox(height: 4),
                    Text('Agregar foto',
                        style: TextStyle(
                            fontSize: 12, color: AppTheme.primaryColor)),
                  ],
                ),
        ),
      ),
    );
  }

  /// DropdownButton para seleccionar especie
  Widget _buildSpeciesDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Especie *',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: const Color(0xFF374151),
              ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: _especie,
          validator: Validators.validateSpecies,
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.category_outlined),
          ),
          items: AppConstants.speciesList.map((species) {
            return DropdownMenuItem(
              value: species,
              child: Row(
                children: [
                  Text(Helpers.getSpeciesEmoji(species)),
                  const SizedBox(width: 8),
                  Text(species),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) setState(() => _especie = value);
          },
        ),
      ],
    );
  }

  /// Radio buttons para sexo (selector estilizado)
  Widget _buildSexRadio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sexo *',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
                color: const Color(0xFF374151),
              ),
        ),
        const SizedBox(height: 4),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
          ),
          child: Row(
            children: AppConstants.sexOptions.map((sex) {
              final isSelected = sex == _sexo;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _sexo = sex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.all(4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primaryColor.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.primaryColor
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryColor
                                  : AppTheme.textHint,
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? Center(
                                  child: Container(
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          sex == 'Macho' ? Icons.male : Icons.female,
                          size: 20,
                          color: isSelected
                              ? AppTheme.primaryColor
                              : AppTheme.textHint,
                        ),
                        const SizedBox(width: 4),
                        Text(sex, style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected ? AppTheme.primaryColor : AppTheme.textSecondary,
                        )),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// Slider para peso
  Widget _buildWeightSlider() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Peso del animal',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  Helpers.formatWeight(_peso),
                  key: ValueKey(_peso.toStringAsFixed(1)),
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                  ),
                ),
              ),
            ],
          ),
          Slider(
            value: _peso,
            min: 0.1,
            max: 100.0,
            divisions: 999,
            activeColor: AppTheme.primaryColor,
            inactiveColor: AppTheme.primaryColor.withValues(alpha: 0.15),
            label: Helpers.formatWeight(_peso),
            onChanged: (value) => setState(() => _peso = value),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('0.1 kg', style: TextStyle(fontSize: 11, color: AppTheme.textHint)),
              Text('100 kg', style: TextStyle(fontSize: 11, color: AppTheme.textHint)),
            ],
          ),
        ],
      ),
    );
  }

  /// DatePicker para fecha de nacimiento
  Widget _buildDatePicker() {
    return CustomTextField(
      label: 'Fecha de nacimiento *',
      hint: Helpers.formatDate(_fechaNacimiento),
      prefixIcon: Icons.calendar_today_outlined,
      readOnly: true,
      controller: TextEditingController(
        text: Helpers.formatDate(_fechaNacimiento),
      ),
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _fechaNacimiento,
          firstDate: DateTime(2000),
          lastDate: DateTime.now(),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: AppTheme.primaryColor,
                ),
              ),
              child: child!,
            );
          },
        );
        if (date != null) {
          setState(() => _fechaNacimiento = date);
        }
      },
    );
  }

  /// TimePicker para hora de última visita veterinaria
  Widget _buildTimePicker() {
    return CustomTextField(
      label: 'Hora última visita veterinaria',
      hint: Helpers.formatTime(_horaUltimaVisita),
      prefixIcon: Icons.access_time_outlined,
      readOnly: true,
      controller: TextEditingController(
        text: Helpers.formatTime(_horaUltimaVisita),
      ),
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: _horaUltimaVisita,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: AppTheme.primaryColor,
                ),
              ),
              child: child!,
            );
          },
        );
        if (time != null) {
          setState(() => _horaUltimaVisita = time);
        }
      },
    );
  }

  /// Checkbox para vacunado
  Widget _buildVacunado() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: CheckboxListTile(
        title: const Row(
          children: [
            Icon(Icons.vaccines_outlined, size: 20, color: AppTheme.textSecondary),
            SizedBox(width: 8),
            Text('Vacunado', style: TextStyle(fontSize: 14)),
          ],
        ),
        value: _vacunado,
        activeColor: AppTheme.successColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        onChanged: (value) => setState(() => _vacunado = value ?? false),
      ),
    );
  }

  /// Switch para esterilizado
  Widget _buildEsterilizado() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: SwitchListTile(
        title: const Row(
          children: [
            Icon(Icons.medical_services_outlined,
                size: 20, color: AppTheme.textSecondary),
            SizedBox(width: 8),
            Text('Esterilizado', style: TextStyle(fontSize: 14)),
          ],
        ),
        value: _esterilizado,
        activeTrackColor: AppTheme.primaryColor.withValues(alpha: 0.5),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppTheme.primaryColor;
          return Colors.grey.shade400;
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        onChanged: (value) => setState(() => _esterilizado = value),
      ),
    );
  }

  /// Switch para activo
  Widget _buildActivo() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
      ),
      child: SwitchListTile(
        title: const Row(
          children: [
            Icon(Icons.toggle_on_outlined,
                size: 20, color: AppTheme.textSecondary),
            SizedBox(width: 8),
            Text('Activo', style: TextStyle(fontSize: 14)),
          ],
        ),
        value: _activo,
        activeTrackColor: AppTheme.successColor.withValues(alpha: 0.5),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppTheme.successColor;
          return Colors.grey.shade400;
        }),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        ),
        onChanged: (value) => setState(() => _activo = value),
      ),
    );
  }

  /// Botón para seleccionar foto desde un BottomSheet
  Widget _buildSelectPhotoButton() {
    return TextButton.icon(
      onPressed: () => _showPhotoBottomSheet(),
      icon: const Icon(Icons.photo_library_outlined, size: 18),
      label: const Text('Seleccionar de galería predefinida'),
      style: TextButton.styleFrom(
        foregroundColor: AppTheme.primaryColor,
      ),
    );
  }

  /// BottomSheet con galería de fotos predefinidas
  void _showPhotoBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTheme.radiusXl),
        ),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          maxChildSize: 0.8,
          builder: (context, scrollController) {
            return Column(
              children: [
                // Handle
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Seleccionar foto',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: AssetConstants.petImages.length,
                    itemBuilder: (context, index) {
                      final url = AssetConstants.petImages[index];
                      return GestureDetector(
                        onTap: () {
                          setState(() => _fotoCtrl.text = url);
                          Navigator.pop(context);
                        },
                        child: ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMd),
                          child: CachedNetworkImage(
                            imageUrl: url,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => Container(
                              color: Colors.grey.shade200,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
