import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {

  WidgetsFlutterBinding.ensureInitialized();


  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LabExam2_Tulang',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
       
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3F51B5), 
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const TodoListPage(),
    );
  }
}


class TodoListPage extends StatefulWidget {
  const TodoListPage({super.key});

  @override
  State<TodoListPage> createState() => _TodoListPageState();
}

class _TodoListPageState extends State<TodoListPage> {
 
  final TextEditingController _taskController = TextEditingController();

  
  final CollectionReference _tasksCollection =
      FirebaseFirestore.instance.collection('tasks');


  Future<void> _addTask() async {
    String taskName = _taskController.text.trim();

    
    if (taskName.isEmpty) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a task name.'),
          backgroundColor: Colors.redAccent,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    
    await _tasksCollection.add({
      'title': taskName,
      'createdAt': FieldValue.serverTimestamp(), 
    });

    
    _taskController.clear();
  }

  
  /// Takes the document [docId]  [currentTitle] 
  Future<void> _editTask(String docId, String currentTitle) async {
    
    TextEditingController editController =
        TextEditingController(text: currentTitle);

    
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Task'),
          content: TextField(
            controller: editController,
            decoration: const InputDecoration(
              hintText: 'Update your task...',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
          ),
          actions: [
    
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
           
            ElevatedButton(
              onPressed: () async {
                String updatedTitle = editController.text.trim();

           
                if (updatedTitle.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Task name cannot be empty.'),
                      backgroundColor: Colors.redAccent,
                      duration: Duration(seconds: 2),
                    ),
                  );
                  return;
                }

              
                await _tasksCollection.doc(docId).update({
                  'title': updatedTitle,
                });

                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  
  /// Deletes a task from Firestore by its document [docId].
  Future<void> _deleteTask(String docId) async {
    await _tasksCollection.doc(docId).delete();
  }

  @override
  void dispose() {
  
    _taskController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(
        title: const Text(
          'LabExam2_Tulang',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        backgroundColor: const Color(0xFF3949AB),
        elevation: 2,
        actions: [
         
          IconButton(
            icon: const Icon(Icons.more_horiz, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),

     
      body: Column(
        children: [
    
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
        
                Expanded(
                  child: TextField(
                    controller: _taskController,
                    decoration: InputDecoration(
                      hintText: 'Add a new task...',
                      hintStyle: TextStyle(color: Colors.grey[500]),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  
                    onSubmitted: (_) => _addTask(),
                  ),
                ),
                const SizedBox(width: 12),
              
                ElevatedButton(
                  onPressed: _addTask,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF3949AB), 
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(14),
                    minimumSize: const Size(50, 50),
                  ),
                  child: const Icon(Icons.add, size: 26),
                ),
              ],
            ),
          ),

          
   
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
  
              stream: _tasksCollection
                  .orderBy('createdAt', descending: false)
                  .snapshots(),
              builder: (context, snapshot) {
               
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

             
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    ),
                  );
                }

               
                final tasks = snapshot.data?.docs ?? [];

              
                if (tasks.isEmpty) {
                  return const Center(
                    child: Text(
                      'No tasks yet. Add one above!',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  );
                }

              
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: tasks.length,
                  itemBuilder: (context, index) {
                    // Extract document data
                    final doc = tasks[index];
                    final String docId = doc.id;
                    final String title = doc['title'] ?? 'Untitled';

                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                    
                        title: Text(
                          title,
                          style: const TextStyle(fontSize: 16),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Edit Button - triggers _editTask (UPDATE operation)
                            IconButton(
                              icon: Icon(
                                Icons.edit,
                                color: Colors.grey[600],
                              ),
                              onPressed: () => _editTask(docId, title),
                              tooltip: 'Edit Task',
                            ),
                            // Delete Button - triggers _deleteTask (DELETE operation)
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                              ),
                              onPressed: () => _deleteTask(docId),
                              tooltip: 'Delete Task',
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
