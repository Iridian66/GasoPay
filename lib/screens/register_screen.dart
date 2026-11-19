
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Colores compartidos con LoginScreen
  static const Color navy = Color(0xFF173C55);
  static const Color background = Color(0xFFF3F5F7);
  static const Color darkText = Color(0xFF172D3D);
  static const Color secondaryText = Color(0xFF637381);
  static const Color errorColor = Color(0xFFD32F2F);

  // Controladores de los campos
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _paternalSurnameController =
      TextEditingController();
  final TextEditingController _maternalSurnameController =
      TextEditingController();
  final TextEditingController _curpController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _confirmPinController =
      TextEditingController();

  // Control del desplazamiento vertical
  final ScrollController _scrollController = ScrollController();

  // Control del foco de cada campo
  final Map<String, FocusNode> _focusNodes = {
    'name': FocusNode(),
    'paternal': FocusNode(),
    'maternal': FocusNode(),
    'curp': FocusNode(),
    'email': FocusNode(),
    'password': FocusNode(),
    'confirmPassword': FocusNode(),
    'pin': FocusNode(),
    'confirmPin': FocusNode(),
  };

  // Referencias para localizar cada campo en pantalla
  final Map<String, GlobalKey> _fieldKeys = {
    'name': GlobalKey(),
    'paternal': GlobalKey(),
    'maternal': GlobalKey(),
    'curp': GlobalKey(),
    'email': GlobalKey(),
    'password': GlobalKey(),
    'confirmPassword': GlobalKey(),
    'pin': GlobalKey(),
    'confirmPin': GlobalKey(),
    'privacy': GlobalKey(),
    'terms': GlobalKey(),
  };

  // Almacena los mensajes de error
  final Map<String, String?> _errors = {};

  // Control de visibilidad de contraseñas
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  // Aceptación de documentos
  bool _acceptedPrivacy = false;
  bool _acceptedTerms = false;

  // Indica si el usuario ya intentó registrarse
  bool _submitted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _paternalSurnameController.dispose();
    _maternalSurnameController.dispose();
    _curpController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pinController.dispose();
    _confirmPinController.dispose();

    _scrollController.dispose();

    for (final node in _focusNodes.values) {
      node.dispose();
    }

    super.dispose();
  }

  // Requisitos de contraseña en tiempo real
  bool get _hasMinLength =>
      _passwordController.text.length >= 8;

  bool get _hasUppercase =>
      RegExp(r'[A-Z]').hasMatch(_passwordController.text);

  bool get _hasLowercase =>
      RegExp(r'[a-z]').hasMatch(_passwordController.text);

  bool get _hasNumber =>
      RegExp(r'[0-9]').hasMatch(_passwordController.text);

  bool get _hasSpecialCharacter =>
      RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\[\];`~]')
          .hasMatch(_passwordController.text);

  bool get _passwordIsValid =>
      _hasMinLength &&
      _hasUppercase &&
      _hasLowercase &&
      _hasNumber &&
      _hasSpecialCharacter;

  bool get _passwordsMatch =>
      _passwordController.text.isNotEmpty &&
      _passwordController.text == _confirmPasswordController.text;

  bool get _pinsMatch =>
      _pinController.text.isNotEmpty &&
      _pinController.text == _confirmPinController.text;

  // Validación individual de cada campo
  String? _validateField(String field) {
    switch (field) {
      case 'name':
        if (_nameController.text.trim().isEmpty) {
          return 'Ingresa tu nombre.';
        }
        break;

      case 'paternal':
        if (_paternalSurnameController.text.trim().isEmpty) {
          return 'Ingresa tu apellido paterno.';
        }
        break;

      case 'maternal':
        if (_maternalSurnameController.text.trim().isEmpty) {
          return 'Ingresa tu apellido materno.';
        }
        break;

      case 'curp':
        final curp = _curpController.text.trim().toUpperCase();

        final curpPattern = RegExp(
          r'^[A-Z][AEIOUX][A-Z]{2}\d{2}'
          r'(0[1-9]|1[0-2])'
          r'(0[1-9]|[12]\d|3[01])'
          r'[HM][A-Z]{2}'
          r'[B-DF-HJ-NP-TV-Z]{3}'
          r'[A-Z0-9]\d$',
        );

        if (curp.isEmpty) {
          return 'Ingresa tu CURP.';
        }

        if (!curpPattern.hasMatch(curp)) {
          return 'Verifica el formato de tu CURP.';
        }
        break;

      case 'email':
        final email = _emailController.text.trim();

        if (email.isEmpty) {
          return 'Ingresa tu correo electrónico.';
        }

        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
            .hasMatch(email)) {
          return 'Ingresa un correo electrónico válido.';
        }
        break;

      case 'password':
        if (_passwordController.text.isEmpty) {
          return 'Crea una contraseña.';
        }

        if (!_passwordIsValid) {
          return 'Tu contraseña todavía no cumple los requisitos.';
        }
        break;

      case 'confirmPassword':
        if (_confirmPasswordController.text.isEmpty) {
          return 'Confirma tu contraseña.';
        }

        if (!_passwordsMatch) {
          return 'Las contraseñas no coinciden.';
        }
        break;

      case 'pin':
        if (_pinController.text.length != 4) {
          return 'El NIP debe tener exactamente 4 dígitos.';
        }
        break;

      case 'confirmPin':
        if (_confirmPinController.text.isEmpty) {
          return 'Confirma tu NIP.';
        }

        if (!_pinsMatch) {
          return 'Los NIP no coinciden.';
        }
        break;
    }

    return null;
  }

  // Actualiza el error mientras el usuario corrige un campo
  void _handleFieldChanged(String field) {
    // La contraseña actualiza sus indicadores siempre.
    // Los mensajes de error aparecen después del primer intento.
    if (field == 'password') {
      setState(() {
        if (_submitted || _errors.containsKey('password')) {
          _errors['password'] = _validateField('password');
        }

        if (_submitted || _errors.containsKey('confirmPassword')) {
          _errors['confirmPassword'] =
              _validateField('confirmPassword');
        }
      });
      return;
    }

    setState(() {
      if (_submitted || _errors.containsKey(field)) {
        _errors[field] = _validateField(field);
      }

      if (field == 'confirmPassword') {
        _errors[field] = _validateField(field);
      }

      if (field == 'pin' &&
          (_submitted || _errors.containsKey('confirmPin'))) {
        _errors['confirmPin'] = _validateField('confirmPin');
      }

      if (field == 'confirmPin') {
        _errors[field] = _validateField(field);
      }
    });
  }

  // Revisa todos los campos y localiza el primero incorrecto
  void _validateAndFocus() {
    _submitted = true;

    final fields = [
      'name',
      'paternal',
      'maternal',
      'curp',
      'email',
      'password',
      'confirmPassword',
      'pin',
      'confirmPin',
    ];

    setState(() {
      for (final field in fields) {
        _errors[field] = _validateField(field);
      }

      _errors['privacy'] =
          _acceptedPrivacy ? null : 'Debes aceptar el aviso de privacidad.';

      _errors['terms'] =
          _acceptedTerms ? null : 'Debes aceptar los términos y condiciones.';
    });

    // Busca el primer error respetando el orden del formulario.
    String? firstError;

    for (final field in fields) {
      if (_errors[field] != null) {
        firstError = field;
        break;
      }
    }

    // Si los campos están bien, revisa las casillas legales.
    firstError ??= !_acceptedPrivacy ? 'privacy' : null;
    firstError ??= !_acceptedTerms ? 'terms' : null;

    if (firstError == null) {
      // Aquí conectaremos posteriormente el registro con Firebase.
      return;
    }

    // Desplaza la pantalla hasta el primer error.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final targetContext = _fieldKeys[firstError]?.currentContext;

      if (targetContext != null) {
        await Scrollable.ensureVisible(
          targetContext,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOut,
          alignment: 0.15,
        );
      }

      // Coloca el cursor en el campo incorrecto.
      final focusNode = _focusNodes[firstError];

      if (focusNode != null) {
        focusNode.requestFocus();
      }
    });
  }

  // Campo reutilizable con errores visuales
  Widget _buildTextField({
    required String id,
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.none,
    List<TextInputFormatter>? inputFormatters,
    Widget? suffixIcon,
    IconData? prefixIcon,
    bool obscureText = false,
    String? helperText,
  }) {
    final errorText = _errors[id];

    return KeyedSubtree(
      key: _fieldKeys[id],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFF263C4B),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: controller,
            focusNode: _focusNodes[id],
            keyboardType: keyboardType,
            textCapitalization: capitalization,
            inputFormatters: inputFormatters,
            obscureText: obscureText,
            onChanged: (_) => _handleFieldChanged(id),
            style: const TextStyle(
              color: darkText,
              fontSize: 15,
            ),
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon)
                  : null,
              suffixIcon: suffixIcon,
              helperText: errorText == null ? helperText : null,
              errorText: errorText,
              border: const OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color: errorText == null
                      ? Colors.grey
                      : errorColor,
                ),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: navy,
                  width: 1.5,
                ),
              ),
              errorBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: errorColor,
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: const OutlineInputBorder(
                borderSide: BorderSide(
                  color: errorColor,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Indicadores de requisitos de contraseña
  Widget _buildPasswordRequirement(String text, bool isValid) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 17,
            height: 17,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isValid
                  ? const Color(0xFF2E8B68)
                  : Colors.white,
              border: Border.all(
                color: isValid
                    ? const Color(0xFF2E8B68)
                    : const Color(0xFFD1D9DF),
              ),
            ),
            child: isValid
                ? const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 12,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: isValid
                  ? const Color(0xFF2E8B68)
                  : secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  // Títulos de las secciones
  Widget _buildSectionTitle(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: navy,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: const TextStyle(
            fontSize: 13,
            color: secondaryText,
          ),
        ),
      ],
    );
  }

  // Casillas de aceptación legal
  Widget _buildLegalCheckbox({
    required String id,
    required bool value,
    required ValueChanged<bool?> onChanged,
    required String text,
    required String linkText,
  }) {
    final errorText = _errors[id];

    return KeyedSubtree(
      key: _fieldKeys[id],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 25,
                height: 25,
                child: Checkbox(
                  value: value,
                  onChanged: onChanged,
                  activeColor: navy,
                  side: BorderSide(
                    color: errorText == null
                        ? Colors.grey
                        : errorColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        color: secondaryText,
                        fontSize: 13,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(text: text),
                        TextSpan(
                          text: linkText,
                          style: const TextStyle(
                            color: navy,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.only(left: 33, top: 4),
              child: Text(
                errorText,
                style: const TextStyle(
                  color: errorColor,
                  fontSize: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          physics: const ClampingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ENCABEZADO IGUAL AL LOGIN

                Row(
                  children: [
                    const Icon(
                      Icons.local_gas_station,
                      size: 35,
                      color: navy,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'GASOPAY',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const Spacer(),

                    // Bandera mexicana
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: SizedBox(
                        width: 39,
                        height: 25,
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                color: const Color(0xFF006847),
                              ),
                            ),
                            Expanded(
                              child: Container(color: Colors.white),
                            ),
                            Expanded(
                              child: Container(
                                color: const Color(0xFFCE1126),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 45),

                // TÍTULO
                const Text(
                  'Crea tu cuenta',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: darkText,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Regístrate para comenzar a utilizar GasoPay.',
                  style: TextStyle(
                    fontSize: 15,
                    color: secondaryText,
                  ),
                ),

                const SizedBox(height: 35),

                // DATOS PERSONALES
                _buildSectionTitle(
                  'Datos personales',
                  'Ingresa tus datos personales.',
                ),

                const SizedBox(height: 22),

                _buildTextField(
                  id: 'name',
                  label: 'Nombre(s)',
                  hint: 'Ej. MARÍA FERNANDA',
                  controller: _nameController,
                  capitalization: TextCapitalization.characters,
                  prefixIcon: Icons.person_outline,
                  inputFormatters: [
                    UpperCaseTextFormatter(),
                  ],
                ),

                const SizedBox(height: 22),

                _buildTextField(
                  id: 'paternal',
                  label: 'Apellido paterno',
                  hint: 'Ingresa tu apellido paterno',
                  controller: _paternalSurnameController,
                  capitalization: TextCapitalization.characters,
                  prefixIcon: Icons.person_outline,
                  inputFormatters: [
                    UpperCaseTextFormatter(),
                  ],
                ),

                const SizedBox(height: 22),

                _buildTextField(
                  id: 'maternal',
                  label: 'Apellido materno',
                  hint: 'Ingresa tu apellido materno',
                  controller: _maternalSurnameController,
                  capitalization: TextCapitalization.characters,
                  prefixIcon: Icons.person_outline,
                  inputFormatters: [
                    UpperCaseTextFormatter(),
                  ],
                ),

                const SizedBox(height: 22),

                _buildTextField(
                  id: 'curp',
                  label: 'CURP',
                  hint: 'Ingresa tu CURP',
                  controller: _curpController,
                  capitalization: TextCapitalization.characters,
                  prefixIcon: Icons.badge_outlined,
                  helperText: 'Debe contener 18 caracteres.',
                  inputFormatters: [
                    UpperCaseTextFormatter(),
                    FilteringTextInputFormatter.allow(
                      RegExp(r'[A-Za-z0-9]'),
                    ),
                    LengthLimitingTextInputFormatter(18),
                  ],
                ),

                const SizedBox(height: 35),

                // DATOS DE ACCESO
                _buildSectionTitle(
                  'Datos de acceso',
                  'Utiliza estos datos para ingresar a tu cuenta.',
                ),

                const SizedBox(height: 22),

                _buildTextField(
                  id: 'email',
                  label: 'Correo electrónico',
                  hint: 'nombre@correo.com',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                ),

                const SizedBox(height: 22),

                _buildTextField(
                  id: 'password',
                  label: 'Contraseña',
                  hint: 'Crea una contraseña segura',
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  prefixIcon: Icons.lock_outline,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 15),

                // REQUISITOS DINÁMICOS
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF0F4),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tu contraseña debe contener:',
                        style: TextStyle(
                          color: darkText,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 12),

                      _buildPasswordRequirement(
                        'Mínimo 8 caracteres',
                        _hasMinLength,
                      ),

                      _buildPasswordRequirement(
                        'Al menos una letra mayúscula',
                        _hasUppercase,
                      ),

                      _buildPasswordRequirement(
                        'Al menos una letra minúscula',
                        _hasLowercase,
                      ),

                      _buildPasswordRequirement(
                        'Al menos un número',
                        _hasNumber,
                      ),

                      _buildPasswordRequirement(
                        'Al menos un carácter especial',
                        _hasSpecialCharacter,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                _buildTextField(
                  id: 'confirmPassword',
                  label: 'Confirmar contraseña',
                  hint: 'Escribe nuevamente tu contraseña',
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirmPassword,
                  prefixIcon: Icons.lock_outline,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirmPassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureConfirmPassword =
                            !_obscureConfirmPassword;
                      });
                    },
                  ),
                ),

                const SizedBox(height: 35),

                // SEGURIDAD DE PAGOS
                _buildSectionTitle(
                  'Seguridad de pagos',
                  'Crea un NIP para autorizar tus pagos.',
                ),

                const SizedBox(height: 22),

                _buildTextField(
                  id: 'pin',
                  label: 'NIP de 4 dígitos',
                  hint: '••••',
                  controller: _pinController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  prefixIcon: Icons.pin_outlined,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                ),

                const SizedBox(height: 22),

                _buildTextField(
                  id: 'confirmPin',
                  label: 'Confirmar NIP',
                  hint: '••••',
                  controller: _confirmPinController,
                  keyboardType: TextInputType.number,
                  obscureText: true,
                  prefixIcon: Icons.pin_outlined,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                ),

                const SizedBox(height: 35),

                // AVISOS LEGALES
                _buildSectionTitle(
                  'Avisos y condiciones',
                  'Revisa la información antes de continuar.',
                ),

                const SizedBox(height: 15),

                _buildLegalCheckbox(
                  id: 'privacy',
                  value: _acceptedPrivacy,
                  onChanged: (value) {
                    setState(() {
                      _acceptedPrivacy = value ?? false;
                      _errors['privacy'] =
                          _acceptedPrivacy ? null :
                          'Debes aceptar el aviso de privacidad.';
                    });
                  },
                  text: 'He leído y acepto el ',
                  linkText: 'Aviso de privacidad.',
                ),

                const SizedBox(height: 12),

                _buildLegalCheckbox(
                  id: 'terms',
                  value: _acceptedTerms,
                  onChanged: (value) {
                    setState(() {
                      _acceptedTerms = value ?? false;
                      _errors['terms'] =
                          _acceptedTerms ? null :
                          'Debes aceptar los términos y condiciones.';
                    });
                  },
                  text: 'Acepto los ',
                  linkText: 'Términos y condiciones.',
                ),

                const SizedBox(height: 30),

                // BOTÓN CREAR CUENTA
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _validateAndFocus,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      foregroundColor: Colors.white,
                      shape: const RoundedRectangleBorder(),
                    ),
                    child: const Text(
                      'CREAR CUENTA',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // VOLVER AL LOGIN
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('¿Ya tienes una cuenta?'),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Inicia sesión'),
                    ),
                  ],
                ),

                const SizedBox(height: 40),

                // PIE DE PÁGINA
                const Center(
                  child: Text(
                    'GASOPAY · Plataforma digital',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF84929D),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Convierte automáticamente los caracteres a mayúsculas
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
