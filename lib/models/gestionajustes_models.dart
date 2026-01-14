class GestionAjustesModels {
  int? id;
  String? moneda;
  int? notificaciones; // 0 o 1

  GestionAjustesModels({this.id, this.moneda, this.notificaciones});

  factory GestionAjustesModels.fromMap(Map<String, dynamic> data) {
    return GestionAjustesModels(
      id: data['id'],
      moneda: data['moneda'],
      notificaciones: data['notificaciones'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'moneda': moneda,
      'notificaciones': notificaciones,
    };
  }
}
