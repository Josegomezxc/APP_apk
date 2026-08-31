import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../providers/clientes_provider.dart';
import '../../models/cliente.dart';
import '../../models/venta.dart';

class ClienteDetalleScreen extends StatefulWidget {
  final String clienteId;

  const ClienteDetalleScreen({super.key, required this.clienteId});

  @override
  State<ClienteDetalleScreen> createState() => _ClienteDetalleScreenState();
}

class _ClienteDetalleScreenState extends State<ClienteDetalleScreen> {
  Cliente? _cliente;
  List<Venta> _ventas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    final provider = context.read<ClientesProvider>();
    final cliente = await provider.getCliente(widget.clienteId);
    final ventas = await provider.getVentasCliente(widget.clienteId);

    if (mounted) {
      setState(() {
        _cliente = cliente;
        _ventas = ventas;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(locale: 'es', symbol: '\$');

    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.canPop() ? context.pop() : context.go('/clientes'),
          ),
          title: const Text('Detalle Cliente'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_cliente == null) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.canPop() ? context.pop() : context.go('/clientes'),
          ),
          title: const Text('Detalle Cliente'),
        ),
        body: const Center(child: Text('Cliente no encontrado')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/clientes'),
        ),
        title: Text(_cliente!.nombre),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => context.push('/clientes/editar/${_cliente!.id}'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Info del cliente
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    child: Text(
                      _cliente!.nombre.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _cliente!.nombre,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (_cliente!.telefono.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.phone, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          _cliente!.telefono,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                  if (_cliente!.direccion.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_on, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          _cliente!.direccion,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    decoration: BoxDecoration(
                      color: _cliente!.tieneDeuda
                          ? AppColors.warning.withValues(alpha: 0.1)
                          : AppColors.success.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _cliente!.tieneDeuda ? 'Total Adeudado' : 'Sin Deuda',
                          style: TextStyle(
                            color: _cliente!.tieneDeuda
                                ? AppColors.warning
                                : AppColors.success,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          formatter.format(_cliente!.totalFiado),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: _cliente!.tieneDeuda
                                ? AppColors.warning
                                : AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Botón cobrar
            if (_cliente!.tieneDeuda)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/cobrar?clienteId=${_cliente!.id}'),
                  icon: const Icon(Icons.attach_money),
                  label: const Text('Cobrar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                  ),
                ),
              ),
            const SizedBox(height: 20),

            // Historial de compras
            Text(
              'Historial de Compras a Crédito',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            if (_ventas.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: AppColors.textSecondary.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sin compras a crédito',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              )
            else
              ..._ventas.map((venta) => _buildVentaCard(venta, formatter)),
          ],
        ),
      ),
    );
  }

  Widget _buildVentaCard(Venta venta, NumberFormat formatter) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(
          formatter.format(venta.total),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          DateFormat('dd/MM/yyyy HH:mm').format(venta.fecha ?? DateTime.now()),
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        children: [
          FutureBuilder(
            future: context.read<ClientesProvider>().getDetallesVenta(venta.id!),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                );
              }

              final detalles = snapshot.data!;
              return Column(
                children: [
                  ...detalles.map((detalle) => ListTile(
                    dense: true,
                    title: Text(detalle.productoNombre ?? 'Producto'),
                    subtitle: Text(
                      '${detalle.cantidad} x ${formatter.format(detalle.precioUnitario)}',
                    ),
                    trailing: Text(
                      formatter.format(detalle.subtotal),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  )),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          formatter.format(venta.total),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
