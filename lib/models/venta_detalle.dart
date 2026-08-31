class VentaDetalle {
  final String? id;
  final String ventaId;
  final String productoId;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;
  final String? productoNombre;

  VentaDetalle({
    this.id,
    required this.ventaId,
    required this.productoId,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
    this.productoNombre,
  });

  factory VentaDetalle.fromMap(Map<String, dynamic> map) {
    return VentaDetalle(
      id: map['id'],
      ventaId: map['venta_id'],
      productoId: map['producto_id'],
      cantidad: map['cantidad'] ?? 0,
      precioUnitario: (map['precio_unit'] ?? 0).toDouble(),
      subtotal: (map['subtotal'] ?? 0).toDouble(),
      productoNombre: map['productos']?['nombre'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'venta_id': ventaId,
      'producto_id': productoId,
      'cantidad': cantidad,
      'precio_unit': precioUnitario,
      'subtotal': subtotal,
    };
  }

  VentaDetalle copyWith({
    String? id,
    int? cantidad,
    double? precioUnitario,
  }) {
    final newCantidad = cantidad ?? this.cantidad;
    final newPrecio = precioUnitario ?? this.precioUnitario;
    return VentaDetalle(
      id: id ?? this.id,
      ventaId: ventaId,
      productoId: productoId,
      cantidad: newCantidad,
      precioUnitario: newPrecio,
      subtotal: newCantidad * newPrecio,
      productoNombre: productoNombre,
    );
  }
}
