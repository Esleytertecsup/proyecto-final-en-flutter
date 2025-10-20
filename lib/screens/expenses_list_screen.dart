import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_track_app/models/expense.dart';
import 'package:money_track_app/providers/expense_provider.dart';
import 'package:money_track_app/widgets/expense_card.dart';
import 'package:money_track_app/widgets/expense_form.dart';

// Esta pantalla muestra la lista de gastos y permite eliminarlos mediante swipe.

class ExpensesListScreen extends ConsumerWidget {
  const ExpensesListScreen({super.key});

  // Función para mostrar el formulario de edición
  void _showEditExpenseSheet(BuildContext context, Expense expenseToEdit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: ExpenseForm(expenseToEdit: expenseToEdit),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Obtener la lista de gastos del provider
    final expenses = ref.watch(expenseProvider);

    // 2. Definir el contenido principal (Lista o Mensaje de Vacío)
    Widget mainContent = Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.list_alt, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          const Text(
            '¡No hay gastos registrados!',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          const Text(
            'Comienza añadiendo uno usando el botón "+" en la parte superior.',
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
        ],
      ),
    );

    // Si hay gastos, mostramos la lista con la funcionalidad de deslizar para eliminar
    if (expenses.isNotEmpty) {
      mainContent = ListView.builder(
        itemCount: expenses.length,
        itemBuilder: (ctx, index) {
          final expense = expenses[index];
          
          // Swipe-to-Dismiss (Deslizar para eliminar)
          return Dismissible(
            key: ValueKey(expense.key), // Usar el key de Hive como identificador único
            direction: DismissDirection.endToStart, // Solo permitir deslizar de derecha a izquierda
            
            // Diseño del fondo cuando se desliza
            background: Container(
              color: Theme.of(context).colorScheme.error,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: const Icon(
                Icons.delete_forever,
                color: Colors.white,
                size: 35,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: Theme.of(context).colorScheme.error,
              ),
            ),

            // Lógica cuando se confirma la eliminación
            onDismissed: (direction) {
              // 1. Guarda una referencia al gasto eliminado para el "Deshacer"
              final Expense removedExpense = expense;
              
              // 2. Elimina el gasto de Hive
              ref.read(expenseProvider.notifier).deleteExpense(expense);

              // 3. Muestra un Snackbar para Deshacer
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Gasto "${removedExpense.title}" eliminado.'),
                  duration: const Duration(seconds: 4),
                  action: SnackBarAction(
                    label: 'Deshacer',
                    onPressed: () {
                      // Vuelve a agregar el gasto a Hive si el usuario presiona "Deshacer"
                      ref.read(expenseProvider.notifier).addExpense(removedExpense);
                    },
                  ),
                ),
              );
            },
            
            // La tarjeta de gasto que se puede deslizar
            child: ExpenseCard(
              expense: expense,
              onEdit: (exp) => _showEditExpenseSheet(context, exp),
            ),
          );
        },
      );
    }

    return mainContent;
  }
}