import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'zametc_state.dart';

class Note {
  String text;
  bool isImportant;

  Note({required this.text, this.isImportant = false});
}

class ZametcCubit extends Cubit<ZametcState> {
  ZametcCubit() : super(ButtonZ());

  List<Note> notes = [];
  int editIndex = -1;

  void save(String text) {
    if (text.trim().isEmpty) return;

    if (editIndex == -1) {
      notes.add(Note(text: text));
    } else {
      notes[editIndex].text = text;
      editIndex = -1;
    }
    emit(ButtonZ());
  }

  void delete(int index) {
    notes.removeAt(index);
    if (editIndex >= index) editIndex--;
    emit(ButtonZ());
  }

  void edit(int index) {
    editIndex = index;
    emit(ButtonZ());
  }

  void toggleImportant(int index) {
    notes[index].isImportant = !notes[index].isImportant;
    emit(ButtonZ());
  }

  void setNotImportant(int index) {
    notes[index].isImportant = false;
    emit(ButtonZ());
  }
}