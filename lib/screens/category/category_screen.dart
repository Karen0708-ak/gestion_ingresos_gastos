import 'package:flutter/material.dart';
import '../../models/gestioncategoria_models.dart';
import '../../repositories/categoria_repository.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final RepositoryCategoriaModels repo = RepositoryCategoriaModels();
  List<GestionCategoriaModels> categorias = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    setState(() => cargando = true);
    try {
      categorias = await repo.getAll();
    } catch (e) {
      print('Error al cargar categorías: $e');
    }
    setState(() => cargando = false);
  }

  void _eliminarCategoria(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar Categoría'),
        content: const Text('¿Está seguro de eliminar esta categoría?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await repo.delet(id);
              _cargarCategorias();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Categoría eliminada')),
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
        title: const Text('Categorías'),
        backgroundColor: Colors.blue,
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : categorias.isEmpty
          ? const Center(
              child: Text(
                'No hay categorías registradas',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: categorias.length,
              itemBuilder: (context, index) {
                final categoria = categorias[index];
                final isIngreso = categoria.tipo == 'ingreso';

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
                      categoria.nombre,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      isIngreso ? 'Tipo: Ingreso' : 'Tipo: Gasto',
                      style: TextStyle(
                        color: isIngreso ? Colors.green : Colors.red,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () async {
                            await Navigator.pushNamed(
                              context,
                              '/categorias/form',
                              arguments: categoria,
                            );
                            _cargarCategorias();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _eliminarCategoria(categoria.id!),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/categorias/form');
          _cargarCategorias();
        },
        child: const Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
