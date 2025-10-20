import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/expense.dart'; // Importación local del modelo

// Nombre de la caja (colección) donde se guardarán los gastos en Hive
const String _expenseBoxName = 'expenses';

// Lista de categorías para usar en el UI
const List<String> expenseCategories = [
  'Comida',
  'Vivienda',
  'Transporte',
  'Servicios',
  'Entretenimiento',
  'Alimentos',
  'Otro',
];

// 1. Clase que gestiona el estado y la lógica (simula un ViewModel)
class ExpenseNotifier extends StateNotifier<List<Expense>> {
  // Estado inicial: una lista vacía.
  ExpenseNotifier() : super([]);

  // Caja de Hive (Base de datos local)
  // Usamos 'late' porque se inicializa en loadExpenses()
  late Box<Expense> _expenseBox;

  // Inicializa Hive y carga los datos
  Future<void> loadExpenses() async {
    // Si la caja ya está abierta, salimos. Esto previene errores en el hot reload.
    if (Hive.isBoxOpen(_expenseBoxName)) {
      _expenseBox = Hive.box<Expense>(_expenseBoxName);
    } else {
      // Abre o crea la caja de gastos
      _expenseBox = await Hive.openBox<Expense>(_expenseBoxName);
    }

    // Carga todos los gastos existentes y los ordena por fecha descendente
    final loadedExpenses = _expenseBox.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));

    // Asigna el estado
    state = loadedExpenses;
  }

  // Operación: Agregar un nuevo gasto
  Future<void> addExpense(Expense expense) async {
    await _expenseBox.add(expense);
    // Actualiza el estado leyendo directamente de la caja (ordenado)
    state = _expenseBox.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  // Operación: Editar un gasto
  Future<void> updateExpense(Expense expense) async {
    // Usamos el key de Hive (que es el ID interno) para identificar el gasto.
    if (expense.key != null) {
      await expense.save(); // El método save() actualiza el objeto persistido
      // Actualiza el estado
      state = _expenseBox.values.toList()..sort((a, b) => b.date.compareTo(a.date));
    }
  }

  // Operación: Eliminar un gasto
  Future<void> deleteExpense(Expense expense) async {
    await expense.delete(); // El método delete() elimina el objeto persistido
    // Actualiza el estado
    state = _expenseBox.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }
}

// 2. Provider de Riverpod que expone el notificador y la lista de gastos
final expenseProvider = StateNotifierProvider<ExpenseNotifier, List<Expense>>(
  (ref) {
    return ExpenseNotifier();
  },
);
