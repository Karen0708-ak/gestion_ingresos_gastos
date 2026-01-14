import 'package:flutter/material.dart';
import '../../models/gestioncategoria_models.dart';
import '../../repositories/categoria_repository.dart';

class CategoryFormScreen extends StatefulWidget {
  const CategoryFormScreen({super.key});

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  String _tipoSeleccionado = 'gasto';
  String? _colorSeleccionado;

  GestionCategoriaModels? _categoria;
  final RepositoryCategoriaModels _repo = RepositoryCategoriaModels();

  final List<Map<String, dynamic>> _colores = [
    {'nombre': 'Azul', 'valor': '#2196F3'},
    {'nombre': 'Verde', 'valor': '#4CAF50'},
    {'nombre': 'Rojo', 'valor': '#F44336'},
    {'nombre': 'Amarillo', 'valor': '#FFC107'},
    {'nombre': 'Morado', 'valor': '#9C27B0'},
    {'nombre': 'Naranja', 'valor': '#FF9800'},
    {'nombre': 'Cian', 'valor': '#00BCD4'},
    {'nombre': 'Gris', 'valor': '#9E9E9E'},
  ];

  @override
  void initState() {
    super.initState();
    _colorSeleccionado = _colores[0]['valor'];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarDatos();
    });
  }

  void _cargarDatos() {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is GestionCategoriaModels) {
      _categoria = args;
      _nombreController.text = _categoria!.nombre;
      _tipoSeleccionado = _categoria!.tipo;
      _colorSeleccionado = _categoria!.color ?? _colores[0]['valor'];
      setState(() {});
    }
  }

  Future<void> _guardarCategoria() async {
    if (!mounted) return;

    if (_formKey.currentState!.validate()) {
      final categoria = GestionCategoriaModels(
        id: _categoria?.id,
        nombre: _nombreController.text,
        tipo: _tipoSeleccionado,
        color: _colorSeleccionado,
      );

      try {
        if (_categoria != null) {
          await _repo.edit(categoria);
          _mostrarMensaje(context, 'Categoría actualizada', Colors.green);
        } else {
          await _repo.create(categoria);
          _mostrarMensaje(context, 'Categoría creada', Colors.green);
        }

        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          _mostrarMensaje(context, 'Error: $e', Colors.red);
        }
      }
    }
  }

  void _mostrarMensaje(BuildContext context, String mensaje, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esEditar = _categoria != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEditar ? 'Editar Categoría' : 'Nueva Categoría'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 10),
              TextFormField(
                controller: _nombreController,
                decoration: InputDecoration(
                  labelText: 'Nombre de la categoría',
                  hintText: 'Ej: Comida, Transporte, Salario',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingrese un nombre';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Tipo - DropdownButtonFormField corregido
              DropdownButtonFormField<String>(
                initialValue: _tipoSeleccionado,
                decoration: InputDecoration(
                  labelText: 'Tipo',
                  prefixIcon: Icon(
                    _tipoSeleccionado == 'ingreso'
                        ? Icons.arrow_upward
                        : Icons.arrow_downward,
                    color: _tipoSeleccionado == 'ingreso'
                        ? Colors.green
                        : Colors.red,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: <DropdownMenuItem<String>>[
                  DropdownMenuItem<String>(
                    value: 'ingreso',
                    child: Row(
                      children: [
                        const Icon(Icons.arrow_upward, color: Colors.green),
                        const SizedBox(width: 10),
                        const Text('Ingreso'),
                      ],
                    ),
                  ),
                  DropdownMenuItem<String>(
                    value: 'gasto',
                    child: Row(
                      children: [
                        const Icon(Icons.arrow_downward, color: Colors.red),
                        const SizedBox(width: 10),
                        const Text('Gasto'),
                      ],
                    ),
                  ),
                ],
                onChanged: (String? value) {
                  setState(() {
                    if (value != null) {
                      _tipoSeleccionado = value;
                    }
                  });
                },
              ),

              const SizedBox(height: 20),

              // Color - DropdownButtonFormField corregido
              DropdownButtonFormField<String>(
                initialValue: _colorSeleccionado,
                decoration: InputDecoration(
                  labelText: 'Color',
                  prefixIcon: const Icon(Icons.color_lens),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: _colores.map<DropdownMenuItem<String>>((color) {
                  return DropdownMenuItem<String>(
                    value: color['valor'],
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Color(
                              int.parse(
                                color['valor'].replaceFirst('#', '0xFF'),
                              ),
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(color['nombre'] as String),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    if (value != null) {
                      _colorSeleccionado = value;
                    }
                  });
                },
              ),

              const SizedBox(height: 30),

              // Botones
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await _guardarCategoria();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        esEditar ? 'Actualizar' : 'Guardar',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (mounted) {
                          Navigator.pop(context);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Cancelar',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
