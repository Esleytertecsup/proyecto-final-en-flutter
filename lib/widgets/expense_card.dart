import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:money_track_app/models/expense.dart';
import 'package:money_track_app/providers/expense_provider.dart';

// Definimos el formato de moneda (ajustable según la configuración regional)
final currencyFormatter = NumberFormat.currency(locale: 'es_ES', symbol: '\$');

class ExpenseCard extends StatelessWidget {
  const ExpenseCard({
    super.key,
    required this.expense,
    required this.onEdit,
  });

  final Expense expense;
  final Function(Expense) onEdit;

  // Función para obtener el color de fondo basado en la categoría
  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Comida':
        return Colors.red.shade100;
      case 'Vivienda':
        return Colors.blue.shade100;
      case 'Transporte':
        return Colors.green.shade100;
      case 'Servicios':
        return Colors.purple.shade100;
      case 'Entretenimiento':
        return Colors.yellow.shade100;
      case 'Alimentos':
        return Colors.teal.shade100;
      default:
        return Colors.grey.shade200;
    }
  }

  // Función para obtener el icono basado en la categoría
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Comida':
        return Icons.fastfood;
      case 'Vivienda':
        return Icons.home;
      case 'Transporte':
        return Icons.directions_bus;
      case 'Servicios':
        return Icons.electrical_services;
      case 'Entretenimiento':
        return Icons.movie;
      case 'Alimentos':
        return Icons.shopping_cart;
      default:
        return Icons.attach_money;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: _getCategoryColor(expense.category), width: 3),
        ),
        child: Row(
          children: [
            // Icono de la Categoría
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _getCategoryColor(expense.category).withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _getCategoryIcon(expense.category),
                color: Theme.of(context).colorScheme.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: 15),

            // Título y Categoría
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    expense.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      // Chip de la categoría
                      Chip(
                        label: Text(
                          expense.category,
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: _getCategoryColor(expense.category),
                        padding: EdgeInsets.zero,
                      ),
                      const SizedBox(width: 8),
                      // Fecha
                      Text(
                        DateFormat.yMd().format(expense.date),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Cantidad y Botón de Edición
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currencyFormatter.format(expense.amount),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                    color: Theme.of(context).colorScheme.error, // Color rojo para gastos
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit, size: 20),
                  color: Colors.blueGrey,
                  onPressed: () => onEdit(expense),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}