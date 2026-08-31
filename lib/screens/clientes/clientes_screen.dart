import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../providers/clientes_provider.dart';
import '../../models/cliente.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  final _busquedaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ClientesProvider>().cargarClientes();
    });
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final clientesProvider = context.watch<ClientesProvider>();
    final formatter = NumberFormat.currency(locale: 'es', symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: const Text('Clientes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => context.push('/clientes/nuevo'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _busquedaController,
              decoration: InputDecoration(
                hintText: 'Buscar clientes...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busquedaController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _busquedaController.clear();
                          clientesProvider.buscarClientes('');
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                clientesProvider.buscarClientes(value);
                setState(() {});
              },
            ),
          ),

          // Resumen
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildStatChip(
                  '${clientesProvider.totalClientes} clientes',
                  Icons.people,
                  AppColors.primary,
                ),
                const SizedBox(width: 12),
                _buildStatChip(
                  'Deudas: ${formatter.format(clientesProvider.totalFiadosPendientes)}',
                  Icons.receipt_long,
                  AppColors.warning,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Lista de clientes
          Expanded(
            child: clientesProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : clientesProvider.clientesFiltrados.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: clientesProvider.clientesFiltrados.length,
                        itemBuilder: (context, index) {
                          final cliente = clientesProvider.clientesFiltrados[index];
                          return _buildClienteCard(cliente, formatter);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildClienteCard(Cliente cliente, NumberFormat formatter) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: cliente.tieneDeuda
              ? AppColors.warning.withValues(alpha: 0.2)
              : AppColors.primary.withValues(alpha: 0.1),
          child: Text(
            cliente.nombre.substring(0, 1).toUpperCase(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: cliente.tieneDeuda ? AppColors.warning : AppColors.primary,
            ),
          ),
        ),
        title: Text(
          cliente.nombre,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (cliente.telefono.isNotEmpty)
              Text(
                cliente.telefono,
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
            if (cliente.tieneDeuda)
              Text(
                'Debe: ${formatter.format(cliente.totalFiado)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.warning,
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'detalle',
              child: Row(
                children: [
                  Icon(Icons.visibility, size: 20),
                  SizedBox(width: 8),
                  Text('Ver detalle'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'editar',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 20),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'cobrar',
              child: Row(
                children: [
                  Icon(Icons.attach_money, size: 20, color: AppColors.success),
                  SizedBox(width: 8),
                  Text('Cobrar', style: TextStyle(color: AppColors.success)),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'eliminar',
              child: Row(
                children: [
                  Icon(Icons.delete, size: 20, color: AppColors.danger),
                  SizedBox(width: 8),
                  Text('Eliminar', style: TextStyle(color: AppColors.danger)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'detalle') {
              context.push('/clientes/detalle/${cliente.id}');
            } else if (value == 'editar') {
              context.push('/clientes/editar/${cliente.id}');
            } else if (value == 'cobrar') {
              context.push('/cobrar');
            } else if (value == 'eliminar') {
              _confirmarEliminar(cliente);
            }
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: AppColors.textSecondary.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No hay clientes',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega tu primer cliente\npresionando el botón +',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmarEliminar(Cliente cliente) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Cliente'),
        content: Text('¿Estás seguro de eliminar "${cliente.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<ClientesProvider>().eliminarCliente(cliente.id!);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}
