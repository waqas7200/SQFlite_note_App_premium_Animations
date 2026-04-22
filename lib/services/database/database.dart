import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:widget_practice/model/noteModel/noteModel.dart';

class MyDb{
  Future <Database> database()async{
    final db = openDatabase(
      join(await getDatabasesPath(), 'notes_database.db'),
     
      onCreate: (db, version) {
       
        return db.execute(
          'CREATE TABLE notes(id INTEGER PRIMARY KEY, title TEXT, body INTEGER)',
        );
      },
     
      version: 1,
    );
  return db;
  }
  Future<List<NoteModel>> getNote()async{
    List<NoteModel>notes=[];
    final db=await database();
    final data=await db.query('notes');
    for(var note in data){
      NoteModel myNote=NoteModel.fromMap(note);
      notes.add(myNote);
    }
    return notes;
  }

 Future< void> insertNote(NoteModel note)async{
    final db=await database();
   await db.insert('notes', note.toMap(), conflictAlgorithm: ConflictAlgorithm.replace,);
  }

  Future< void>  updateNote(NoteModel note)async{
    final db=await database();
    await db.update('notes', note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future< void>  deleteNote(NoteModel note)async{
    final db=await database();
    await db.delete('notes',
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }
}