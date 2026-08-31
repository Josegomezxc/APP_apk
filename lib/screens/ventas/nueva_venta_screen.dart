import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../config/theme.dart';
import '../../providers/productos_provider.dart';
import '../../providers/clientes_provider.dart';
import '../../providers/ventas_provider.dart';
import '../../models/producto.dart';
import '../../models/cliente.dart';

class NuevaVentaScreen extends StatefulWidget {
  const NuevaVentaScreen({super.key});

  @override
  State<NuevaVentaScreen> createState() => _NuevaVentaScreenState();
}

class _NuevaVentaScreenState extends State<NuevaVentaScreen> {
  final _busquedaController = TextEditingController();
  final _dineroController = TextEditingController();
  final _busquedaClienteController = TextEditingController();
  Cliente? _clienteSeleccionado;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductosProvider>().cargarProductos();
      context.read<ClientesProvider>().cargarClientes();
    });
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    _dineroController.dispose();
    _busquedaClienteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ventasProvider = context.watch<VentasProvider>();
    final productosProvider = context.watch<ProductosProvider>();
    final formatter = NumberFormat.currency(locale: 'es', symbol: '\$');

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
        title: const Text('Nueva Venta'),
        actions: [
          if (ventasProvider.carrito.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Limpiar Carrito'),
                    content: const Text('¿Estás seguro de vaciar el carrito?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          ventasProvider.limpiarCarrito();
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                        child: const Text('Limpiar'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Selector de tipo de pago
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: _buildPaymentOption(
                    'Contado',
                    Icons.money,
                    AppColors.success,
                    ventasProvider.tipoPago == 'contado',
                    () => ventasProvider.setTipoPago('contado'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPaymentOption(
                    'Fiado',
                    Icons.receipt_long,
                    AppColors.warning,
                    ventasProvider.tipoPago == 'fiado',
                    () => ventasProvider.setTipoPago('fiado'),
                  ),
                ),
              ],
            ),
          ),

          // Selector de cliente (solo si es fiado)
          if (ventasProvider.tipoPago == 'fiado')
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.white,
              child: _buildClienteSelector(ventasProvider),
            ),

          // Barra de búsqueda de productos
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _busquedaController,
              decoration: InputDecoration(
                hintText: 'Buscar productos...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busquedaController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _busquedaController.clear();
                          productosProvider.buscarProductos('');
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                productosProvider.buscarProductos(value);
                setState(() {});
              },
            ),
          ),

          // Lista de productos
          Expanded(
            child: productosProvider.productosFiltrados.isEmpty
                ? const Center(child: Text('No se encontraron productos'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: productosProvider.productosFiltrados.length,
                    itemBuilder: (context, index) {
                      final producto = productosProvider.productosFiltrados[index];
                      final enCarrito = ventasProvider.carrito
                          .any((i) => i.producto.id == producto.id);
                      return _buildProductoCard(producto, ventasProvider, formatter, enCarrito);
                    },
                  ),
          ),

          // Resumen del carrito
          if (ventasProvider.carrito.isNotEmpty)
            _buildCarritoResumen(ventasProvider, formatter),
        ],
      ),
    );
  }

  Widget _buildPaymentOption(
    String label,
    IconData icon,
    Color color,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : AppColors.divider,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? color : AppColors.textSecondary, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? color : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClienteSelector(VentasProvider ventasProvider) {
    return Autocomplete<Cliente>(
      displayStringForOption: (Cliente cliente) => cliente.nombre,
      optionsBuilder: (TextEditingValue textEditingValue) {
        if (textEditingValue.text.isEmpty) {
          return context.read<ClientesProvider>().clientes;
        }
        return context.read<ClientesProvider>().clientes.where(
          (c) => c.nombre.toLowerCase().contains(textEditingValue.text.toLowerCase()),
        );
      },
      onSelected: (Cliente cliente) {
        setState(() => _clienteSeleccionado = cliente);
        ventasProvider.setClienteSeleccionado(cliente);
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          decoration: InputDecoration(
            labelText: 'Seleccionar cliente',
            prefixIcon: const Icon(Icons.person),
            suffixIcon: _clienteSeleccionado != null
                ? IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      controller.clear();
                      setState(() => _clienteSeleccionado = null);
                      ventasProvider.setClienteSeleccionado(null);
                    },
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildProductoCard(
    Producto producto,
    VentasProvider ventasProvider,
    NumberFormat formatter,
    bool enCarrito,
  ) {
    final itemEnCarrito = ventasProvider.carrito
        .where((i) => i.producto.id == producto.id)
        .firstOrNull;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              producto.nombre.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ),
        title: Text(
          producto.nombre,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${formatter.format(producto.precio)} | Stock: ${producto.stock}',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        trailing: enCarrito
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () {
                      if (itemEnCarrito != null && itemEnCarrito.cantidad > 1) {
                        ventasProvider.actualizarCantidad(
                          producto.id!,
                          itemEnCarrito.cantidad - 1,
                        );
                      } else {
                        ventasProvider.removerProducto(producto.id!);
                      }
                    },
                  ),
                  Text(
                    '${itemEnCarrito?.cantidad ?? 0}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle_outline),
                    onPressed: () {
                      if (itemEnCarrito != null &&
                          itemEnCarrito.cantidad < producto.stock) {
                        ventasProvider.actualizarCantidad(
                          producto.id!,
                          itemEnCarrito.cantidad + 1,
                        );
                      }
                    },
                  ),
                ],
              )
            : IconButton(
                icon: Icon(
                  Icons.add_shopping_cart,
                  color: producto.stock > 0 ? AppColors.primary : AppColors.textSecondary,
                ),
                onPressed: producto.stock > 0
                    ? () => ventasProvider.agregarProducto(producto)
                    : null,
              ),
      ),
    );
  }

  Widget _buildCarritoResumen(VentasProvider ventasProvider, NumberFormat formatter) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Resumen items
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${ventasProvider.cantidadItems} items',
                style: TextStyle(color: AppColors.textSecondary),
              ),
              Text(
                formatter.format(ventasProvider.totalCarrito),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),

          // Campo dinero recibido (solo contado)
          if (ventasProvider.tipoPago == 'contado') ...[
            const SizedBox(height: 12),
            TextField(
              controller: _dineroController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Dinero recibido',
                prefixIcon: const Icon(Icons.money),
                prefixText: '\$ ',
              ),
              onChanged: (value) {
                final cantidad = double.tryParse(value) ?? 0;
                ventasProvider.setDineroRecibido(cantidad);
              },
            ),
            if (ventasProvider.vuelto > 0) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Vuelto:',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.success,
                      ),
                    ),
                    Text(
                      formatter.format(ventasProvider.vuelto),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],

          // Botón confirmar
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: ventasProvider.puedeConfirmar
                  ? () => _confirmarVenta(ventasProvider, formatter)
                  : null,
              child: Text(
                ventasProvider.tipoPago == 'fiado'
                    ? 'Registrar Fiado'
                    : 'Cobrar ${formatter.format(ventasProvider.totalCarrito)}',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarVenta(VentasProvider ventasProvider, NumberFormat formatter) async {
    final venta = await ventasProvider.confirmarVenta();
    
    if (mounted) {
      if (venta != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ventasProvider.tipoPago == 'fiado'
                  ? 'Fiado registrado correctamente'
                  : 'Venta completada. Vuelto: ${formatter.format(venta.vuelto)}',
            ),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.go('/');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ventasProvider.error ?? 'Error al procesar venta'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }
}
