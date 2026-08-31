class Pago {
  final String? id;
  final String clienteId;
  final String? ventaId;
  final double monto;
  final DateTime? fecha;
  final String notas;
  final String? clienteNombre;

  Pago({
    this.id,
    required this.clienteId,
    this.ventaId,
    required this.monto,
    this.fecha,
    this.notas = '',
    this.clienteNombre,
  });

  factory Pago.fromMap(Map<String, dynamic> map) {
    return Pago(
      id: map['id'],
      clienteId: map['cliente_id'],
      ventaId: map['venta_id'],
      monto: (map['monto'] ?? 0).toDouble(),
      fecha: map['fecha'] != null ? DateTime.parse(map['fecha']) : null,
      notas: map['notas'] ?? '',
      clienteNombre: map['clientes']?['nombre'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'cliente_id': clienteId,
      'venta_id': ventaId,
      'monto': monto,
      'notas': notas,
      if (fecha != null) 'fecha': fecha!.toIso8601String(),
    };
  }
}
