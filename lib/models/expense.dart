import 'package:hive_flutter/hive_flutter.dart';

// Este archivo se generará automáticamente después de ejecutar el comando build_runner
// Si ves un error aquí, es normal hasta que se genere el archivo.
part 'expense.g.dart'; 

// Usamos anotaciones de Hive para indicar que esta clase debe ser persistida.
@HiveType(typeId: 0) // El typeId debe ser único para cada modelo en Hive
class Expense extends HiveObject {
  // 1. Título del gasto (ej: 'Cena con amigos')
  @HiveField(0)
  final String title;

  // 2. Cantidad del gasto (ej: 45.99)
  @HiveField(1)
  final double amount;

  // 3. Fecha en la que ocurrió el gasto
  @HiveField(2)
  final DateTime date;

  // 4. Categoría del gasto (ej: 'Comida', 'Transporte', 'Vivienda')
  @HiveField(3)
  final String category;

  Expense({
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });

  // Método para crear una copia del gasto, útil para la edición
  Expense copyWith({
    String? title,
    double? amount,
    DateTime? date,
    String? category,
  }) {
    return Expense(
      title: title ?? this.title,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
    );
  }
}
