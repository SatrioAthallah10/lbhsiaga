import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/presentation/providers/driver_provider.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/presentation/widgets/primary_button.dart';
import 'package:driver_delivery_app/routes/app_router.dart';

/// Vehicle Registration Screen — Step 3 of 4
/// Matches Stitch design (project: 7040521486836523910)
/// Screen ID: 9301c5bd4c124b83a4a5a793037b450b
class VehicleRegistrationScreen extends ConsumerStatefulWidget {
  const VehicleRegistrationScreen({super.key});

  @override
  ConsumerState<VehicleRegistrationScreen> createState() =>
      _VehicleRegistrationScreenState();
}

class _VehicleRegistrationScreenState
    extends ConsumerState<VehicleRegistrationScreen>
    with SingleTickerProviderStateMixin {
  // ── Form ──────────────────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();

  final _licensePlateController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();

  String? _selectedVehicleType;
  Color? _selectedColor;
  bool _isLoading = false;

  // ── Vehicle options ────────────────────────────────────────────────────────
  static const _vehicleTypes = [
    'Motorcycle / Scooter',
    'Standard Car',
    'Van / Delivery Truck',
    'Bicycle / E-bike',
  ];

  static const _colorOptions = [
    _ColorOption(label: 'Black', color: Color(0xFF1A1A1A)),
    _ColorOption(label: 'White', color: Color(0xFFFFFFFF)),
    _ColorOption(label: 'Silver', color: Color(0xFFA0A0A0)),
    _ColorOption(label: 'Red', color: Color(0xFFDC2626)),
    _ColorOption(label: 'Blue', color: Color(0xFF2563EB)),
    _ColorOption(label: 'Yellow', color: Color(0xFFFACC15)),
  ];

  // ── Animations ─────────────────────────────────────────────────────────────
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _licensePlateController.dispose();
    _brandController.dispose();
    _modelController.dispose();
    _animController.dispose();
    super.dispose();
  }

  // ── Submit ─────────────────────────────────────────────────────────────────
  Future<void> _handleComplete() async {
    FocusScope.of(context).unfocus();
    if (_selectedColor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a vehicle colour.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    final vehicleType = _selectedVehicleType;
    if (vehicleType == null) return;
    final selectedColorOption = _colorOptions.firstWhere(
      (option) => option.color == _selectedColor,
    );

    setState(() => _isLoading = true);
    try {
      await ref.read(driverProvider.notifier).registerVehicle(
            vehicleType: vehicleType,
            vehiclePlate: _licensePlateController.text.trim().toUpperCase(),
            vehicleMake: _brandController.text.trim(),
            vehicleModel: _modelController.text.trim(),
            vehicleColor: selectedColorOption.label,
          );
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to register vehicle. Please try again.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return;
    }

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vehicle registered successfully!'),
          backgroundColor: AppColors.success,
        ),
      );
      context.go(AppRoutes.home);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded,
                color: AppColors.textPrimary),
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go(AppRoutes.register),
          ),
          title: Text(
            'Vehicle Registration',
            style: AppTextStyles.titleMedium
                .copyWith(color: AppColors.textPrimary),
          ),
          centerTitle: true,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1, color: AppColors.outline),
          ),
        ),
        body: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    // ── Progress Section ───────────────────────────────────
                    _buildProgressSection(),

                    // ── Form Card ─────────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.outline),
                          boxShadow: const [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Vehicle Type
                            _buildFieldLabel('Vehicle Type'),
                            const SizedBox(height: 8),
                            _buildDropdown(),
                            const SizedBox(height: 20),

                            // License Plate
                            _buildFieldLabel('License Plate'),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _licensePlateController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: _inputDecoration(
                                hint: 'e.g. ABC-1234',
                                prefixIcon: Icons.pin_rounded,
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'License plate cannot be empty';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 20),

                            // Brand + Model side by side
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildFieldLabel('Vehicle Brand'),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: _brandController,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        decoration: _inputDecoration(
                                          hint: 'e.g. Honda',
                                          prefixIcon:
                                              Icons.directions_car_rounded,
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) {
                                            return 'Required';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildFieldLabel('Vehicle Model'),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: _modelController,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        decoration: _inputDecoration(
                                          hint: 'e.g. Civic',
                                          prefixIcon: Icons.commute_rounded,
                                        ),
                                        validator: (v) {
                                          if (v == null || v.trim().isEmpty) {
                                            return 'Required';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Vehicle Color
                            _buildFieldLabel('Vehicle Color'),
                            const SizedBox(height: 12),
                            _buildColorPicker(),
                            const SizedBox(height: 20),

                            // Info note
                            _buildInfoNote(),
                          ],
                        ),
                      ),
                    ),

                    // ── Action Buttons ────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                      child: Column(
                        children: [
                          PrimaryButton(
                            label: 'Complete Registration',
                            onPressed: _handleComplete,
                            isLoading: _isLoading,
                            icon: Icons.check_circle_outline_rounded,
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () => context.go(AppRoutes.home),
                            child: Text(
                              "I'll finish this later",
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textTertiary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Section Builders ───────────────────────────────────────────────────────

  Widget _buildProgressSection() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Step 3 of 4',
                style: AppTextStyles.titleSmall.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '75% Complete',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const ClipRRect(
            borderRadius: BorderRadius.all(Radius.circular(99)),
            child: LinearProgressIndicator(
              value: 0.75,
              minHeight: 8,
              backgroundColor: AppColors.surfaceVariant,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedVehicleType,
      hint: Text(
        'Select vehicle type',
        style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
      ),
      icon:
          const Icon(Icons.expand_more_rounded, color: AppColors.textTertiary),
      isExpanded: true,
      decoration: _inputDecoration(
        hint: '',
        prefixIcon: Icons.two_wheeler_rounded,
      ).copyWith(hintText: null),
      items: _vehicleTypes
          .map(
            (t) => DropdownMenuItem(
              value: t,
              child: Text(t, style: AppTextStyles.bodyMedium),
            ),
          )
          .toList(),
      onChanged: (v) => setState(() => _selectedVehicleType = v),
      validator: (v) {
        if (v == null) return 'Please select a vehicle type';
        return null;
      },
    );
  }

  Widget _buildColorPicker() {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: _colorOptions.map((opt) {
        final isSelected = _selectedColor == opt.color;
        return GestureDetector(
          onTap: () => setState(() => _selectedColor = opt.color),
          child: Tooltip(
            message: opt.label,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: opt.color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.outline,
                  width: isSelected ? 3 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 6,
                          spreadRadius: 1,
                        )
                      ]
                    : null,
              ),
              child: isSelected
                  ? Icon(
                      Icons.check_rounded,
                      size: 18,
                      color: opt.color.computeLuminance() > 0.5
                          ? Colors.black87
                          : Colors.white,
                    )
                  : null,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInfoNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded,
              color: AppColors.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "You'll need to upload photos of your vehicle registration documents in the next step.",
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _buildFieldLabel(String label) {
    return Text(label, style: AppTextStyles.labelLarge);
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(prefixIcon, color: AppColors.textTertiary, size: 22),
      filled: true,
      fillColor: AppColors.surfaceVariant,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
    );
  }
}

// ── Internal data model ─────────────────────────────────────────────────────
class _ColorOption {
  final String label;
  final Color color;
  const _ColorOption({required this.label, required this.color});
}
