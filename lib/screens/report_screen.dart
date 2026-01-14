import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../repositories/transaccion_repository.dart';
import '../repositories/categoria_repository.dart';
import '../models/gestiontransaccion_models.dart';
import '../models/gestioncategoria_models.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final RepositoryTransaccionModels _transRepo = RepositoryTransaccionModels();
  final RepositoryCategoriaModels _catRepo = RepositoryCategoriaModels();

  double _totalIngresos = 0;
  double _totalGastos = 0;
  double _balance = 0;
  List<GestionTransaccionModels> _transacciones = [];
  List<GestionCategoriaModels> _categorias = [];

  // Datos para gráficos
  Map<int, String> _nombresCategorias = {};
  Map<String, double> _gastosPorCategoria = {};
  Map<String, double> _ingresosPorCategoria = {};
  Map<String, double> _transaccionesPorMes = {};

  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _generarReporte();
  }

  Future<void> _generarReporte() async {
    setState(() => _cargando = true);

    try {
      _transacciones = await _transRepo.getAll();
      _categorias = await _catRepo.getAll();

      // Crear mapa de nombres de categorías
      _nombresCategorias = {for (var cat in _categorias) cat.id!: cat.nombre};

      // Calcular totales y agrupar datos
      _totalIngresos = 0;
      _totalGastos = 0;
      _gastosPorCategoria.clear();
      _ingresosPorCategoria.clear();
      _transaccionesPorMes.clear();

      for (var trans in _transacciones) {
        final categoriaNombre =
            _nombresCategorias[trans.categoriaId] ?? 'Sin categoría';
        final mes = _obtenerMes(trans.fecha);

        if (trans.tipo == 'ingreso') {
          _totalIngresos += trans.monto;
          _ingresosPorCategoria[categoriaNombre] =
              (_ingresosPorCategoria[categoriaNombre] ?? 0) + trans.monto;
        } else {
          _totalGastos += trans.monto;
          _gastosPorCategoria[categoriaNombre] =
              (_gastosPorCategoria[categoriaNombre] ?? 0) + trans.monto;
        }

        // Agrupar por mes
        _transaccionesPorMes[mes] =
            (_transaccionesPorMes[mes] ?? 0) + trans.monto;
      }

      _balance = _totalIngresos - _totalGastos;
    } catch (e) {
      debugPrint('Error al generar reporte: $e');
    }

    setState(() => _cargando = false);
  }

  String _obtenerMes(String fecha) {
    try {
      final partes = fecha.split('-');
      if (partes.length >= 2) {
        final mes = int.parse(partes[1]);
        return _nombresMeses[mes - 1];
      }
    } catch (e) {
      debugPrint('Error al parsear fecha: $fecha');
    }
    return 'Mes desconocido';
  }

  final List<String> _nombresMeses = [
    'Ene',
    'Feb',
    'Mar',
    'Abr',
    'May',
    'Jun',
    'Jul',
    'Ago',
    'Sep',
    'Oct',
    'Nov',
    'Dic',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes Financieros'),
        backgroundColor: Colors.purple,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _generarReporte,
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _generarReporte,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Resumen general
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
                            'Resumen General',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildResumenItem(
                            'Ingresos Totales',
                            _totalIngresos,
                            Colors.green,
                          ),
                          const SizedBox(height: 10),
                          _buildResumenItem(
                            'Gastos Totales',
                            _totalGastos,
                            Colors.red,
                          ),
                          const SizedBox(height: 10),
                          _buildResumenItem(
                            'Balance Final',
                            _balance,
                            _balance >= 0 ? Colors.blue : Colors.orange,
                          ),
                          const SizedBox(height: 20),
                          LinearProgressIndicator(
                            value: _totalIngresos > 0
                                ? _totalGastos / _totalIngresos
                                : 0,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _totalGastos > _totalIngresos
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Relación Gastos/Ingresos: ${_totalIngresos > 0 ? ((_totalGastos / _totalIngresos) * 100).toStringAsFixed(1) : '0'}%',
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

                  // Gráfico de barras: Ingresos vs Gastos
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Ingresos vs Gastos',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 200,
                            child: BarChart(
                              BarChartData(
                                alignment: BarChartAlignment.spaceAround,
                                maxY:
                                    (_totalIngresos > _totalGastos
                                        ? _totalIngresos
                                        : _totalGastos) *
                                    1.2,
                                barGroups: [
                                  BarChartGroupData(
                                    x: 0,
                                    barRods: [
                                      BarChartRodData(
                                        toY: _totalIngresos,
                                        color: Colors.green,
                                        width: 30,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ],
                                    showingTooltipIndicators: [0],
                                  ),
                                  BarChartGroupData(
                                    x: 1,
                                    barRods: [
                                      BarChartRodData(
                                        toY: _totalGastos,
                                        color: Colors.red,
                                        width: 30,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ],
                                    showingTooltipIndicators: [0],
                                  ),
                                ],
                                borderData: FlBorderData(show: false),
                                gridData: FlGridData(show: false),
                                titlesData: FlTitlesData(
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        switch (value.toInt()) {
                                          case 0:
                                            return const Padding(
                                              padding: EdgeInsets.only(
                                                top: 8.0,
                                              ),
                                              child: Text(
                                                'Ingresos',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            );
                                          case 1:
                                            return const Padding(
                                              padding: EdgeInsets.only(
                                                top: 8.0,
                                              ),
                                              child: Text(
                                                'Gastos',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.red,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            );
                                          default:
                                            return const Text('');
                                        }
                                      },
                                    ),
                                  ),
                                  leftTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      getTitlesWidget: (value, meta) {
                                        return Text(
                                          'Bs. ${value.toInt()}',
                                          style: const TextStyle(fontSize: 10),
                                        );
                                      },
                                      reservedSize: 40,
                                    ),
                                  ),
                                  topTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                  rightTitles: AxisTitles(
                                    sideTitles: SideTitles(showTitles: false),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Gráfico de gastos por categoría
                  if (_gastosPorCategoria.isNotEmpty)
                    Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Gastos por Categoría',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 250,
                              child: BarChart(
                                BarChartData(
                                  alignment: BarChartAlignment.spaceBetween,
                                  maxY:
                                      _gastosPorCategoria.values.reduce(
                                        (a, b) => a > b ? a : b,
                                      ) *
                                      1.2,
                                  barTouchData: BarTouchData(
                                    enabled: true,
                                    touchTooltipData: BarTouchTooltipData(
                                      getTooltipItem:
                                          (group, groupIndex, rod, rodIndex) {
                                            final categoria =
                                                _gastosPorCategoria.keys
                                                    .elementAt(groupIndex);
                                            return BarTooltipItem(
                                              '$categoria\n',
                                              const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text:
                                                      'Bs. ${rod.toY.toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                    ),
                                  ),
                                  barGroups: List.generate(
                                    _gastosPorCategoria.length,
                                    (index) {
                                      final categoria = _gastosPorCategoria.keys
                                          .elementAt(index);
                                      final valor = _gastosPorCategoria.values
                                          .elementAt(index);
                                      return BarChartGroupData(
                                        x: index,
                                        barRods: [
                                          BarChartRodData(
                                            toY: valor,
                                            color: _getColorForIndex(index),
                                            width: 25,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ],
                                        showingTooltipIndicators: [0],
                                      );
                                    },
                                  ),
                                  borderData: FlBorderData(show: false),
                                  gridData: FlGridData(show: false),
                                  titlesData: FlTitlesData(
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          if (value.toInt() <
                                              _gastosPorCategoria.length) {
                                            final categoria =
                                                _gastosPorCategoria.keys
                                                    .elementAt(value.toInt());
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                top: 8.0,
                                              ),
                                              child: Text(
                                                _abreviarTexto(categoria, 8),
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            );
                                          }
                                          return const Text('');
                                        },
                                      ),
                                    ),
                                    leftTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          return Text(
                                            'Bs. ${value.toInt()}',
                                            style: const TextStyle(
                                              fontSize: 10,
                                            ),
                                          );
                                        },
                                        reservedSize: 40,
                                      ),
                                    ),
                                    topTitles: AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    rightTitles: AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Gráfico de ingresos por categoría
                  if (_ingresosPorCategoria.isNotEmpty &&
                      _ingresosPorCategoria.length > 1)
                    Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ingresos por Categoría',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 250,
                              child: BarChart(
                                BarChartData(
                                  alignment: BarChartAlignment.spaceBetween,
                                  maxY:
                                      _ingresosPorCategoria.values.reduce(
                                        (a, b) => a > b ? a : b,
                                      ) *
                                      1.2,
                                  barTouchData: BarTouchData(
                                    enabled: true,
                                    touchTooltipData: BarTouchTooltipData(
                                      getTooltipItem:
                                          (group, groupIndex, rod, rodIndex) {
                                            final categoria =
                                                _ingresosPorCategoria.keys
                                                    .elementAt(groupIndex);
                                            return BarTooltipItem(
                                              '$categoria\n',
                                              const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text:
                                                      'Bs. ${rod.toY.toStringAsFixed(2)}',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                    ),
                                  ),
                                  barGroups: List.generate(
                                    _ingresosPorCategoria.length,
                                    (index) {
                                      final categoria = _ingresosPorCategoria
                                          .keys
                                          .elementAt(index);
                                      final valor = _ingresosPorCategoria.values
                                          .elementAt(index);
                                      return BarChartGroupData(
                                        x: index,
                                        barRods: [
                                          BarChartRodData(
                                            toY: valor,
                                            color: _getColorForIndex(index),
                                            width: 25,
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                        ],
                                        showingTooltipIndicators: [0],
                                      );
                                    },
                                  ),
                                  borderData: FlBorderData(show: false),
                                  gridData: FlGridData(show: false),
                                  titlesData: FlTitlesData(
                                    bottomTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          if (value.toInt() <
                                              _ingresosPorCategoria.length) {
                                            final categoria =
                                                _ingresosPorCategoria.keys
                                                    .elementAt(value.toInt());
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                top: 8.0,
                                              ),
                                              child: Text(
                                                _abreviarTexto(categoria, 8),
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            );
                                          }
                                          return const Text('');
                                        },
                                      ),
                                    ),
                                    leftTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                        showTitles: true,
                                        getTitlesWidget: (value, meta) {
                                          return Text(
                                            'Bs. ${value.toInt()}',
                                            style: const TextStyle(
                                              fontSize: 10,
                                            ),
                                          );
                                        },
                                        reservedSize: 40,
                                      ),
                                    ),
                                    topTitles: AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                    rightTitles: AxisTitles(
                                      sideTitles: SideTitles(showTitles: false),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Estadísticas en tarjetas
                  const Text(
                    'Estadísticas',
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
                      _buildStatCard(
                        'Transacciones Totales',
                        _transacciones.length.toString(),
                        Icons.list_alt,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        'Promedio Ingresos',
                        _totalIngresos > 0 &&
                                _transacciones
                                    .where((t) => t.tipo == 'ingreso')
                                    .isNotEmpty
                            ? 'Bs. ${(_totalIngresos / _transacciones.where((t) => t.tipo == 'ingreso').length).toStringAsFixed(2)}'
                            : 'Bs. 0.00',
                        Icons.trending_up,
                        Colors.green,
                      ),
                      _buildStatCard(
                        'Promedio Gastos',
                        _totalGastos > 0 &&
                                _transacciones
                                    .where((t) => t.tipo == 'gasto')
                                    .isNotEmpty
                            ? 'Bs. ${(_totalGastos / _transacciones.where((t) => t.tipo == 'gasto').length).toStringAsFixed(2)}'
                            : 'Bs. 0.00',
                        Icons.trending_down,
                        Colors.red,
                      ),
                      _buildStatCard(
                        'Días Registrados',
                        _transacciones
                            .map((t) => t.fecha)
                            .toSet()
                            .length
                            .toString(),
                        Icons.calendar_today,
                        Colors.orange,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Lista detallada de distribución
                  if (_gastosPorCategoria.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Distribución Detallada',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ..._gastosPorCategoria.entries.map((entry) {
                              final porcentaje = _totalGastos > 0
                                  ? (entry.value / _totalGastos) * 100
                                  : 0;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            entry.key,
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        Text(
                                          'Bs. ${entry.value.toStringAsFixed(2)} (${porcentaje.toStringAsFixed(1)}%)',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                    LinearProgressIndicator(
                                      value: _totalGastos > 0
                                          ? entry.value / _totalGastos
                                          : 0,
                                      backgroundColor: Colors.grey.shade200,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        _getColorForCategory(entry.key),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildResumenItem(String titulo, double valor, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(titulo, style: const TextStyle(fontSize: 16)),
        Text(
          'Bs. ${valor.toStringAsFixed(2)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 3,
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
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorForCategory(String categoryId) {
    final colors = [
      Colors.red,
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
    ];
    final index = categoryId.hashCode % colors.length;
    return colors[index];
  }

  Color _getColorForIndex(int index) {
    final colors = [
      Colors.red,
      Colors.green,
      Colors.blue,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.amber,
      Colors.cyan,
      Colors.deepPurple,
      Colors.lime,
    ];
    return colors[index % colors.length];
  }

  String _abreviarTexto(String texto, int maxLength) {
    if (texto.length <= maxLength) return texto;
    return '${texto.substring(0, maxLength - 3)}...';
  }
}
