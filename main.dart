import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/zametc_cubit.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Заметки',
      debugShowCheckedModeBanner: false,
      home: BlocProvider(
        create: (context) => ZametcCubit(),
        child: NotesPage(),
      ),
    );
  }
}

class NotesPage extends StatefulWidget {
  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final TextEditingController controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _openNote(String text) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Заметка'),
        content: SingleChildScrollView(child: Text(text)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Заметки')),
      body: BlocBuilder<ZametcCubit, ZametcState>(
        builder: (context, state) {
          final cubit = context.read<ZametcCubit>();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: 'Введите текст',
                    border: OutlineInputBorder(),
                    enabledBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey),
                    ),
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  cubit.save(controller.text);
                  controller.clear();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: Text(cubit.editIndex == -1 ? 'Сохранить' : 'Обновить'),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: cubit.notes.length,
                  itemBuilder: (context, index) {
                    final note = cubit.notes[index];

                    return Dismissible(
                      key: ValueKey('$index-${note.text}-${note.isImportant}'),
                      background: Container(
                        color: Colors.red.shade200,
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Icon(Icons.star_border, color: Colors.white),
                      ),
                      secondaryBackground: Container(
                        color: Colors.red.shade400,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          cubit.setNotImportant(index);
                          return false;
                        }
                        return true;
                      },
                      onDismissed: (direction) {
                        if (direction == DismissDirection.endToStart) {
                          cubit.delete(index);
                        }
                      },
                      child: GestureDetector(
                        onDoubleTap: () => cubit.toggleImportant(index),
                        child: Card(
                          color: note.isImportant ? Colors.red.shade50 : null,
                          child: ListTile(
                            onTap: () => _openNote(note.text),
                            onLongPress: () {
                              cubit.edit(index);
                              controller.text = note.text;
                              controller.selection = TextSelection.fromPosition(
                                TextPosition(offset: controller.text.length),
                              );
                            },
                            title: Row(
                              children: [
                                if (note.isImportant)
                                  Padding(
                                    padding: const EdgeInsets.only(right: 6),
                                    child: Icon(Icons.star,
                                        color: Colors.red.shade400, size: 20),
                                  ),
                                Expanded(child: Text(note.text)),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit,
                                      color: Colors.red.shade400),
                                  onPressed: () {
                                    cubit.edit(index);
                                    controller.text = note.text;
                                    controller.selection =
                                        TextSelection.fromPosition(
                                      TextPosition(
                                          offset: controller.text.length),
                                    );
                                  },
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete,
                                      color: Colors.red.shade400),
                                  onPressed: () => cubit.delete(index),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}