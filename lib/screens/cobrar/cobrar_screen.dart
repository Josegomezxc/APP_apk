import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../providers/clientes_provider.dart';
import '../../providers/ventas_provider.dart';
import '../../models/cliente.dart';

class CobrarScreen extends StatefulWidget {
  final String? clienteId;
  const CobrarScreen({super.key, this.clienteId});

  @override
  State<CobrarScreen> createState() => _CobrarScreenState();
}

class _CobrarScreenState extends State<CobrarScreen> {
  Cliente? _clienteSeleccionado;
  final _montoController = TextEditingController();
  final _notasController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<ClientesProvider>();
      await provider.cargarClientes();
      if (widget.clienteId != null && mounted) {
        final c = provider.clientes.where((element) => element.id == widget.clienteId).firstOrNull;
        if (c != null) {
          setState(() {
            _clienteSeleccionado = c;
            _montoController.text = c.totalFiado > 0 ? c.totalFiado.toStringAsFixed(2) : '';
          });
        } else {
          final fetched = await provider.getCliente(widget.clienteId!);
          if (fetched != null && mounted) {
            setState(() {
              _clienteSeleccionado = fetched;
              _montoController.text = fetched.totalFiado > 0 ? fetched.totalFiado.toStringAsFixed(2) : '';
            });
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _montoController.dispose();
    _notasController.dispose();
    super.dispose();
  }

  double get _montoIngresado => double.tryParse(_montoController.text) ?? 0;
  double get _vuelto {
    if (_clienteSeleccionado == null || _montoIngresado <= 0) return 0;
    final vuelto = _montoIngresado - _clienteSeleccionado!.totalFiado;
    return vuelto > 0 ? vuelto : 0;
  }

  bool get _puedeCobrar {
    return _clienteSeleccionado != null &&
        _clienteSeleccionado!.tieneDeuda &&
        _montoIngresado > 0;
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
        title: const Text('Cobrar'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Selector de cliente
            const Text(
              'Seleccionar Cliente',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Autocomplete<Cliente>(
              displayStringForOption: (Cliente cliente) => cliente.nombre,
              optionsBuilder: (TextEditingValue textEditingValue) {
                if (textEditingValue.text.isEmpty) {
                  return clientesProvider.clientesConDeuda;
                }
                return clientesProvider.clientesConDeuda.where(
                  (c) => c.nombre.toLowerCase().contains(textEditingValue.text.toLowerCase()),
                );
              },
              onSelected: (Cliente cliente) {
                setState(() {
                  _clienteSeleccionado = cliente;
                  _montoController.clear();
                });
              },
              fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  decoration: InputDecoration(
                    hintText: 'Buscar cliente con deuda...',
                    prefixIcon: const Icon(Icons.person),
                    suffixIcon: _clienteSeleccionado != null
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              controller.clear();
                              setState(() => _clienteSeleccionado = null);
                            },
                          )
                        : null,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Info del cliente seleccionado
            if (_clienteSeleccionado != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.warning.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: AppColors.warning.withValues(alpha: 0.2),
                          child: Text(
                            _clienteSeleccionado!.nombre.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _clienteSeleccionado!.nombre,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.danger.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'Monto Adeudado',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatter.format(_clienteSeleccionado!.totalFiado),
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Monto a cobrar
              const Text(
                'Monto Recibido',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _montoController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.money, size: 28),
                  prefixText: '\$ ',
                  prefixStyle: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 16),

              // Vuelto
              if (_montoIngresado > 0) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _vuelto > 0
                        ? AppColors.success.withValues(alpha: 0.1)
                        : _vuelto == 0
                            ? AppColors.primary.withValues(alpha: 0.1)
                            : AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _vuelto > 0
                            ? 'Vuelto'
                            : _vuelto == 0
                                ? 'Pago Exacto'
                                : 'Falta',
                        style: TextStyle(
                          color: _vuelto > 0
                              ? AppColors.success
                              : _vuelto == 0
                                  ? AppColors.primary
                                  : AppColors.danger,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatter.format(_vuelto > 0 ? _vuelto : _montoIngresado - _clienteSeleccionado!.totalFiado),
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: _vuelto > 0
                              ? AppColors.success
                              : _vuelto == 0
                                  ? AppColors.primary
                                  : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Notas
              TextField(
                controller: _notasController,
                decoration: const InputDecoration(
                  labelText: 'Notas (opcional)',
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 24),

              // Botones de monto rápido
              const Text(
                'Monto rápido',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildQuickAmount(
                    formatter,
                    _clienteSeleccionado!.totalFiado * 0.25,
                    '25%',
                  ),
                  _buildQuickAmount(
                    formatter,
                    _clienteSeleccionado!.totalFiado * 0.5,
                    '50%',
                  ),
                  _buildQuickAmount(
                    formatter,
                    _clienteSeleccionado!.totalFiado * 0.75,
                    '75%',
                  ),
                  _buildQuickAmount(
                    formatter,
                    _clienteSeleccionado!.totalFiado,
                    'Todo',
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Botón cobrar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _puedeCobrar ? () => _registrarPago(formatter) : null,
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Registrar Cobro'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],

            // Sin cliente seleccionado
            if (_clienteSeleccionado == null)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Column(
                  children: [
                    Icon(
                      Icons.person_search,
                      size: 64,
                      color: AppColors.textSecondary.withValues(alpha: 0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Selecciona un cliente para cobrar',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 16,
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

  Widget _buildQuickAmount(NumberFormat formatter, double monto, String label) {
    return InkWell(
      onTap: () {
        setState(() {
          _montoController.text = monto.toStringAsFixed(0);
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Text(
          '$label\n${formatter.format(monto)}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  Future<void> _registrarPago(NumberFormat formatter) async {
    if (!_puedeCobrar) return;

    final ventasProvider = context.read<VentasProvider>();
    final pago = await ventasProvider.registrarPago(
      clienteId: _clienteSeleccionado!.id!,
      monto: _montoIngresado,
      notas: _notasController.text.trim(),
    );

    if (mounted) {
      if (pago != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Cobro registrado. ${_vuelto > 0 ? "Vuelto: ${formatter.format(_vuelto)}" : "Pago exacto"}',
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );

        // Recargar datos
        await context.read<ClientesProvider>().cargarClientes();

        setState(() {
          _clienteSeleccionado = null;
          _montoController.clear();
          _notasController.clear();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ventasProvider.error ?? 'Error al registrar pago'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }
}
