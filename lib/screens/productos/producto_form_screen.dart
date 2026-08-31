import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../config/theme.dart';
import '../../providers/productos_provider.dart';
import '../../models/producto.dart';

class ProductoFormScreen extends StatefulWidget {
  final String? productoId;

  const ProductoFormScreen({super.key, this.productoId});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();
  String _categoria = 'General';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.productoId != null) {
      _cargarProducto();
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _cargarProducto() async {
    final prod = context.read<ProductosProvider>().obtenerProductoPorId(widget.productoId!);
    if (prod != null && mounted) {
      setState(() {
        _nombreController.text = prod.nombre;
        _precioController.text = prod.precio.toString();
        _stockController.text = prod.stock.toString();
        _categoria = prod.categoria;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.productoId != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.canPop() ? context.pop() : context.go('/productos'),
        ),
        title: Text(esEdicion ? 'Editar Producto' : 'Nuevo Producto'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Nombre
              TextFormField(
                controller: _nombreController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nombre del producto',
                  prefixIcon: Icon(Icons.inventory_2),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa el nombre del producto';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Precio
              TextFormField(
                controller: _precioController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  prefixIcon: Icon(Icons.attach_money),
                  prefixText: '\$ ',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa el precio';
                  }
                  final precio = double.tryParse(value);
                  if (precio == null || precio <= 0) {
                    return 'Ingresa un precio válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Stock
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stock actual',
                  prefixIcon: Icon(Icons.inventory),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa el stock';
                  }
                  final stock = int.tryParse(value);
                  if (stock == null || stock < 0) {
                    return 'Ingresa un stock válido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Categoría
              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  prefixIcon: Icon(Icons.category),
                ),
                items: const [
                  DropdownMenuItem(value: 'General', child: Text('General')),
                  DropdownMenuItem(value: 'Alimentos', child: Text('Alimentos')),
                  DropdownMenuItem(value: 'Bebidas', child: Text('Bebidas')),
                  DropdownMenuItem(value: 'Lacteos', child: Text('Lácteos')),
                  DropdownMenuItem(value: 'Carnes', child: Text('Carnes')),
                  DropdownMenuItem(value: 'Frutas y Verduras', child: Text('Frutas y Verduras')),
                  DropdownMenuItem(value: 'Limpieza', child: Text('Limpieza')),
                  DropdownMenuItem(value: 'Higiene', child: Text('Higiene')),
                  DropdownMenuItem(value: 'Abarrotes', child: Text('Abarrotes')),
                  DropdownMenuItem(value: 'Otros', child: Text('Otros')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _categoria = value);
                  }
                },
              ),
              const SizedBox(height: 32),

              // Botón guardar
              ElevatedButton(
                onPressed: _isLoading ? null : _guardar,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(esEdicion ? 'Actualizar' : 'Guardar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final producto = Producto(
      id: widget.productoId,
      nombre: _nombreController.text.trim(),
      precio: double.parse(_precioController.text),
      stock: int.parse(_stockController.text),
      categoria: _categoria,
    );

    final provider = context.read<ProductosProvider>();
    bool exito;

    if (widget.productoId != null) {
      exito = await provider.actualizarProducto(producto);
    } else {
      exito = await provider.crearProducto(producto);
    }

    setState(() => _isLoading = false);

    if (mounted) {
      if (exito) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.productoId != null
                ? 'Producto actualizado'
                : 'Producto creado'),
            backgroundColor: AppColors.success,
          ),
        );
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error ?? 'Error al guardar'),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    }
  }
}
