import 'package:flutter/material.dart';
import '../../models/gestiontransaccion_models.dart';
import '../../models/gestioncategoria_models.dart';
import '../../repositories/transaccion_repository.dart';
import '../../repositories/categoria_repository.dart';

class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({super.key});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montoController = TextEditingController();
  final _descripcionController = TextEditingController();

  String _tipoSeleccionado = 'gasto';
  int? _categoriaSeleccionadaId;
  DateTime _fechaSeleccionada = DateTime.now();

  GestionTransaccionModels? _transaccion;
  final RepositoryTransaccionModels _transRepo = RepositoryTransaccionModels();
  final RepositoryCategoriaModels _catRepo = RepositoryCategoriaModels();

  List<GestionCategoriaModels> _categorias = [];
  List<GestionCategoriaModels> _categoriasFiltradas = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cargarDatos();
    });
  }

  void _cargarDatos() async {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args != null) {
      if (args is GestionTransaccionModels) {
        _transaccion = args;
        _montoController.text = _transaccion!.monto.toString();
        _descripcionController.text = _transaccion!.descripcion ?? '';
        _tipoSeleccionado = _transaccion!.tipo;
        _categoriaSeleccionadaId = _transaccion!.categoriaId;
        _fechaSeleccionada = DateTime.parse(_transaccion!.fecha);
      } else if (args is Map<String, dynamic>) {
        _tipoSeleccionado = args['tipo'] ?? 'gasto';
      }
    }

    await _cargarCategorias();
    setState(() {});
  }

  Future<void> _cargarCategorias() async {
    try {
      _categorias = await _catRepo.getAll();
      _filtrarCategorias();
    } catch (e) {
      print('Error al cargar categorías: $e');
    }
  }

  void _filtrarCategorias() {
    _categoriasFiltradas = _categorias
        .where((cat) => cat.tipo == _tipoSeleccionado)
        .toList();

    if (_categoriasFiltradas.isNotEmpty && _categoriaSeleccionadaId == null) {
      _categoriaSeleccionadaId = _categoriasFiltradas.first.id;
    }
  }

  Future<void> _seleccionarFecha(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _fechaSeleccionada) {
      setState(() {
        _fechaSeleccionada = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final esEditar = _transaccion != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          esEditar
              ? 'Editar Transacción'
              : _tipoSeleccionado == 'ingreso'
              ? 'Nuevo Ingreso'
              : 'Nuevo Gasto',
        ),
        backgroundColor: _tipoSeleccionado == 'ingreso'
            ? Colors.green
            : Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              const SizedBox(height: 10),

              // Tipo
              DropdownButtonFormField<String>(
                value: _tipoSeleccionado,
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
                items: [
                  DropdownMenuItem(
                    value: 'ingreso',
                    child: Row(
                      children: [
                        const Icon(Icons.arrow_upward, color: Colors.green),
                        const SizedBox(width: 10),
                        const Text('Ingreso'),
                      ],
                    ),
                  ),
                  DropdownMenuItem(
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
                onChanged: (value) {
                  setState(() {
                    _tipoSeleccionado = value!;
                    _categoriaSeleccionadaId = null;
                  });
                  _filtrarCategorias();
                },
              ),

              const SizedBox(height: 20),

              // Monto
              TextFormField(
                controller: _montoController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Monto (Bs.)',
                  hintText: '0.00',
                  prefixIcon: const Icon(Icons.attach_money),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Por favor ingrese un monto';
                  }
                  final monto = double.tryParse(value);
                  if (monto == null) {
                    return 'Ingrese un número válido';
                  }
                  if (monto <= 0) {
                    return 'El monto debe ser mayor a 0';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Descripción
              TextFormField(
                controller: _descripcionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Descripción (opcional)',
                  hintText: 'Ej: Pago de servicios, Compra de alimentos...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Categoría
              DropdownButtonFormField<int>(
                value: _categoriaSeleccionadaId,
                decoration: InputDecoration(
                  labelText: 'Categoría',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: _categoriasFiltradas.map((categoria) {
                  return DropdownMenuItem(
                    value: categoria.id,
                    child: Text(categoria.nombre),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _categoriaSeleccionadaId = value;
                  });
                },
                validator: (value) {
                  if (value == null) {
                    return 'Por favor seleccione una categoría';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Fecha
              InkWell(
                onTap: () => _seleccionarFecha(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Fecha',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_fechaSeleccionada.day.toString().padLeft(2, '0')}/'
                        '${_fechaSeleccionada.month.toString().padLeft(2, '0')}/'
                        '${_fechaSeleccionada.year}',
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Botones
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final transaccion = GestionTransaccionModels(
                            id: _transaccion?.id,
                            monto: double.parse(_montoController.text),
                            tipo: _tipoSeleccionado,
                            categoriaId: _categoriaSeleccionadaId,
                            fecha:
                                '${_fechaSeleccionada.year}-${_fechaSeleccionada.month.toString().padLeft(2, '0')}-${_fechaSeleccionada.day.toString().padLeft(2, '0')}',
                            descripcion: _descripcionController.text.isNotEmpty
                                ? _descripcionController.text
                                : null,
                          );

                          try {
                            if (esEditar) {
                              await _transRepo.edit(transaccion);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Transacción actualizada'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            } else {
                              await _transRepo.create(transaccion);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Transacción creada'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }

                            Navigator.pop(context);
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _tipoSeleccionado == 'ingreso'
                            ? Colors.green
                            : Colors.red,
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
                      onPressed: () => Navigator.pop(context),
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
