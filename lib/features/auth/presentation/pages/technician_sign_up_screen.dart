import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/utils/validators.dart';
import 'package:fix_it/core/utils/app_routes.dart';
import '../bloc/technician_sign_up/technician_sign_up_bloc.dart';
import 'package:fix_it/core/utils/bloc_utils.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import 'package:fix_it/l10n/app_localizations.dart';

/// TechnicianSignUpScreen
///
/// Business Rules:
/// - Collects technician-specific registration details (profession,
///   contact info, portfolio) and validates inputs.
/// - On successful registration the user is navigated to the home screen.
///
/// Dependencies:
/// - Uses [TechnicianSignUpBloc] to submit registrations and handle errors.

class TechnicianSignUpScreen extends StatefulWidget {
  const TechnicianSignUpScreen({super.key});

  @override
  State<TechnicianSignUpScreen> createState() => _TechnicianSignUpScreenState();
}

class _TechnicianSignUpScreenState extends State<TechnicianSignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _professionController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms = false;
  String? _selectedProfession;

  /// dispose
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)

  @override

  /// dispose
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _professionController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// build
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)

  @override

  /// build
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    // ignore: no_leading_underscores_for_local_identifiers
    final List<String> _professions = [
      l10n.profession_electrician,
      l10n.profession_plumber,
      l10n.profession_carpenter,
      l10n.profession_painter,
      l10n.profession_ac,
      l10n.profession_appliance,
      l10n.profession_electronics,
      l10n.profession_cleaning,
      l10n.profession_gardener,
      l10n.profession_decorator,
      l10n.profession_tiler,
      l10n.profession_blacksmith,
      l10n.profession_glazier,
      l10n.profession_roofer,
      l10n.profession_mechanic,
      l10n.profession_phone_technician,
      l10n.profession_furniture,
      l10n.other,
    ];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: theme.primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.createTechnicianAccount,
          style: GoogleFonts.cairo(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF2D3748),
          ),
        ),
        centerTitle: true,
      ),
      body: BlocConsumer<TechnicianSignUpBloc, TechnicianSignUpState>(
        listener: (context, state) {
          if (state is TechnicianSignUpSuccess) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.home,
              (route) => false,
            );
          } else if (state is TechnicianSignUpError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 20),

                    // Welcome text
                    Column(
                      children: [
                        Container(
                          height: 80,
                          width: 80,
                          decoration: BoxDecoration(
                            color: theme.primaryColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.engineering,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          l10n.welcomeTechnician,
                          style: GoogleFonts.cairo(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.fillYourProfessionalInfo,
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            color: const Color(0xFF718096),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Form fields
                    CustomTextField(
                      controller: _nameController,
                      label: l10n.fullName,
                      hintText: l10n.enterYourFullName,
                      keyboardType: TextInputType.name,
                      prefixIcon: Icons.person_outline,
                      validator: Validators.validateName,
                    ),

                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _emailController,
                      label: l10n.emailLabel,
                      hintText: l10n.emailHint,
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: Icons.email_outlined,
                      validator: Validators.validateEmail,
                    ),

                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _phoneController,
                      label: l10n.phoneNumber,
                      hintText: l10n.enterYourPhoneNumber,
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone_outlined,
                      validator: Validators.validatePhone,
                    ),

                    const SizedBox(height: 16),

                    // Profession dropdown
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.profession,
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF2D3748),
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedProfession,
                          decoration: InputDecoration(
                            hintText: l10n.selectYourProfession,
                            prefixIcon: const Icon(Icons.work_outline),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: theme.primaryColor),
                            ),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          items: _professions.map((profession) {
                            return DropdownMenuItem(
                              value: profession,
                              child: Text(
                                profession,
                                style: GoogleFonts.cairo(),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedProfession = value;
                              if (value == l10n.other) {
                                _professionController.clear();
                              } else {
                                _professionController.text = value ?? '';
                              }
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.pleaseSelectProfession;
                            }
                            return null;
                          },
                        ),
                      ],
                    ),

                    // Show custom profession field if "أخرى" is selected
                    if (_selectedProfession == l10n.other) ...[
                      const SizedBox(height: 16),
                      CustomTextField(
                        controller: _professionController,
                        label: l10n.specifyYourProfession,
                        hintText: l10n.enterYourProfession,
                        prefixIcon: Icons.work_outline,
                        validator: (value) {
                          if (_selectedProfession == l10n.other &&
                              (value == null || value.isEmpty)) {
                            return l10n.pleaseSpecifyProfession;
                          }
                          return null;
                        },
                      ),
                    ],

                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _passwordController,
                      label: l10n.passwordLabel,
                      hintText: l10n.passwordHint,
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscurePassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: const Color(0xFF718096),
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      validator: Validators.validatePassword,
                    ),

                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _confirmPasswordController,
                      label: l10n.confirmPassword,
                      hintText: l10n.reEnterYourPassword,
                      prefixIcon: Icons.lock_outline,
                      obscureText: _obscureConfirmPassword,
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: const Color(0xFF718096),
                        ),
                        onPressed: () {
                          setState(() {
                            _obscureConfirmPassword = !_obscureConfirmPassword;
                          });
                        },
                      ),
                      validator: (value) {
                        if (value != _passwordController.text) {
                          return l10n.passwordsDoNotMatch;
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    // Terms and conditions
                    Row(
                      children: [
                        Checkbox(
                          value: _acceptTerms,
                          onChanged: (value) {
                            setState(() {
                              _acceptTerms = value ?? false;
                            });
                          },
                          // Intentionally not setting a custom fillColor here to avoid
                          // depending on deprecated MaterialStateProperty layers.
                        ),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _acceptTerms = !_acceptTerms;
                              });
                            },
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: l10n.iAgreeTo,
                                    style: GoogleFonts.cairo(
                                      fontSize: 14,
                                      color: const Color(0xFF718096),
                                    ),
                                  ),
                                  TextSpan(
                                    text: l10n.termsAndConditions,
                                    style: GoogleFonts.cairo(
                                      fontSize: 14,
                                      color: theme.primaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  TextSpan(
                                    text: l10n.and,
                                    style: GoogleFonts.cairo(
                                      fontSize: 14,
                                      color: const Color(0xFF718096),
                                    ),
                                  ),
                                  TextSpan(
                                    text: l10n.privacyPolicy,
                                    style: GoogleFonts.cairo(
                                      fontSize: 14,
                                      color: theme.primaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Sign up button
                    CustomButton(
                      text: l10n.createAccount,
                      isLoading: state is TechnicianSignUpLoading,
                      onPressed: _acceptTerms ? _signUp : null,
                    ),

                    const SizedBox(height: 24),

                    // Login link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          l10n.alreadyHaveAnAccount,
                          style: GoogleFonts.cairo(
                            fontSize: 14,
                            color: const Color(0xFF718096),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pushReplacementNamed(
                            context,
                            AppRoutes.signIn,
                          ),
                          child: Text(
                            l10n.signIn,
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: theme.primaryColor,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _signUp() {
    final l10n = AppLocalizations.of(context)!;
    if (_formKey.currentState!.validate()) {
      safeAddEvent<TechnicianSignUpBloc>(
        context,
        TechnicianSignUpSubmitted(
          fullName: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text,
          phoneNumber: _phoneController.text.trim(),
          profession: _selectedProfession == l10n.other
              ? _professionController.text.trim()
              : _selectedProfession ?? '',
        ),
      );
    }
  }
}
