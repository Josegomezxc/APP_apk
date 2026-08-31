import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../config/theme.dart';
import '../providers/auth_provider.dart';

class PinScreen extends StatefulWidget {
  const PinScreen({super.key});

  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String _pin = '';
  String _pinConfirm = '';
  final _nombreController = TextEditingController();
  final _negocioController = TextEditingController();
  int _step = 0; // 0: PIN, 1: confirmar PIN, 2: datos negocio

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().verificarAdminExistente();
    });
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _negocioController.dispose();
    super.dispose();
  }

  void _agregarDigito(String digito) {
    if (_pin.length < 4) {
      setState(() => _pin += digito);
      if (_pin.length == 4) {
        _verificarPin();
      }
    }
  }

  void _eliminarDigito() {
    if (_pin.isNotEmpty) {
      setState(() => _pin = _pin.substring(0, _pin.length - 1));
    }
  }

  Future<void> _verificarPin() async {
    final authProvider = context.read<AuthProvider>();

    if (!authProvider.adminExists) {
      // Primera vez - configurar PIN
      if (_step == 0) {
        setState(() {
          _pinConfirm = _pin;
          _pin = '';
          _step = 1;
        });
      } else if (_step == 1) {
        if (_pin == _pinConfirm) {
          setState(() => _step = 2);
        } else {
          _mostrarError('Los PINs no coinciden');
          setState(() {
            _pin = '';
            _step = 0;
          });
        }
      }
    } else {
      // Verificar PIN existente
      final esValido = await authProvider.verificarPin(_pin);
      if (esValido && mounted) {
        context.go('/');
      } else if (mounted) {
        _mostrarError(authProvider.error ?? 'PIN incorrecto');
        setState(() => _pin = '');
      }
    }
  }

  Future<void> _crearAdmin() async {
    if (_nombreController.text.trim().isEmpty ||
        _negocioController.text.trim().isEmpty) {
      _mostrarError('Por favor completa todos los campos');
      return;
    }

    final authProvider = context.read<AuthProvider>();
    await authProvider.crearAdmin(
      pin: _pinConfirm,
      nombre: _nombreController.text.trim(),
      negocioNombre: _negocioController.text.trim(),
    );

    if (authProvider.isAuthenticated && mounted) {
      context.go('/');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(mensaje)),
          ],
        ),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isFirstSetup = !authProvider.adminExists;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primaryDark,
              Color(0xFF1E3A8A),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo / Icono
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.storefront_rounded,
                      size: 44,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'NachoPOS',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _getTitle(authProvider),
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Indicador de pasos si es primer registro
                  if (isFirstSetup) ...[
                    _buildStepIndicator(),
                    const SizedBox(height: 24),
                  ],

                  // Mensaje de Error
                  if (authProvider.error != null) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.danger.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        authProvider.error!,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Vista dinámica según el paso
                  if (_step == 2 && isFirstSetup) ...[
                    _buildFormularioNegocioCard(),
                  ] else ...[
                    _buildPinDots(),
                    const SizedBox(height: 32),
                    _buildKeypad(),
                  ],

                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        final isActive = index == _step;
        final isCompleted = index < _step;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: isActive ? 28 : 10,
          height: 10,
          decoration: BoxDecoration(
            color: isCompleted
                ? AppColors.success
                : isActive
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(5),
          ),
        );
      }),
    );
  }

  String _getTitle(AuthProvider auth) {
    if (!auth.adminExists) {
      switch (_step) {
        case 0:
          return 'Paso 1: Crea tu PIN de 4 dígitos';
        case 1:
          return 'Paso 2: Confirma tu PIN de acceso';
        case 2:
          return 'Paso 3: Configura los datos de tu negocio';
        default:
          return '';
      }
    }
    return 'Ingresa tu PIN de acceso';
  }

  Widget _buildPinDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isFilled = index < _pin.length;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: isFilled ? Colors.white : Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: isFilled ? Colors.white : Colors.white.withValues(alpha: 0.4),
              width: 2,
            ),
            boxShadow: isFilled
                ? [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.4),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ]
                : [],
          ),
        );
      }),
    );
  }

  Widget _buildKeypad() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        children: [
          for (var row in [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
            ['', '0', '⌫'],
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: row.map((digit) {
                  if (digit.isEmpty) return const SizedBox(width: 72, height: 72);
                  return _buildKey(digit);
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildKey(String digit) {
    final isDelete = digit == '⌫';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          if (isDelete) {
            _eliminarDigito();
          } else {
            _agregarDigito(digit);
          }
        },
        borderRadius: BorderRadius.circular(36),
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: isDelete
                ? AppColors.danger.withValues(alpha: 0.2)
                : Colors.white.withValues(alpha: 0.12),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: Center(
            child: Text(
              digit,
              style: TextStyle(
                fontSize: isDelete ? 22 : 26,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormularioNegocioCard() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 400),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            '¡Bienvenido a NachoPOS!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          const Text(
            'Ingresa tus datos para personalizar tu punto de venta.',
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Campo Tu Nombre
          TextField(
            controller: _nombreController,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Tu Nombre Completo',
              hintText: 'Ej. María Pérez',
              labelStyle: const TextStyle(color: AppColors.textSecondary),
              prefixIcon: const Icon(Icons.person_outline, color: AppColors.primary),
              filled: true,
              fillColor: Colors.grey.shade50,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Campo Nombre de la tienda
          TextField(
            controller: _negocioController,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              labelText: 'Nombre de tu Tienda o Negocio',
              hintText: 'Ej. Abarrotes El Chavo',
              labelStyle: const TextStyle(color: AppColors.textSecondary),
              prefixIcon: const Icon(Icons.storefront_outlined, color: AppColors.primary),
              filled: true,
              fillColor: Colors.grey.shade50,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.divider),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Botón Comenzar
          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _crearAdmin,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Text(
                'Comenzar Ahora',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              label: const Icon(Icons.arrow_forward_rounded, size: 20),
            ),
          ),
          const SizedBox(height: 12),

          // Botón Regresar
          TextButton(
            onPressed: () {
              setState(() {
                _step = 0;
                _pin = '';
                _pinConfirm = '';
              });
            },
            child: const Text(
              'Regresar y cambiar PIN',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
