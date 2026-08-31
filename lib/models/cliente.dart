class Cliente {
  final String? id;
  final String nombre;
  final String telefono;
  final String direccion;
  final double totalFiado;
  final DateTime? createdAt;

  Cliente({
    this.id,
    required this.nombre,
    this.telefono = '',
    this.direccion = '',
    this.totalFiado = 0.0,
    this.createdAt,
  });

  factory Cliente.fromMap(Map<String, dynamic> map) {
    return Cliente(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      telefono: map['telefono'] ?? '',
      direccion: map['direccion'] ?? '',
      totalFiado: (map['total_fiado'] ?? 0).toDouble(),
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'telefono': telefono,
      'direccion': direccion,
      'total_fiado': totalFiado,
    };
  }

  Cliente copyWith({
    String? id,
    String? nombre,
    String? telefono,
    String? direccion,
    double? totalFiado,
  }) {
    return Cliente(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
      direccion: direccion ?? this.direccion,
      totalFiado: totalFiado ?? this.totalFiado,
      createdAt: createdAt,
    );
  }

  bool get tieneDeuda => totalFiado > 0;
}
