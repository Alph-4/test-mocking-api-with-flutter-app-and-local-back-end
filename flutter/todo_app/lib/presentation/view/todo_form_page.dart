import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:todo_app/di/injection_container.dart';
import 'package:todo_app/domain/entities/todo_entity.dart';
import 'package:todo_app/presentation/mvi/todo_intent.dart';

/// Page de création ou d'édition d'un todo.
class TodoFormPage extends ConsumerStatefulWidget {
  final TodoEntity? todo;

  const TodoFormPage({super.key, this.todo});

  @override
  ConsumerState<TodoFormPage> createState() => _TodoFormPageState();
}

class _TodoFormPageState extends ConsumerState<TodoFormPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.todo != null) {
      _titleController.text = widget.todo!.title;
      _descriptionController.text = widget.todo!.description;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.todo != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Modifier le todo' : 'Nouveau todo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Titre',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Le titre est requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(isEditing ? 'Enregistrer' : 'Créer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    final ref = this.ref;
    if (!_formKey.currentState!.validate()) return;

    final viewModel = ref.read(todoViewModelProvider.notifier);

    if (widget.todo != null) {
      viewModel.sendIntent(
        UpdateTodoIntent(
          id: widget.todo!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
        ),
      );
    } else {
      viewModel.sendIntent(
        CreateTodoIntent(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
        ),
      );
    }

    if (!context.mounted) return;
    Navigator.of(context).pop(true);
  }
}