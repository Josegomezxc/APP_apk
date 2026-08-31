class Venta {
  final String? id;
  final String? clienteId;
  final String tipo; // 'contado' o 'fiado'
  final double total;
  final double pagado;
  final double vuelto;
  final DateTime? fecha;
  final String? clienteNombre;

  Venta({
    this.id,
    this.clienteId,
    required this.tipo,
    required this.total,
    this.pagado = 0,
    this.vuelto = 0,
    this.fecha,
    this.clienteNombre,
  });

  factory Venta.fromMap(Map<String, dynamic> map) {
    return Venta(
      id: map['id'],
      clienteId: map['cliente_id'],
      tipo: map['tipo'] ?? 'contado',
      total: (map['total'] ?? 0).toDouble(),
      pagado: (map['pagado'] ?? 0).toDouble(),
      vuelto: (map['vuelto'] ?? 0).toDouble(),
      fecha: map['fecha'] != null ? DateTime.parse(map['fecha']) : null,
      clienteNombre: map['clientes']?['nombre'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'cliente_id': clienteId,
      'tipo': tipo,
      'total': total,
      'pagado': pagado,
      'vuelto': vuelto,
      if (fecha != null) 'fecha': fecha!.toIso8601String(),
    };
  }

  Venta copyWith({
    String? id,
    String? clienteId,
    String? tipo,
    double? total,
    double? pagado,
    double? vuelto,
  }) {
    return Venta(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      tipo: tipo ?? this.tipo,
      total: total ?? this.total,
      pagado: pagado ?? this.pagado,
      vuelto: vuelto ?? this.vuelto,
      fecha: fecha,
    );
  }

  bool get esFiado => tipo == 'fiado';
  bool get esContado => tipo == 'contado';
  bool get estaPagada => pagado >= total;
  double get saldoPendiente => total - pagado;
}
