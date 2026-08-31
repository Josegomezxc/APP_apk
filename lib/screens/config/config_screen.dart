import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/productos_provider.dart';
import '../../providers/clientes_provider.dart';
import '../../providers/reportes_provider.dart';
import '../../services/seed_service.dart';
import '../../services/auth_service.dart';
import '../../services/backup_service.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  final _pinActualController = TextEditingController();
  final _pinNuevoController = TextEditingController();
  final _pinConfirmarController = TextEditingController();

  @override
  void dispose() {
    _pinActualController.dispose();
    _pinNuevoController.dispose();
    _pinConfirmarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: const Text('Configuración'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sección de cuenta
            _buildSectionHeader('Cuenta', Icons.person),
            _buildSettingsCard([
              _buildSettingsTile(
                icon: Icons.lock,
                title: 'Cambiar PIN',
                onTap: () => _showChangePinDialog(authProvider),
              ),
            ]),
            const SizedBox(height: 20),

            // Sección del negocio
            _buildSectionHeader('Negocio', Icons.store),
            _buildSettingsCard([
              _buildSettingsTile(
                icon: Icons.info,
                title: 'Información del Negocio',
                subtitle: 'Nombre del negocio y propietario',
                onTap: () => _showInfoNegocioDialog(context),
              ),
              _buildSettingsTile(
                icon: Icons.category,
                title: 'Categorías de Productos',
                subtitle: 'Administrar catálogo y categorías',
                onTap: () => _showCategoriasDialog(context),
              ),
            ]),
            const SizedBox(height: 20),

            // Sección de datos
            _buildSectionHeader('Datos', Icons.storage),
            _buildSettingsCard([
              _buildSettingsTile(
                icon: Icons.auto_awesome,
                title: 'Cargar Datos de Ejemplo (1 Mes)',
                subtitle: 'Genera productos, clientes, fiados e historial de ventas',
                onTap: () => _sembrarDatos(context),
              ),
              _buildSettingsTile(
                icon: Icons.cloud_upload,
                title: 'Backup de Datos',
                subtitle: 'Exportar copia de seguridad en JSON',
                onTap: () => _exportarBackup(context),
              ),
              _buildSettingsTile(
                icon: Icons.cloud_download,
                title: 'Restaurar Datos',
                subtitle: 'Importar y restaurar copia JSON',
                onTap: () => _restaurarBackup(context),
              ),
            ]),
            const SizedBox(height: 20),

            // Sección de la app
            _buildSectionHeader('App', Icons.info_outline),
            _buildSettingsCard([
              _buildSettingsTile(
                icon: Icons.info_outline,
                title: 'Acerca de',
                subtitle: 'NachoPOS v1.0.0',
                onTap: () => _showAboutDialog(),
              ),
            ]),
            const SizedBox(height: 20),

            // Botón cerrar sesión
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  authProvider.logout();
                  context.go('/pin');
                },
                icon: const Icon(Icons.logout, color: AppColors.danger),
                label: const Text(
                  'Cerrar Sesión',
                  style: TextStyle(color: AppColors.danger),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.danger),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null
          ? Text(subtitle, style: TextStyle(fontSize: 12, color: AppColors.textSecondary))
          : null,
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }

  void _showChangePinDialog(AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cambiar PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _pinActualController,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'PIN Actual',
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pinNuevoController,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'PIN Nuevo',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _pinConfirmarController,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Confirmar PIN',
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _pinActualController.clear();
              _pinNuevoController.clear();
              _pinConfirmarController.clear();
            },
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (_pinNuevoController.text != _pinConfirmarController.text) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Los PINs no coinciden'),
                    backgroundColor: AppColors.danger,
                  ),
                );
                return;
              }

              if (_pinNuevoController.text.length < 4) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('El PIN debe tener al menos 4 dígitos'),
                    backgroundColor: AppColors.danger,
                  ),
                );
                return;
              }

              final nav = Navigator.of(context);
              final messenger = ScaffoldMessenger.of(context);

              await authProvider.cambiarPin(
                _pinActualController.text,
                _pinNuevoController.text,
              );

              if (mounted) {
                nav.pop();
                _pinActualController.clear();
                _pinNuevoController.clear();
                _pinConfirmarController.clear();

                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      authProvider.error ?? 'PIN cambiado correctamente',
                    ),
                    backgroundColor: authProvider.error != null
                        ? AppColors.danger
                        : AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Cambiar'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog() {
    showAboutDialog(
      context: context,
      applicationName: 'NachoPOS',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.store,
        size: 48,
        color: AppColors.primary,
      ),
      children: [
        const Text(
          'Sistema de punto de venta para tienda.\n'
          'Control de fiados, clientes, productos y cobros.',
        ),
      ],
    );
  }

  Future<void> _sembrarDatos(BuildContext context) async {
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final prods = context.read<ProductosProvider>();
    final clis = context.read<ClientesProvider>();
    final reps = context.read<ReportesProvider>();

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Cargar Datos de Ejemplo'),
        content: const Text(
          'Esto generará productos variados, clientes con fiados e historial de ventas de los últimos 30 días para probar la aplicación.\n\n¿Deseas continuar?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: const Text('Generar Datos'),
          ),
        ],
      ),
    );

    if (isConfirmed != true) return;

    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Dialog(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Row(
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 20),
              Expanded(
                child: Text(
                  'Generando 1 mes de ventas, clientes y productos...',
                  style: TextStyle(fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      await SeedService().sembrarDatosDePrueba();

      if (mounted) {
        prods.cargarProductos();
        clis.cargarClientes();
        reps.cargarDashboard();
        nav.pop();

        messenger.showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 10),
                Text('¡Datos de prueba de 1 mes generados con éxito!'),
              ],
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        nav.pop();
        messenger.showSnackBar(
          SnackBar(
            content: Text('Error al generar datos: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<void> _showInfoNegocioDialog(BuildContext context) async {
    final authService = AuthService();
    final profile = await authService.getProfile();

    final nombreNegocioCtrl = TextEditingController(text: profile?['negocio_nombre'] ?? 'Mi Tienda');
    final propietarioCtrl = TextEditingController(text: profile?['nombre'] ?? 'Administrador');

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.store, color: AppColors.primary),
            SizedBox(width: 10),
            Text('Información del Negocio'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreNegocioCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre de la Tienda / Negocio',
                prefixIcon: Icon(Icons.storefront),
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: propietarioCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre del Propietario',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              await authService.actualizarPerfil(
                nombre: propietarioCtrl.text.trim(),
                negocioNombre: nombreNegocioCtrl.text.trim(),
              );
              if (dialogCtx.mounted) {
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('¡Información del negocio actualizada!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _showCategoriasDialog(BuildContext context) {
    final prods = context.read<ProductosProvider>();
    final nuevaCatCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final categorias = prods.categorias;

          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.category, color: AppColors.primary),
                SizedBox(width: 10),
                Text('Categorías de Productos'),
              ],
            ),
            content: SizedBox(
              width: double.maxFinite,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: nuevaCatCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Nueva categoría...',
                            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          if (nuevaCatCtrl.text.trim().isNotEmpty) {
                            prods.agregarCategoria(nuevaCatCtrl.text.trim());
                            nuevaCatCtrl.clear();
                            setDialogState(() {});
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Flexible(
                    child: SizedBox(
                      height: 200,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: categorias.length,
                        itemBuilder: (context, index) {
                          final cat = categorias[index];
                          return ListTile(
                            dense: true,
                            title: Text(cat, style: const TextStyle(fontWeight: FontWeight.w600)),
                            trailing: index > 0
                                ? IconButton(
                                    icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                                    onPressed: () {
                                      prods.eliminarCategoria(cat);
                                      setDialogState(() {});
                                    },
                                  )
                                : null,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: const Text('Cerrar'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _exportarBackup(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      final jsonStr = await BackupService().exportarBackupJson();

      if (!mounted) return;

      showDialog(
        context: context,
        builder: (dialogCtx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.cloud_upload, color: AppColors.primary),
              SizedBox(width: 10),
              Text('Copia de Seguridad'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Se ha generado la copia de seguridad de la base de datos (Productos, Clientes, Ventas y Pagos):',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 10),
              Container(
                height: 140,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.divider),
                ),
                child: SingleChildScrollView(
                  child: SelectableText(
                    jsonStr,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 10),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cerrar'),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: jsonStr));
                Navigator.pop(dialogCtx);
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('¡JSON de Backup copiado al portapapeles!'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copiar JSON'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(
            content: Text('Error al exportar backup: $e'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }

  Future<void> _restaurarBackup(BuildContext context) async {
    final jsonCtrl = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    final prods = context.read<ProductosProvider>();
    final clis = context.read<ClientesProvider>();
    final reps = context.read<ReportesProvider>();

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.cloud_download, color: AppColors.warning),
            SizedBox(width: 10),
            Text('Restaurar Copia JSON'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pega el contenido JSON de tu copia de seguridad para restaurar la base de datos:',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: jsonCtrl,
              maxLines: 5,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
              decoration: const InputDecoration(
                hintText: 'Pega el texto JSON aquí...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (jsonCtrl.text.trim().isEmpty) return;
              Navigator.pop(dialogCtx);

              try {
                await BackupService().restaurarBackupJson(jsonCtrl.text.trim());
                if (mounted) {
                  prods.cargarProductos();
                  clis.cargarClientes();
                  reps.cargarDashboard();
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('¡Copia de seguridad restaurada con éxito!'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text('Error al restaurar JSON: $e'),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
            child: const Text('Restaurar'),
          ),
        ],
      ),
    );
  }
}
