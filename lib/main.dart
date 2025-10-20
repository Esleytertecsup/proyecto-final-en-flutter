import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/expense.dart';
import 'providers/expense_provider.dart';
import 'screens/home_screen.dart'; 

void main() async {
  // Asegura que los widgets de Flutter estén inicializados antes de usar Hive
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Inicializar Hive (base de datos local)
  await Hive.initFlutter();
  
  // 2. Registrar el adaptador para la clase Expense, generado por build_runner.
  // IMPORTANTE: Asegúrate de haber ejecutado 'dart run build_runner build'
  // Si no lo haces, 'ExpenseAdapter()' causará un error.
  Hive.registerAdapter(ExpenseAdapter()); 

  // 3. Inicializar Riverpod (ProviderScope)
  runApp(
    const ProviderScope(
      child: ExpenseTrackerApp(),
    ),
  );
}

class ExpenseTrackerApp extends ConsumerWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Intentar cargar los gastos iniciales al iniciar la aplicación.
    // Esto disparará la lógica en ExpenseNotifier para abrir la caja de Hive.
    ref.read(expenseProvider.notifier).loadExpenses();

    return MaterialApp(
      title: 'MoneyTrack App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Configuración de tema elegante
        primarySwatch: Colors.blue,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        // Esquema de colores personalizado
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.blue)
            .copyWith(secondary: Colors.teal, error: Colors.red),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
