class GestionCategoriaModels {
  int? id;
  String nombre;
  String tipo; // 'ingreso' o 'gasto'
  String? color;

  // Constructor
  GestionCategoriaModels({
    this.id,
    required this.nombre,
    required this.tipo,
    this.color,
  });

  // Convertir de Map a clase
  factory GestionCategoriaModels.fromMap(Map<String, dynamic> data) {
    return GestionCategoriaModels(
      id: data['id'],
      nombre: data['nombre'],
      tipo: data['tipo'],
      color: data['color'],
    );
  }

  // Convertir de clase a Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'tipo': tipo,
      'color': color,
    };
  }
}
