import 'package:flutter/material.dart';
import 'constants.dart';
import 'models.dart';

// ------------------------------------------
// PANTALLA DE PERFIL DE USUARIO (ProfileScreen)
// Muestra datos personales y permite cambiar contraseña
// ------------------------------------------
class ProfileScreen extends StatefulWidget {
  final Usuario usuario;
  const ProfileScreen({required this.usuario, super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isChangingPassword = false;
  bool _obscureCurrentPassword = true;
  bool _obscureNewPassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Cambiar Contraseña'),
              content: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Contraseña actual
                      TextFormField(
                        controller: _currentPasswordController,
                        obscureText: _obscureCurrentPassword,
                        decoration: InputDecoration(
                          labelText: 'Contraseña Actual',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureCurrentPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setDialogState(() {
                                _obscureCurrentPassword =
                                    !_obscureCurrentPassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingrese su contraseña actual';
                          }
                          if (widget.usuario.password != null && value != widget.usuario.password) {
                            return 'Contraseña incorrecta';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Nueva contraseña
                      TextFormField(
                        controller: _newPasswordController,
                        obscureText: _obscureNewPassword,
                        decoration: InputDecoration(
                          labelText: 'Nueva Contraseña',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureNewPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setDialogState(() {
                                _obscureNewPassword = !_obscureNewPassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingrese una nueva contraseña';
                          }
                          if (value.length < 6) {
                            return 'Mínimo 6 caracteres';
                          }
                          if (widget.usuario.password != null && value == widget.usuario.password) {
                            return 'Debe ser diferente a la actual';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Confirmar contraseña
                      TextFormField(
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirmPassword,
                        decoration: InputDecoration(
                          labelText: 'Confirmar Nueva Contraseña',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock_clock),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setDialogState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Confirme su nueva contraseña';
                          }
                          if (value != _newPasswordController.text) {
                            return 'Las contraseñas no coinciden';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    _currentPasswordController.clear();
                    _newPasswordController.clear();
                    _confirmPasswordController.clear();
                    Navigator.pop(context);
                  },
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: _isChangingPassword
                      ? null
                      : () {
                          if (_formKey.currentState!.validate()) {
                            final navigator = Navigator.of(context);
                            final messenger = ScaffoldMessenger.of(context);

                            setState(() {
                              _isChangingPassword = true;
                            });

                            // Simulación de cambio de contraseña
                            Future.delayed(const Duration(seconds: 1), () {
                              if (!mounted) return;

                              // TODO: Implementar cambio de contraseña con ApiService
                              // Por ahora solo mostramos un mensaje de éxito simulado

                              setState(() {
                                _isChangingPassword = false;
                              });

                              _currentPasswordController.clear();
                              _newPasswordController.clear();
                              _confirmPasswordController.clear();

                              navigator.pop();

                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Contraseña actualizada exitosamente',
                                  ),
                                  backgroundColor: successColor,
                                ),
                              );
                            });
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: _isChangingPassword
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text('Cambiar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Obtener el color según el rol
    Color roleColor;
    IconData roleIcon;

    switch (widget.usuario.rol) {
      case 'admin':
        roleColor = primaryColor;
        roleIcon = Icons.admin_panel_settings;
        break;
      case 'vendedor':
        roleColor = Colors.blue.shade700;
        roleIcon = Icons.business_center;
        break;
      case 'cliente':
        roleColor = successColor;
        roleIcon = Icons.person;
        break;
      default:
        roleColor = Colors.grey;
        roleIcon = Icons.person_outline;
    }

    // Obtener iniciales
    final iniciales = widget.usuario.nombres
        .split(' ')
        .map((n) => n[0])
        .take(2)
        .join();

    return Scaffold(
      appBar: AppBar(title: const Text('Mi Perfil'), centerTitle: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            // Avatar grande
            CircleAvatar(
              backgroundColor: roleColor,
              radius: 60,
              child: Text(
                iniciales,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 36,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Nombre
            Text(
              widget.usuario.nombres,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Badge de rol
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: roleColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: roleColor),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(roleIcon, color: roleColor, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    widget.usuario.rol.toUpperCase(),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: roleColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // Información personal
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Información Personal',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            const Divider(height: 20),

            // Tarjetas de información
            _InfoCard(
              icon: Icons.badge_outlined,
              label: 'Número de Documento',
              value: widget.usuario.numeroDocumento ?? 'No registrado',
            ),
            _InfoCard(
              icon: Icons.email_outlined,
              label: 'Correo Electrónico',
              value: widget.usuario.correo ?? widget.usuario.email ?? 'No registrado',
            ),
            _InfoCard(
              icon: Icons.location_city_outlined,
              label: 'Ciudad',
              value: widget.usuario.ciudad ?? 'No especificada',
            ),
            _InfoCard(
              icon: Icons.phone_outlined,
              label: 'Teléfono',
              value: widget.usuario.telefono ?? 'No registrado',
              isPlaceholder: widget.usuario.telefono == null,
            ),
            const SizedBox(height: 40),

            // Sección de seguridad
            const SizedBox(
              width: double.infinity,
              child: Text(
                'Seguridad',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            const Divider(height: 20, thickness: 1),
            const SizedBox(height: 10),

            // Botón cambiar contraseña
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.lock_reset, color: primaryColor, size: 24),
                ),
                title: const Text(
                  'Cambiar Contraseña',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: const Text(
                  'Actualiza tu contraseña de acceso',
                  style: TextStyle(fontSize: 13),
                ),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
                onTap: _showChangePasswordDialog,
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}

// Sub-widget: Tarjeta de información
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isPlaceholder;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    this.isPlaceholder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: primaryColor, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      color: isPlaceholder ? Colors.grey : textColor,
                      fontWeight: FontWeight.bold,
                      fontStyle: isPlaceholder
                          ? FontStyle.italic
                          : FontStyle.normal,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
