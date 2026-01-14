import 'package:flutter/material.dart';
import '../../models/gestiontransaccion_models.dart';
import '../../models/gestioncategoria_models.dart';
import '../../repositories/transaccion_repository.dart';
import '../../repositories/categoria_repository.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final RepositoryTransaccionModels transRepo = RepositoryTransaccionModels();
  final RepositoryCategoriaModels catRepo = RepositoryCategoriaModels();

  List<GestionTransaccionModels> transacciones = [];
  List<GestionCategoriaModels> categorias = [];
  Map<int, String> nombresCategorias = {};
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => cargando = true);

    try {
      transacciones = await transRepo.getAll();
      categorias = await catRepo.getAll();

      // Crear mapa de nombres de categorías
      for (var cat in categorias) {
        nombresCategorias[cat.id!] = cat.nombre;
      }

      // Ordenar por fecha descendente
      transacciones.sort((a, b) => b.fecha.compareTo(a.fecha));
    } catch (e) {
      print('Error al cargar datos: $e');
    }

    setState(() => cargando = false);
  }

  void _eliminarTransaccion(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar Transacción'),
        content: const Text('¿Está seguro de eliminar esta transacción?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await transRepo.delet(id);
              _cargarDatos();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Transacción eliminada')),
              );
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transacciones'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _cargarDatos),
        ],
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : transacciones.isEmpty
          ? const Center(
              child: Text(
                'No hay transacciones registradas',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : RefreshIndicator(
              onRefresh: _cargarDatos,
              child: ListView.builder(
                itemCount: transacciones.length,
                itemBuilder: (context, index) {
                  final trans = transacciones[index];
                  final isIngreso = trans.tipo == 'ingreso';
                  final nombreCategoria = trans.categoriaId != null
                      ? nombresCategorias[trans.categoriaId!] ?? 'Sin categoría'
                      : 'Sin categoría';

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isIngreso
                            ? Colors.green.shade100
                            : Colors.red.shade100,
                        child: Icon(
                          isIngreso ? Icons.arrow_upward : Icons.arrow_downward,
                          color: isIngreso ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(
                        trans.descripcion ?? 'Sin descripción',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Categoría: $nombreCategoria'),
                          Text('Fecha: ${trans.fecha}'),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Bs. ${trans.monto.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isIngreso ? Colors.green : Colors.red,
                              fontSize: 16,
                            ),
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, size: 20),
                                color: Colors.orange,
                                onPressed: () async {
                                  await Navigator.pushNamed(
                                    context,
                                    '/transacciones/form',
                                    arguments: trans,
                                  );
                                  _cargarDatos();
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, size: 20),
                                color: Colors.red,
                                onPressed: () =>
                                    _eliminarTransaccion(trans.id!),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/transacciones/form');
          _cargarDatos();
        },
        child: const Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
