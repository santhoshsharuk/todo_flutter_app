// lib/screens/todo_list_screen.dart

import 'package:flutter/material.dart';
import 'package:todo/models/todo.dart'; // Import our Todo model
import 'package:intl/intl.dart'; // For date/time formatting
import 'package:flutter/cupertino.dart'; // For modal dialogs and pickers
import 'package:todo/models/icon_type.dart'; // Import IconType enum

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> { // Removed TickerProviderStateMixin as it wasn't used in this screen

  // --- State Variables ---
  List<Todo> _todos = [];
  final TextEditingController _todoTitleController = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  IconType _selectedIcon = IconType.none; // State for icon selection in modal

  // --- Lifecycle Methods ---
  @override
  void initState() {
    super.initState();
    // Initialize some todos to populate the screen for demonstration
    _todos.addAll([
      Todo(
        title: 'Call Elon',
        dueDateTime: DateTime.now().add(const Duration(hours: 1)),
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
        iconType: IconType.none,
      ),
      Todo(
        title: 'Meet Irchick',
        dueDateTime: DateTime.now().add(const Duration(hours: 5)),
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
        iconType: IconType.plant,
      ),
      Todo(
        title: 'Finish dribbble challenge',
        dueDateTime: DateTime.now().add(const Duration(days: 1)),
        createdAt: DateTime.now().subtract(const Duration(hours: 12)),
        iconType: IconType.coffee,
      ),
      Todo(
        title: 'Meet Uriyovich',
        dueDateTime: DateTime.now().add(const Duration(hours: 8)),
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        iconType: IconType.coffee,
      ),
      Todo(
        title: 'Post to sharovary',
        dueDateTime: DateTime.now().add(const Duration(hours: 10)),
        createdAt: DateTime.now().subtract(const Duration(hours: 1)),
        iconType: IconType.none,
      ),
    ]);
    // Sort by due date initially
    _sortTodos();
  }

  @override
  void dispose() {
    _todoTitleController.dispose(); // Dispose the controller
    super.dispose();
  }

  // --- Sorting Helper ---
  void _sortTodos() {
    // Use setState only if you need to trigger a UI rebuild.
    // Sorting itself doesn't require a rebuild unless the UI depends on the order.
    _todos.sort((a, b) {
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }
      if (a.dueDateTime == null && b.dueDateTime == null) return 0;
      if (a.dueDateTime == null) return 1;
      if (b.dueDateTime == null) return -1;
      return a.dueDateTime!.compareTo(b.dueDateTime!);
    });
    // Trigger a UI rebuild after sorting if necessary, but often state changes
    // in _addTodo, _updateTodo, etc., already call setState.
    // If _sortTodos is called independently, you might need setState here.
    // For now, we'll rely on setState being called in the modifying methods.
  }

  // --- Date and Time Formatting ---
  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    final formatter = DateFormat('EEE MMM dd'); // e.g., Mon Jan 30
    final timeFormatter = DateFormat('HH:mm'); // e.g., 11:00 (24-hour format)
    return '${formatter.format(dateTime)} - ${timeFormatter.format(dateTime)}';
  }

  String _formatCurrentDateForHeader() {
    final now = DateTime.now();
    final formatter = DateFormat('EEE MMM dd');
    return formatter.format(now);
  }

  // --- CRUD Operations ---
  void _addTodo(String title, {DateTime? dueDateTime, IconType iconType = IconType.none}) {
    if (title.trim().isEmpty) return;

    final newTodo = Todo(
      title: title,
      dueDateTime: dueDateTime ?? DateTime.now(),
      createdAt: DateTime.now(),
      iconType: iconType,
    );
    setState(() {
      _todos.add(newTodo);
      _sortTodos(); // Re-sort after adding
    });
  }

  void _updateTodo(String id, String newTitle, {DateTime? newDueDateTime, IconType? newIconType}) {
    final todoIndex = _todos.indexWhere((todo) => todo.id == id);
    if (todoIndex != -1) {
      setState(() {
        _todos[todoIndex].title = newTitle;
        if (newDueDateTime != null) _todos[todoIndex].dueDateTime = newDueDateTime;
        if (newIconType != null) _todos[todoIndex].iconType = newIconType;
        _sortTodos(); // Re-sort after updating
      });
    }
  }

  void _toggleTodoCompletion(String id) {
    final todoIndex = _todos.indexWhere((todo) => todo.id == id);
    if (todoIndex != -1) {
      setState(() {
        _todos[todoIndex].isCompleted = !_todos[todoIndex].isCompleted;
        _sortTodos(); // Re-sort after toggling completion
      });
    }
  }

  void _deleteTodo(String id) {
    setState(() {
      _todos.removeWhere((todo) => todo.id == id);
      _sortTodos(); // Re-sort after deleting
    });
  }

  // --- Modal for Add/Edit ---
  void _showAddEditTodoModal({Todo? todoToEdit}) {
    final isEditing = todoToEdit != null;

    // Initialize form values
    _todoTitleController.text = isEditing ? todoToEdit.title : '';
    _selectedDate = isEditing ? todoToEdit.dueDateTime?.toLocal() : DateTime.now();
    _selectedTime = isEditing
        ? TimeOfDay(hour: todoToEdit.dueDateTime?.hour ?? TimeOfDay.now().hour, minute: todoToEdit.dueDateTime?.minute ?? TimeOfDay.now().minute)
        : TimeOfDay.now();
    _selectedIcon = isEditing ? todoToEdit.iconType : IconType.none; // Initialize selected icon for editing

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the modal to take up more height if needed
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)), // More rounded corners
      ),
      builder: (BuildContext modalContext) { // Renamed context to modalContext to avoid confusion
        return StatefulBuilder( // Use StatefulBuilder to manage modal's internal state (date/time pickers, icon selection)
          builder: (context, setModalState) { // 'context' here refers to the modal's context
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom, // Handles keyboard appearing
                left: 20.0,
                right: 20.0,
                top: 20.0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min, // Shrink to fit content
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    isEditing ? 'Edit Task' : 'Add New Task',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _todoTitleController,
                    decoration: InputDecoration(
                      hintText: 'Task title...',
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.8), // Slightly transparent fill
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none, // No border line, just rounded fill
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                    ),
                    style: const TextStyle(fontSize: 16, color: Colors.black87),
                    autofocus: true, // Automatically focus the text field
                  ),
                  const SizedBox(height: 20),

                  // --- Date and Time Selection ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Date Picker Button
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.calendar_today_outlined, size: 18, color: Colors.black54),
                          label: Text(
                            _selectedDate == null ? 'Date' : DateFormat('MMM dd').format(_selectedDate!),
                            style: const TextStyle(color: Colors.black87),
                          ),
                          onPressed: () async {
                            final pickedDate = await showDatePicker(
                              context: context,
                              initialDate: _selectedDate ?? DateTime.now(),
                              firstDate: DateTime.now(), // Can't select past dates
                              lastDate: DateTime(2100), // Far future date
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.light().copyWith( // Use a light theme for the date picker
                                    colorScheme: const ColorScheme.light(
                                      primary: Colors.teal, // Primary color for selection
                                      onPrimary: Colors.white, // Color of text when primary
                                      surface: Colors.white, // Background of the picker
                                      onSurface: Colors.black87, // Text color
                                    ),
                                    dialogBackgroundColor: Colors.white,
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (pickedDate != null) {
                              setModalState(() { // Update modal state
                                _selectedDate = pickedDate;
                                // If time is not set, default it to now for the new date
                                if (_selectedTime == null) {
                                  _selectedTime = TimeOfDay.now();
                                }
                              });
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade300),
                            foregroundColor: Colors.black87,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Time Picker Button
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.access_time_outlined, size: 18, color: Colors.black54),
                          label: Text(
                            _selectedTime == null ? 'Time' : _selectedTime!.format(context),
                            style: const TextStyle(color: Colors.black87),
                          ),
                          onPressed: () async {
                            final pickedTime = await showTimePicker(
                              context: context,
                              initialTime: _selectedTime ?? TimeOfDay.now(),
                              builder: (context, child) {
                                return Theme(
                                  data: ThemeData.light().copyWith( // Use a light theme for the time picker
                                    colorScheme: const ColorScheme.light(
                                      primary: Colors.teal,
                                      onPrimary: Colors.white,
                                      surface: Colors.white,
                                      onSurface: Colors.black87,
                                    ),
                                    dialogBackgroundColor: Colors.white,
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (pickedTime != null) {
                              setModalState(() { // Update modal state
                                _selectedTime = pickedTime;
                                // If date is not set, default it to today for the new time
                                if (_selectedDate == null) {
                                  _selectedDate = DateTime.now();
                                }
                              });
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade300),
                            foregroundColor: Colors.black87,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // --- Icon Selection Row ---
                  Row(
                    children: [
                      const Text("Icon: ", style: TextStyle(fontSize: 16, color: Colors.black87)),
                      // Display currently selected icon (if any)
                      if (_selectedIcon != IconType.none)
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Image.asset(
                            // Dynamic path based on selected icon
                            'assets/icons/${_selectedIcon.toString().split('.').last}.png',
                            width: 28, height: 28,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.error_outline, color: Colors.red), // Fallback icon
                          ),
                        ),
                      Expanded(
                        child: TextButton(
                          onPressed: () {
                            // Simple icon cycling for now. A proper picker would be better.
                            List<IconType> availableIcons = IconType.values.where((icon) => icon != IconType.none).toList();
                            int currentIndex = availableIcons.indexOf(_selectedIcon);
                            // If current icon is 'none' or not in the list, start from 'none'
                            if (currentIndex == -1) currentIndex = -1; // Treat 'none' or unknown as index before the first

                            IconType nextIcon = availableIcons[(currentIndex + 1) % availableIcons.length];

                            setModalState(() {
                              _selectedIcon = nextIcon;
                            });
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.orangeAccent,
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                          ),
                          child: Text(
                            (_selectedIcon == IconType.none) ? 'Add Icon' : 'Change Icon',
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // --- Action Buttons ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.of(context).pop(); // Close the modal
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: Colors.grey.shade300),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(fontSize: 16, color: Colors.black54),
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final title = _todoTitleController.text.trim();
                            if (title.isNotEmpty && _selectedDate != null && _selectedTime != null) {
                              // Combine date and time
                              final finalDueDateTime = DateTime(
                                _selectedDate!.year,
                                _selectedDate!.month,
                                _selectedDate!.day,
                                _selectedTime!.hour,
                                _selectedTime!.minute,
                              );

                              if (isEditing) {
                                _updateTodo(todoToEdit!.id, title, newDueDateTime: finalDueDateTime, newIconType: _selectedIcon);
                              } else {
                                _addTodo(title, dueDateTime: finalDueDateTime, iconType: _selectedIcon);
                              }
                              Navigator.of(context).pop(); // Close the modal after saving
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter task details and select date/time')),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orangeAccent, // Accent color from the image
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ),
                          child: Text(
                            isEditing ? 'Update' : 'Add Task',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20), // Add some space at the bottom
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- Build Method ---
  @override
  Widget build(BuildContext context) {
    // Sorting is handled by _sortTodos() after state changes in modifying methods.

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(left: 5.0),
          child: Row(
            children: [
              const Text(
                'Today',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
              const SizedBox(width: 5),
              Text(
                _formatCurrentDateForHeader(), // Dynamic date like "Mo - Jan 30"
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Colors.black54),
              ),
            ],
          ),
        ),
        backgroundColor: const Color.fromRGBO(245, 248, 250, 1), // Very light background for AppBar
        elevation: 0, // No shadow
        actions: [
          // Add button in AppBar
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, size: 30, color: Colors.orangeAccent), // Accent color for add
            onPressed: () {
              // When opening for a new task, reset the selected icon to 'none'
              _selectedIcon = IconType.none; // Ensure reset for new task
              _showAddEditTodoModal();
            },
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Container(
        color: const Color.fromRGBO(245, 248, 250, 1), // Background color consistent with AppBar
        child: _todos.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // If you have the image:
                    Image.asset(
                      'assets/images/empty_tasks.png', // Placeholder for an empty state image
                      width: 150,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.list_alt, size: 100, color: Colors.grey), // Fallback icon if image is missing
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      "You've got no tasks for today!",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Tap the + to add a new task.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.only(top: 10, bottom: 20), // Padding for the list
                itemCount: _todos.length,
                itemBuilder: (context, index) {
                  final todo = _todos[index];
                  final isCompleted = todo.isCompleted;
                  // Check if task is past due AND not completed
                  final isPastDue = todo.dueDateTime != null && todo.dueDateTime!.isBefore(DateTime.now()) && !isCompleted;

                  return Dismissible(
                    key: Key(todo.id), // Use unique ID for key
                    direction: DismissDirection.endToStart, // Swipe from right to left
                    onDismissed: (direction) {
                      _deleteTodo(todo.id); // Use ID for deletion
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("'$todo.title' deleted"),
                          duration: const Duration(seconds: 1),
                          backgroundColor: Colors.red.shade400,
                        ),
                      );
                    },
                    background: Container(
                      color: Colors.red.shade400,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8), // Match ListTile margin
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                      padding: const EdgeInsets.symmetric(vertical: 10), // Padding inside the card
                      decoration: BoxDecoration(
                        color: isCompleted ? Colors.grey.withOpacity(0.2) : (isPastDue ? Colors.pink.shade50 : Colors.white), // Light pink for past due, grey for completed
                        borderRadius: BorderRadius.circular(20), // More rounded corners
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.15),
                            spreadRadius: 1,
                            blurRadius: 6,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                        leading: Checkbox(
                          value: isCompleted,
                          onChanged: (bool? value) {
                            _toggleTodoCompletion(todo.id); // Use ID for toggling
                          },
                          activeColor: Colors.orangeAccent, // Matching accent color
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)), // Slightly rounded checkbox
                        ),
                        title: Text(
                          todo.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isCompleted ? Colors.grey[700] : Colors.black87,
                            decoration: isCompleted ? TextDecoration.lineThrough : TextDecoration.none, // Line-through for completed
                            decorationColor: isCompleted ? Colors.grey[700] : null,
                          ),
                        ),
                        subtitle: (todo.dueDateTime != null)
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 2),
                                  Text(
                                    _formatDateTime(todo.dueDateTime),
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isPastDue ? Colors.red.shade400 : (isCompleted ? Colors.grey[500] : Colors.grey[600]),
                                      fontWeight: isPastDue ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              )
                            : null, // No subtitle if no due date
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Icon Display
                            if (todo.iconType != IconType.none)
                              Padding(
                                padding: const EdgeInsets.only(right: 10.0),
                                child: Image.asset(
                                  // Dynamically construct the asset path based on the enum value
                                  'assets/icons/${todo.iconType.toString().split('.').last}.png',
                                  width: 30,
                                  height: 30,
                                  // Add error builder for missing assets to prevent crashes
                                  errorBuilder: (context, error, stackTrace) {
                                    print("Error loading icon asset: ${error.toString()}"); // Log error for debugging
                                    return const Icon(Icons.error_outline, color: Colors.red); // Fallback icon
                                  },
                                ),
                              ),
                            // Edit Button
                            IconButton(
                              icon: Icon(Icons.edit_outlined, color: Colors.orangeAccent.shade200), // Accent color
                              onPressed: () => _showAddEditTodoModal(todoToEdit: todo), // Open modal for editing
                            ),
                          ],
                        ),
                        onTap: () {
                          // Tapping the whole tile also toggles completion
                          _toggleTodoCompletion(todo.id);
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}