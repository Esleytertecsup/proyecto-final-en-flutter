import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart'; // Paquete para formato de fechas
import 'package:money_track_app/models/expense.dart';
import 'package:money_track_app/providers/expense_provider.dart';

// Definimos un formato de fecha simple para mostrarla al usuario
final formatter = DateFormat.yMd('es_ES'); 

class ExpenseForm extends ConsumerStatefulWidget {
  final Expense? expenseToEdit; // Gasto opcional para el modo edición

  const ExpenseForm({super.key, this.expenseToEdit});

  @override
  ConsumerState<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends ConsumerState<ExpenseForm> {
  // --- Variables de Estado del Formulario ---
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  
  // Variables para la fecha y la categoría
  DateTime? _selectedDate;
  String? _selectedCategory;
  
  bool _isLoading = false;

  // --- Inicialización y Limpieza ---
  @override
  void initState() {
    super.initState();
    // Si hay un gasto para editar, inicializamos los campos con sus valores
    if (widget.expenseToEdit != null) {
      final expense = widget.expenseToEdit!;
      _titleController.text = expense.title;
      _amountController.text = expense.amount.toString();
      _selectedDate = expense.date;
      _selectedCategory = expense.category;
    } else {
      // Si es un nuevo gasto, inicializamos la fecha con hoy y la categoría con la primera opción
      _selectedDate = DateTime.now();
      _selectedCategory = expenseCategories[0];
    }
  }

  @override
  void dispose() {
    // Es crucial liberar los controladores de texto cuando el widget se destruye
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  // --- Funciones Auxiliares ---

  // Muestra el selector de fecha (Date Picker)
  void _presentDatePicker() async {
    final now = DateTime.now();
    final firstDate = DateTime(now.year - 5); // 5 años atrás
    
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: firstDate,
      lastDate: now,
    );
    
    if (pickedDate != null) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  // Valida y envía el formulario (Agregar o Editar)
  void _submitExpenseData() async {
    // 1. Validación de la cantidad
    final enteredAmount = double.tryParse(_amountController.text);
    final amountIsInvalid = enteredAmount == null || enteredAmount <= 0;

    // 2. Validación de otros campos
    if (_titleController.text.trim().isEmpty ||
        amountIsInvalid ||
        _selectedDate == null ||
        _selectedCategory == null) 
    {
      // Muestra un mensaje de error al usuario
      _showAlertDialog(
        'Datos Inválidos', 
        'Asegúrate de haber ingresado un título, una cantidad válida, una fecha y una categoría.',
      );
      return;
    }
    
    // 3. Creación/Actualización del objeto Gasto
    final newExpenseData = Expense(
      title: _titleController.text.trim(),
      amount: enteredAmount,
      date: _selectedDate!,
      category: _selectedCategory!,
    );
    
    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.expenseToEdit == null) {
        // Modo Agregar: Llama a la función addExpense del provider
        await ref.read(expenseProvider.notifier).addExpense(newExpenseData);
        _showSnackbar('Gasto agregado exitosamente!');
      } else {
        // Modo Editar: Crea una copia con el key original de Hive
        final updatedExpense = newExpenseData.copyWith(
          title: newExpenseData.title,
          amount: newExpenseData.amount,
          date: newExpenseData.date,
          category: newExpenseData.category,
        );
        // Asigna el key (ID) original del objeto a editar
        updatedExpense.key = widget.expenseToEdit!.key; 
        
        await ref.read(expenseProvider.notifier).updateExpense(updatedExpense);
        _showSnackbar('Gasto actualizado exitosamente!');
      }
      
      // Cierra el formulario después de la operación exitosa
      if (mounted) {
        Navigator.pop(context);
      }
      
    } catch (e) {
      _showAlertDialog(
        'Error de Persistencia', 
        'No se pudo guardar el gasto. Detalles: $e',
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  // Muestra un Snackbar de confirmación
  void _showSnackbar(String message) {
     if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  // Muestra un diálogo de alerta
  void _showAlertDialog(String title, String content) {
    if (mounted) {
        showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
                title: Text(title),
                content: Text(content),
                actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('OK'),
                    ),
                ],
            ),
        );
    }
  }

  // --- Estructura del Widget ---
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Ocupa solo el espacio necesario
        children: [
          Text(
            widget.expenseToEdit == null ? 'Nuevo Gasto' : 'Editar Gasto',
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          
          // Campo de Título
          TextField(
            controller: _titleController,
            maxLength: 50,
            keyboardType: TextInputType.text,
            decoration: const InputDecoration(
              labelText: 'Título del Gasto',
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
              prefixIcon: Icon(Icons.description),
            ),
            enabled: !_isLoading,
          ),
          
          // Fila: Cantidad y Categoría
          Row(
            children: [
              // Campo de Cantidad
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Cantidad',
                    prefixText: '\$ ',
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  enabled: !_isLoading,
                ),
              ),
              const SizedBox(width: 16),
              
              // Selector de Categoría (Dropdown)
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: expenseCategories
                      .map((category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ))
                      .toList(),
                  onChanged: _isLoading ? null : (value) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Fila: Fecha y Botones
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Muestra la fecha seleccionada
              Expanded(
                child: Text(
                  'Fecha: ${formatter.format(_selectedDate!)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              
              // Botón para abrir el Date Picker
              IconButton(
                onPressed: _isLoading ? null : _presentDatePicker,
                icon: const Icon(Icons.calendar_month),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Botones de Acción (Guardar/Cancelar)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // Botón Cancelar
              TextButton(
                onPressed: _isLoading ? null : () {
                  Navigator.pop(context); // Cierra el modal
                },
                child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
              ),
              const SizedBox(width: 8),
              
              // Botón Guardar/Editar
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _submitExpenseData,
                icon: _isLoading 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      ) 
                    : Icon(widget.expenseToEdit == null ? Icons.save : Icons.edit),
                label: Text(widget.expenseToEdit == null ? 'Guardar Gasto' : 'Actualizar', style: const TextStyle(fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}