class GestionTransaccionModels {
  int? id;
  double monto;
  String tipo; // 'ingreso' o 'gasto'
  int? categoriaId;
  String fecha; // yyyy-mm-dd
  String? descripcion;

  GestionTransaccionModels({
    this.id,
    required this.monto,
    required this.tipo,
    this.categoriaId,
    required this.fecha,
    this.descripcion,
  });

  factory GestionTransaccionModels.fromMap(Map<String, dynamic> data) {
    return GestionTransaccionModels(
      id: data['id'],
      monto: data['monto'],
      tipo: data['tipo'],
      categoriaId: data['categoria_id'],
      fecha: data['fecha'],
      descripcion: data['descripcion'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'monto': monto,
      'tipo': tipo,
      'categoria_id': categoriaId,
      'fecha': fecha,
      'descripcion': descripcion,
    };
  }
}
