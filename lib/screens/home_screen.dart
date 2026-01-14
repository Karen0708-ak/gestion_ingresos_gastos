import 'package:flutter/material.dart';
import '../repositories/transaccion_repository.dart';
import '../models/gestiontransaccion_models.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RepositoryTransaccionModels transRepo = RepositoryTransaccionModels();
  double totalIngresos = 0;
  double totalGastos = 0;
  double balance = 0;
  bool cargando = true;
  List<GestionTransaccionModels> ultimasTransacciones = [];

  @override
  void initState() {
    super.initState();
    _cargarResumen();
  }

  Future<void> _cargarResumen() async {
    setState(() => cargando = true);

    try {
      final todasTransacciones = await transRepo.getAll();

      // Calcular totales
      totalIngresos = 0;
      totalGastos = 0;

      for (var trans in todasTransacciones) {
        if (trans.tipo == 'ingreso') {
          totalIngresos += trans.monto;
        } else {
          totalGastos += trans.monto;
        }
      }

      balance = totalIngresos - totalGastos;

      // Obtener últimas 5 transacciones
      todasTransacciones.sort((a, b) => b.fecha.compareTo(a.fecha));
      ultimasTransacciones = todasTransacciones.take(5).toList();
    } catch (e) {
      print('Error al cargar resumen: $e');
    }

    setState(() => cargando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inicio - Control Financiero'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/ajustes');
            },
          ),
        ],
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _cargarResumen,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Resumen financiero
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Text(
                            'Resumen Financiero',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatCard(
                                'Ingresos',
                                totalIngresos,
                                Colors.green,
                              ),
                              _buildStatCard('Gastos', totalGastos, Colors.red),
                              _buildStatCard(
                                'Balance',
                                balance,
                                balance >= 0 ? Colors.blue : Colors.orange,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          LinearProgressIndicator(
                            value: totalIngresos > 0
                                ? totalGastos / totalIngresos
                                : 0,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              totalGastos > totalIngresos
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Porcentaje gastos/ingresos: ${totalIngresos > 0 ? ((totalGastos / totalIngresos) * 100).toStringAsFixed(1) : '0'}%',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Acciones rápidas
                  const Text(
                    'Acciones Rápidas',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 1.5,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    children: [
                      _buildActionCard(
                        context,
                        'Registrar Ingreso',
                        Icons.add_circle,
                        Colors.green,
                        '/transacciones/form',
                        {'tipo': 'ingreso'},
                      ),
                      _buildActionCard(
                        context,
                        'Registrar Gasto',
                        Icons.remove_circle,
                        Colors.red,
                        '/transacciones/form',
                        {'tipo': 'gasto'},
                      ),
                      _buildActionCard(
                        context,
                        'Ver Categorías',
                        Icons.category,
                        Colors.blue,
                        '/categorias',
                        null,
                      ),
                      _buildActionCard(
                        context,
                        'Ver Reportes',
                        Icons.bar_chart,
                        Colors.purple,
                        '/reportes',
                        null,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Últimas transacciones
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Últimas Transacciones',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/transacciones');
                        },
                        child: const Text('Ver todas'),
                      ),
                    ],
                  ),

                  if (ultimasTransacciones.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(
                          child: Text(
                            'No hay transacciones registradas',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                    )
                  else
                    ...ultimasTransacciones.map(
                      (trans) => _buildTransactionItem(trans),
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/transacciones/form');
        },
        child: const Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.blue,
      ),
    );
  }

  Widget _buildStatCard(String title, double value, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        const SizedBox(height: 5),
        Text(
          'Bs. ${value.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    String route,
    Map<String, dynamic>? arguments,
  ) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () {
          if (arguments != null) {
            Navigator.pushNamed(context, route, arguments: arguments);
          } else {
            Navigator.pushNamed(context, route);
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionItem(GestionTransaccionModels trans) {
    final isIngreso = trans.tipo == 'ingreso';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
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
        subtitle: Text('Fecha: ${trans.fecha}'),
        trailing: Text(
          '${isIngreso ? '+' : '-'}Bs. ${trans.monto.toStringAsFixed(2)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isIngreso ? Colors.green : Colors.red,
            fontSize: 16,
          ),
        ),
      ),
    );
  }
}
