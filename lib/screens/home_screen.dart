import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_track_app/providers/expense_provider.dart';
import 'package:money_track_app/screens/dashboard_screen.dart';
import 'package:money_track_app/screens/expenses_list_screen.dart';
import 'package:money_track_app/widgets/expense_form.dart';

// Esta pantalla manejará la navegación principal entre las dos vistas: Gráficos y Lista.

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0; // 0 para Dashboard, 1 para Lista de Gastos

  // Lista de las pantallas que se mostrarán en el body
  final List<Widget> _screens = [
    const DashboardScreen(),
    const ExpensesListScreen(),
  ];

  // Función para manejar la navegación por pestañas
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Función para mostrar el formulario de agregar/editar gasto
  void _showAddExpenseSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Permite que el formulario ocupe más espacio si es necesario
      builder: (BuildContext ctx) {
        // Usamos Padding para evitar que el teclado oculte el formulario
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: const ExpenseForm(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Observa los gastos. Riverpod gestiona la actualización de la UI.
    final expenses = ref.watch(expenseProvider); 
    
    // 2. Control de estado de carga inicial de Hive
    // Usamos el getter público 'isBoxOpen' del notifier
    if (expenses.isEmpty && !ref.watch(expenseProvider.notifier).isBoxOpen) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('MoneyTrack', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: false,
        actions: [
          // Botón para agregar nuevo gasto
          IconButton(
            icon: const Icon(Icons.add_circle_outline, size: 30),
            onPressed: () => _showAddExpenseSheet(context),
            tooltip: 'Agregar nuevo gasto',
          ),
          const SizedBox(width: 8),
        ],
      ),
      
      // Contenido principal de la pantalla
      body: _screens[_selectedIndex],
      
      // Navegación Inferior (BottomNavigationBar)
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Gráficos',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Lista',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        elevation: 10,
      ),
      
      // Botón flotante para agregar
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddExpenseSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
