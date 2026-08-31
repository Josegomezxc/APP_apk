class Producto {
  final String? id;
  final String nombre;
  final double precio;
  final int stock;
  final String categoria;
  final bool activo;
  final DateTime? createdAt;

  Producto({
    this.id,
    required this.nombre,
    required this.precio,
    this.stock = 0,
    this.categoria = 'General',
    this.activo = true,
    this.createdAt,
  });

  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      precio: (map['precio'] ?? 0).toDouble(),
      stock: map['stock'] ?? 0,
      categoria: map['categoria'] ?? 'General',
      activo: map['activo'] ?? true,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'categoria': categoria,
      'activo': activo,
    };
  }

  Producto copyWith({
    String? id,
    String? nombre,
    double? precio,
    int? stock,
    String? categoria,
    bool? activo,
  }) {
    return Producto(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      categoria: categoria ?? this.categoria,
      activo: activo ?? this.activo,
      createdAt: createdAt,
    );
  }

  bool get stockBajo => stock <= 5;
}
