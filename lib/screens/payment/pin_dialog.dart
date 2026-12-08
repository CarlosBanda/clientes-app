import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class PinDialog extends StatefulWidget {
  final String title;
  final String subtitle;
  final VoidCallback onSuccess;

  const PinDialog({
    super.key,
    this.title = 'Ingresa tu PIN',
    this.subtitle = 'Confirma tu PIN de seguridad para continuar',
    required this.onSuccess,
  });

  /// Muestra el diálogo de PIN. Retorna true si el PIN es correcto.
  static Future<bool> show(
    BuildContext context, {
    String title = 'Ingresa tu PIN',
    String subtitle = 'Confirma tu PIN de seguridad para continuar',
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => PinDialog(
        title: title,
        subtitle: subtitle,
        onSuccess: () => Navigator.pop(ctx, true),
      ),
    );
    return result ?? false;
  }

  @override
  State<PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<PinDialog> {
  final List<TextEditingController> _controllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());
  String _error = '';
  int _attempts = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final n in _focusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _pin => _controllers.map((c) => c.text).join();

  void _validatePin() {
    final pin = _pin;
    if (pin.length < 4) {
      setState(() => _error = 'Ingresa los 4 dígitos');
      return;
    }

    final authProvider = context.read<AuthProvider>();

    if (authProvider.validatePin(pin)) {
      widget.onSuccess();
    } else {
      _attempts++;
      setState(() {
        _error = _attempts >= 3
            ? 'Demasiados intentos fallidos'
            : 'PIN incorrecto. Intento $_attempts/3';
      });

      // Limpiar campos
      for (final c in _controllers) {
        c.clear();
      }
      _focusNodes[0].requestFocus();

      if (_attempts >= 3) {
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) Navigator.pop(context, false);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.lock_outlined,
              size: 32,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            widget.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            widget.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600], fontSize: 13),
          ),
          const SizedBox(height: 24),

          // Campos PIN
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(4, (index) {
              return SizedBox(
                width: 50,
                height: 55,
                child: TextFormField(
                  controller: _controllers[index],
                  focusNode: _focusNodes[index],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 1,
                  obscureText: true,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color: Theme.of(context).primaryColor,
                        width: 2,
                      ),
                    ),
                  ),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    if (value.isNotEmpty && index < 3) {
                      _focusNodes[index + 1].requestFocus();
                    }
                    if (value.isEmpty && index > 0) {
                      _focusNodes[index - 1].requestFocus();
                    }
                    // Auto-validar cuando se completan los 4 dígitos
                    if (_pin.length == 4) {
                      _validatePin();
                    }
                  },
                ),
              );
            }),
          ),

          if (_error.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              _error,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _validatePin,
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}

/// Pantalla para configurar un nuevo PIN
class SetPinScreen extends StatefulWidget {
  const SetPinScreen({super.key});

  @override
  State<SetPinScreen> createState() => _SetPinScreenState();
}

class _SetPinScreenState extends State<SetPinScreen> {
  final List<TextEditingController> _pinControllers =
      List.generate(4, (_) => TextEditingController());
  final List<TextEditingController> _confirmControllers =
      List.generate(4, (_) => TextEditingController());
  final List<FocusNode> _pinFocusNodes = List.generate(4, (_) => FocusNode());
  final List<FocusNode> _confirmFocusNodes =
      List.generate(4, (_) => FocusNode());
  String _error = '';
  bool _isConfirmStep = false;

  @override
  void dispose() {
    for (final c in [..._pinControllers, ..._confirmControllers]) {
      c.dispose();
    }
    for (final n in [..._pinFocusNodes, ..._confirmFocusNodes]) {
      n.dispose();
    }
    super.dispose();
  }

  String get _pin => _pinControllers.map((c) => c.text).join();
  String get _confirmPin => _confirmControllers.map((c) => c.text).join();

  void _goToConfirm() {
    if (_pin.length < 4) {
      setState(() => _error = 'Ingresa 4 dígitos');
      return;
    }
    setState(() {
      _isConfirmStep = true;
      _error = '';
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _confirmFocusNodes[0].requestFocus();
    });
  }

  void _savePin() {
    if (_confirmPin.length < 4) {
      setState(() => _error = 'Confirma los 4 dígitos');
      return;
    }

    if (_pin != _confirmPin) {
      setState(() => _error = 'Los PINs no coinciden');
      for (final c in _confirmControllers) {
        c.clear();
      }
      _confirmFocusNodes[0].requestFocus();
      return;
    }

    final authProvider = context.read<AuthProvider>();
    authProvider.setPin(_pin);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('PIN configurado exitosamente'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurar PIN'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.pin_outlined,
                  size: 40,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _isConfirmStep ? 'Confirma tu PIN' : 'Crea tu PIN',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                _isConfirmStep
                    ? 'Ingresa nuevamente tu PIN de 4 dígitos'
                    : 'Este PIN se usará para confirmar pagos',
                style: TextStyle(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Campos
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(4, (index) {
                  final controllers =
                      _isConfirmStep ? _confirmControllers : _pinControllers;
                  final focusNodes =
                      _isConfirmStep ? _confirmFocusNodes : _pinFocusNodes;

                  return SizedBox(
                    width: 55,
                    height: 60,
                    child: TextFormField(
                      controller: controllers[index],
                      focusNode: focusNodes[index],
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      maxLength: 1,
                      obscureText: true,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: Theme.of(context).primaryColor,
                            width: 2,
                          ),
                        ),
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly
                      ],
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 3) {
                          focusNodes[index + 1].requestFocus();
                        }
                        if (value.isEmpty && index > 0) {
                          focusNodes[index - 1].requestFocus();
                        }
                      },
                    ),
                  );
                }),
              ),

              if (_error.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  _error,
                  style: const TextStyle(color: Colors.red),
                ),
              ],

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isConfirmStep ? _savePin : _goToConfirm,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    _isConfirmStep ? 'Guardar PIN' : 'Continuar',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),

              if (_isConfirmStep) ...[
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isConfirmStep = false;
                      _error = '';
                      for (final c in _confirmControllers) {
                        c.clear();
                      }
                    });
                  },
                  child: const Text('Volver a ingresar PIN'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
