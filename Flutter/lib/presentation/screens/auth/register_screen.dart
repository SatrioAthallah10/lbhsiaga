import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';
import 'package:driver_delivery_app/presentation/providers/auth_provider.dart';
import 'package:driver_delivery_app/presentation/widgets/primary_button.dart';
import 'package:driver_delivery_app/routes/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:driver_delivery_app/domain/entities/region.dart';
import 'package:driver_delivery_app/domain/entities/level.dart';
import 'package:driver_delivery_app/presentation/providers/region_provider.dart';
import 'package:driver_delivery_app/presentation/providers/level_provider.dart';
import 'package:driver_delivery_app/presentation/providers/driver_provider.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  final int initialStep;
  const RegisterScreen({super.key, this.initialStep = 1});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen>
    with TickerProviderStateMixin {
  late int _currentStep;

  // Step 1 Controllers
  final _step1FormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _nikController = TextEditingController();
  final _fullAddressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Dropdown States
  Region? _selectedCountry;
  Region? _selectedProvince;
  Region? _selectedDistrict;
  Region? _selectedSubdistrict;
  Level? _selectedLevel;
  String? _selectedGender;
  DateTime? _selectedBirthDate;
  final _birthDateController = TextEditingController();

  // Step 2 Controllers
  final _step2FormKey = GlobalKey<FormState>();
  final _licensePlateController = TextEditingController();
  final _vehicleBrandController = TextEditingController();
  final _vehicleModelController = TextEditingController();
  final _vehicleColorController = TextEditingController();
  String _selectedVehicleType = 'motorcycle';

  bool _isLoading = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _currentStep = widget.initialStep;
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
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _nikController.dispose();
    _fullAddressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _licensePlateController.dispose();
    _vehicleBrandController.dispose();
    _vehicleModelController.dispose();
    _vehicleColorController.dispose();
    _birthDateController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _handleStep1Submit() async {
    FocusScope.of(context).unfocus();
    if (!_step1FormKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final authReady =
        await ref.read(authProvider.notifier).bootstrapRegistrationAuth(
              email: _emailController.text.trim(),
              firstName: _firstNameController.text.trim(),
              lastName: _lastNameController.text.trim(),
              phone: _phoneController.text.trim(),
              nik: _nikController.text.trim(),
              fullAddress: _fullAddressController.text.trim(),
              password: _passwordController.text,
              level: _selectedLevel!.code,
              countryId: _selectedCountry?.id,
              provinceId: _selectedProvince?.id,
              districtId: _selectedDistrict?.id,
              subdistrictId: _selectedSubdistrict?.id,
              gender: _selectedGender,
              birthDate: _selectedBirthDate?.toIso8601String().split('T')[0],
            );

    if (!mounted) {
      return;
    }

    setState(() => _isLoading = false);

    if (!authReady) {
      final errorMessage =
          ref.read(authProvider.notifier).lastRegistrationAuthError ??
              'Account setup failed. Please try again.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Instead of moving to step 2 automatically, redirect to login
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Account created successfully! Please login to continue your driver registration.'),
        backgroundColor: AppColors.success,
      ),
    );
    context.go(AppRoutes.login);
  }

  Future<void> _handleStep2Submit() async {
    FocusScope.of(context).unfocus();
    if (!_step2FormKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final success = await ref.read(authProvider.notifier).register(
          vehicleType: _selectedVehicleType,
          licensePlate: _licensePlateController.text.trim().toUpperCase(),
          vehicleBrand: _vehicleBrandController.text.trim(),
          vehicleModel: _vehicleModelController.text.trim(),
          vehicleColor: _vehicleColorController.text.trim(),
        );

    if (!mounted) {
      return;
    }

    setState(() => _isLoading = false);

    if (success) {
      // Update local driver state immediately so HomeScreen doesn't redirect
      ref.read(driverProvider.notifier).updateLocalVehicleInfo(
            vehiclePlate: _licensePlateController.text.trim().toUpperCase(),
            vehicleMake: _vehicleBrandController.text.trim(),
            vehicleModel: _vehicleModelController.text.trim(),
            vehicleColor: _vehicleColorController.text.trim(),
          );

      // Still fetch the final profile to be sync'd with server
      ref.read(driverProvider.notifier).fetchProfile();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Registration successful! You are now a registered driver.'),
          backgroundColor: AppColors.success,
        ),
      );
      context.go(AppRoutes.home);
      return;
    }

    final errorMessage = ref.read(authProvider.notifier).lastRegisterError ??
        'Driver registration failed. Please try again.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(errorMessage),
        backgroundColor: AppColors.error,
      ),
    );
  }

  Future<void> _goToLogin() async {
    await ref.read(authProvider.notifier).logout();
    if (!mounted) {
      return;
    }
    context.go(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: AppColors.textPrimary),
          onPressed: () {
            if (_currentStep == 2) {
              setState(() {
                _currentStep = 1;
              });
              _animController.reset();
              _animController.forward();
            } else {
              _goToLogin();
            }
          },
        ),
        title: Text(
          'Driver App',
          style:
              AppTextStyles.titleMedium.copyWith(color: AppColors.textPrimary),
        ),
        centerTitle: true,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SlideTransition(
            position: _slideAnim,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: _currentStep == 1 ? _buildStep1() : _buildStep2(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Create Driver Account',
            style: AppTextStyles.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Step 1 of 2: Personal Information',
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _buildTextField(
            label: 'Email Address',
            controller: _emailController,
            hint: 'user@example.com',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            validator: _validateEmail,
          ),
          _buildTextField(
            label: 'First Name',
            controller: _firstNameController,
            hint: 'John',
            icon: Icons.person_outline_rounded,
            textCapitalization: TextCapitalization.words,
            validator: _validateMinTwoChars,
          ),
          _buildTextField(
            label: 'Last Name',
            controller: _lastNameController,
            hint: 'Doe',
            icon: Icons.person_outline_rounded,
            textCapitalization: TextCapitalization.words,
          ),
          _buildTextField(
            label: 'Phone Number',
            controller: _phoneController,
            hint: '0812...',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [LengthLimitingTextInputFormatter(15)],
            validator: _validatePhone,
          ),
          _buildTextField(
            label: 'NIK (Identity Number)',
            controller: _nikController,
            hint: '16 digit NIK',
            icon: Icons.badge_outlined,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(16),
            ],
            validator: _validateNIK,
          ),
          _buildGenderDropdown(),
          _buildBirthDatePicker(),
          _buildLevelDropdown(),
          _buildRegionDropdowns(),
          _buildTextField(
            label: 'Full Address',
            controller: _fullAddressController,
            hint: 'Jl. ...',
            icon: Icons.home_work_outlined,
            textCapitalization: TextCapitalization.words,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Full address is required'
                : null,
          ),
          _buildPasswordField(
            label: 'Password',
            controller: _passwordController,
            hint: 'Create a password',
            obscureText: _obscurePassword,
            onToggleVisibility: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
            validator: (v) {
              if (v == null || v.isEmpty) return 'Password is required';
              if (v.length < 6) return 'Must be at least 6 characters';
              return null;
            },
          ),
          _buildPasswordField(
            label: 'Confirm Password',
            controller: _confirmPasswordController,
            hint: 'Confirm your password',
            obscureText: _obscureConfirmPassword,
            onToggleVisibility: () {
              setState(
                  () => _obscureConfirmPassword = !_obscureConfirmPassword);
            },
            validator: (v) {
              if (v == null || v.isEmpty) return 'Please confirm your password';
              if (v != _passwordController.text)
                return 'Passwords do not match';
              return null;
            },
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Continue to Vehicle details',
            onPressed: _isLoading ? null : _handleStep1Submit,
            isLoading: _isLoading,
            icon: Icons.arrow_forward_rounded,
          ),
          const SizedBox(height: 24),
          _buildLoginLink(),
        ],
      ),
    );
  }

  Widget _buildStep2() {
    return Form(
      key: _step2FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Vehicle Details',
            style: AppTextStyles.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Step 2 of 2: Fill in your vehicle details',
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          _buildVehicleTypeDropdown(),
          _buildTextField(
            label: 'License Plate',
            controller: _licensePlateController,
            hint: 'L 1234 AB',
            icon: Icons.pin_outlined,
            textCapitalization: TextCapitalization.characters,
            inputFormatters: [
              FilteringTextInputFormatter.allow(
                RegExp(r'[a-zA-Z0-9\- ]'),
              ),
            ],
            validator: _validateLicensePlate,
          ),
          _buildTextField(
            label: 'Vehicle Brand',
            controller: _vehicleBrandController,
            hint: 'Honda',
            icon: Icons.directions_car_outlined,
            textCapitalization: TextCapitalization.words,
            validator: _validateMinTwoChars,
          ),
          _buildTextField(
            label: 'Vehicle Model',
            controller: _vehicleModelController,
            hint: 'Vario 160',
            icon: Icons.commute_outlined,
            textCapitalization: TextCapitalization.words,
            validator: _validateMinTwoChars,
          ),
          _buildTextField(
            label: 'Vehicle Color',
            controller: _vehicleColorController,
            hint: 'Black',
            icon: Icons.palette_outlined,
            textCapitalization: TextCapitalization.words,
            validator: _validateMinTwoChars,
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            label: 'Complete Registration',
            onPressed: _isLoading ? null : _handleStep2Submit,
            isLoading: _isLoading,
            icon: Icons.app_registration_rounded,
          ),
          const SizedBox(height: 24),
          _buildLoginLink(),
        ],
      ),
    );
  }

  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        GestureDetector(
          onTap: _goToLogin,
          child: Text(
            'Login',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.bold,
              decoration: TextDecoration.underline,
              decorationColor: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleTypeDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Vehicle Type', style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedVehicleType,
            onChanged: (next) {
              if (next != null) {
                setState(() => _selectedVehicleType = next);
              }
            },
            items: const [
              DropdownMenuItem<String>(
                value: 'motorcycle',
                child: Text('motorcycle'),
              ),
              DropdownMenuItem<String>(
                value: 'car',
                child: Text('car'),
              ),
            ],
            decoration: _inputDecoration(
              hint: 'Select vehicle type',
              prefixIcon: Icons.two_wheeler_outlined,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Vehicle type is required';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLevelDropdown() {
    final levelsAsync = ref.watch(levelListProvider);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Level', style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          levelsAsync.when(
            data: (levels) => DropdownButtonFormField<Level>(
              value: _selectedLevel,
              hint: const Text('Select Level'),
              decoration: _inputDecoration(
                hint: 'Select Level',
                prefixIcon: Icons.star_outline,
              ),
              items: levels.map((level) {
                return DropdownMenuItem<Level>(
                  value: level,
                  child: Text(level.name),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  _selectedLevel = val;
                });
              },
              validator: (val) => val == null ? 'Level is required' : null,
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Text('Error loading levels: $e',
                style: const TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }

  Widget _buildRegionDropdowns() {
    final countriesAsync = ref.watch(countryListProvider);
    final provincesAsync = ref.watch(provinceListProvider);
    final districtsAsync = ref.watch(districtListProvider);
    final subdistrictsAsync = ref.watch(subdistrictListProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Country
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Country', style: AppTextStyles.labelLarge),
              const SizedBox(height: 8),
              countriesAsync.when(
                data: (countries) => DropdownButtonFormField<Region>(
                  value: _selectedCountry,
                  hint: const Text('Select Country'),
                  decoration: _inputDecoration(
                    hint: 'Select Country',
                    prefixIcon: Icons.public_outlined,
                  ),
                  items: countries.map((c) {
                    return DropdownMenuItem<Region>(
                      value: c,
                      child: Text(c.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedCountry = val;
                      _selectedProvince = null;
                      _selectedDistrict = null;
                      _selectedSubdistrict = null;
                    });
                    if (val != null) {
                      ref
                          .read(provinceListProvider.notifier)
                          .fetchProvinces(val.id);
                      ref.read(districtListProvider.notifier).clear();
                      ref.read(subdistrictListProvider.notifier).clear();
                    }
                  },
                  validator: (val) =>
                      val == null ? 'Country is required' : null,
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Text('Error loading countries: $e',
                    style: const TextStyle(color: AppColors.error)),
              ),
            ],
          ),
        ),

        // Province
        if (_selectedCountry != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Province', style: AppTextStyles.labelLarge),
                const SizedBox(height: 8),
                provincesAsync.when(
                  data: (provinces) => DropdownButtonFormField<Region>(
                    value: _selectedProvince,
                    hint: const Text('Select Province'),
                    decoration: _inputDecoration(
                      hint: 'Select Province',
                      prefixIcon: Icons.map_outlined,
                    ),
                    items: provinces.map((p) {
                      return DropdownMenuItem<Region>(
                        value: p,
                        child: Text(p.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedProvince = val;
                        _selectedDistrict = null;
                        _selectedSubdistrict = null;
                      });
                      if (val != null) {
                        ref
                            .read(districtListProvider.notifier)
                            .fetchDistricts(val.id);
                        ref.read(subdistrictListProvider.notifier).clear();
                      }
                    },
                    validator: (val) =>
                        val == null ? 'Province is required' : null,
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Text('Error loading provinces: $e',
                      style: const TextStyle(color: AppColors.error)),
                ),
              ],
            ),
          ),

        // District
        if (_selectedProvince != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('District / City', style: AppTextStyles.labelLarge),
                const SizedBox(height: 8),
                districtsAsync.when(
                  data: (districts) => DropdownButtonFormField<Region>(
                    value: _selectedDistrict,
                    hint: const Text('Select District'),
                    decoration: _inputDecoration(
                      hint: 'Select District',
                      prefixIcon: Icons.location_city_outlined,
                    ),
                    items: districts.map((d) {
                      return DropdownMenuItem<Region>(
                        value: d,
                        child: Text(d.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedDistrict = val;
                        _selectedSubdistrict = null;
                      });
                      if (val != null) {
                        ref
                            .read(subdistrictListProvider.notifier)
                            .fetchSubdistricts(val.id);
                      }
                    },
                    validator: (val) =>
                        val == null ? 'District is required' : null,
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Text('Error loading districts: $e',
                      style: const TextStyle(color: AppColors.error)),
                ),
              ],
            ),
          ),

        // Subdistrict
        if (_selectedDistrict != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Subdistrict', style: AppTextStyles.labelLarge),
                const SizedBox(height: 8),
                subdistrictsAsync.when(
                  data: (subdistricts) => DropdownButtonFormField<Region>(
                    value: _selectedSubdistrict,
                    hint: const Text('Select Subdistrict'),
                    decoration: _inputDecoration(
                      hint: 'Select Subdistrict',
                      prefixIcon: Icons.location_on_outlined,
                    ),
                    items: subdistricts.map((s) {
                      return DropdownMenuItem<Region>(
                        value: s,
                        child: Text(s.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedSubdistrict = val;
                      });
                    },
                    validator: (val) =>
                        val == null ? 'Subdistrict is required' : null,
                  ),
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, st) => Text('Error loading subdistricts: $e',
                      style: const TextStyle(color: AppColors.error)),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildGenderDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Gender', style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _selectedGender,
            hint: const Text('Select Gender'),
            decoration: _inputDecoration(
              hint: 'Select Gender',
              prefixIcon: Icons.wc_outlined,
            ),
            items: const [
              DropdownMenuItem(value: 'male', child: Text('Male')),
              DropdownMenuItem(value: 'female', child: Text('Female')),
            ],
            onChanged: (val) {
              setState(() {
                _selectedGender = val;
              });
            },
            validator: (val) => val == null ? 'Gender is required' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildBirthDatePicker() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Birth Date', style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedBirthDate ??
                    DateTime.now().subtract(const Duration(days: 365 * 18)),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() {
                  _selectedBirthDate = picked;
                  _birthDateController.text =
                      picked.toIso8601String().split('T')[0];
                });
              }
            },
            child: IgnorePointer(
              child: TextFormField(
                controller: _birthDateController,
                decoration: _inputDecoration(
                  hint: 'YYYY-MM-DD',
                  prefixIcon: Icons.calendar_today_outlined,
                ),
                validator: (val) {
                  if (val == null || val.isEmpty)
                    return 'Birth date is required';
                  return null;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextCapitalization textCapitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            textCapitalization: textCapitalization,
            inputFormatters: inputFormatters,
            keyboardType: keyboardType,
            validator: validator,
            decoration: _inputDecoration(
              hint: hint,
              prefixIcon: icon,
            ),
          ),
        ],
      ),
    );
  }

  String? _validateEmail(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(text)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? _validateLicensePlate(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'License plate is required';
    }

    if (text.length < 3 || text.length > 12) {
      return 'License plate must be 3-12 characters';
    }

    final pattern = RegExp(r'^[A-Z0-9\- ]+$');
    if (!pattern.hasMatch(text.toUpperCase())) {
      return 'Use only A-Z, 0-9, space, or hyphen';
    }

    return null;
  }

  String? _validateMinTwoChars(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'This field is required';
    }
    if (text.length < 2) {
      return 'Must be at least 2 characters';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Phone number is required';
    }
    if (text.length < 9 || text.length > 15) {
      return 'Enter a valid phone number (9-15 digits)';
    }
    if (!RegExp(r'^[0-9+]+$').hasMatch(text)) {
      return 'Use only numbers and +';
    }
    return null;
  }

  String? _validateNIK(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'NIK is required';
    }
    if (text.length != 16) {
      return 'NIK must be exactly 16 digits';
    }
    if (!RegExp(r'^[0-9]+$').hasMatch(text)) {
      return 'NIK must contain only numbers';
    }
    return null;
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(prefixIcon, color: AppColors.textTertiary, size: 22),
      filled: true,
      fillColor: AppColors.surface,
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

  Widget _buildPasswordField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggleVisibility,
    required String? Function(String?) validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.labelLarge),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            obscureText: obscureText,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: const Icon(Icons.lock_outline,
                  color: AppColors.textTertiary, size: 22),
              suffixIcon: IconButton(
                icon: Icon(
                  obscureText ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.textTertiary,
                  size: 22,
                ),
                onPressed: onToggleVisibility,
              ),
              filled: true,
              fillColor: AppColors.surface,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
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
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.error),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.error, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
