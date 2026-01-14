import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _monedaSeleccionada = 'Bs.';
  bool _notificacionesActivadas = true;
  bool _modoOscuro = false;

  final List<String> _monedas = ['Bs.', '\$', '€', '£'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes'),
        backgroundColor: Colors.blueGrey,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Moneda
          Card(
            child: ListTile(
              leading: const Icon(Icons.currency_exchange, color: Colors.blue),
              title: const Text('Moneda'),
              subtitle: const Text('Selecciona tu moneda principal'),
              trailing: DropdownButton<String>(
                value: _monedaSeleccionada,
                items: _monedas.map((moneda) {
                  return DropdownMenuItem(value: moneda, child: Text(moneda));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _monedaSeleccionada = value!;
                  });
                },
              ),
            ),
          ),

          const SizedBox(height: 10),

          // Notificaciones
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.notifications, color: Colors.orange),
              title: const Text('Notificaciones'),
              subtitle: const Text('Activar/desactivar notificaciones'),
              value: _notificacionesActivadas,
              onChanged: (value) {
                setState(() {
                  _notificacionesActivadas = value;
                });
              },
            ),
          ),

          const SizedBox(height: 10),

          // Modo oscuro
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode, color: Colors.purple),
              title: const Text('Modo Oscuro'),
              subtitle: const Text('Activar tema oscuro'),
              value: _modoOscuro,
              onChanged: (value) {
                setState(() {
                  _modoOscuro = value;
                });
              },
            ),
          ),

          const SizedBox(height: 20),

          // Información de la app
          Card(
            child: const ListTile(
              leading: Icon(Icons.info, color: Colors.green),
              title: Text('Información de la Aplicación'),
              subtitle: Text(
                'Versión 1.0.0\nDesarrollado por Anthony Monta y Karen Barcia',
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Botones de acción
          ElevatedButton.icon(
            onPressed: () {
              // Exportar datos
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Funcionalidad de exportación en desarrollo'),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            icon: const Icon(Icons.download),
            label: const Text('Exportar Datos'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),

          const SizedBox(height: 10),

          ElevatedButton.icon(
            onPressed: () {
              // Limpiar datos
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Limpiar Datos'),
                  content: const Text(
                    '¿Está seguro de eliminar todos los datos? '
                    'Esta acción no se puede deshacer.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancelar'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Funcionalidad de limpieza en desarrollo',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      },
                      child: const Text(
                        'Limpiar',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.delete_sweep),
            label: const Text('Limpiar Todos los Datos'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),

          const SizedBox(height: 10),

          TextButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/team');
            },
            icon: const Icon(Icons.people),
            label: const Text('Ver Equipo de Desarrollo'),
          ),
        ],
      ),
    );
  }
}
