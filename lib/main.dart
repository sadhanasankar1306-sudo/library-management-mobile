import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// For local Android emulator, use 10.0.2.2 instead of localhost.
// After Render deployment, replace this with your Render URL.
const String apiBaseUrl = 'https://library-management-api-pok0.onrender.com';

void main() {
  runApp(const LibraryApp());
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Library Management',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class ApiService {
  static Future<List<Book>> getBooks() async {
    final response = await http.get(Uri.parse('$apiBaseUrl/api/books'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load books');
    }

    final List data = jsonDecode(response.body);
    return data.map((item) => Book.fromJson(item)).toList();
  }

  static Future<String> borrowBook(int userId, int bookId) async {
    final response = await http.post(
      Uri.parse('$apiBaseUrl/api/borrow'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'userId': userId, 'bookId': bookId}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode != 201) {
      throw Exception(data['error'] ?? 'Unable to borrow book');
    }

    return 'Book borrowed successfully';
  }

  static Future<List<Borrowing>> getBorrowings(int userId) async {
    final response = await http.get(
      Uri.parse('$apiBaseUrl/api/users/$userId/borrowings'),
    );

    if (response.statusCode != 200) {
      throw Exception('Unable to load borrowed books');
    }

    final List data = jsonDecode(response.body);
    return data.map((item) => Borrowing.fromJson(item)).toList();
  }
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  void login(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage(userId: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_library, size: 80),
              const SizedBox(height: 16),
              const Text(
                'Library Management',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('Student Login'),
              const SizedBox(height: 32),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              const TextField(
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => login(context),
                  child: const Padding(
                    padding: EdgeInsets.all(14),
                    child: Text('LOGIN'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final int userId;

  const HomePage({super.key, required this.userId});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeContent(userId: widget.userId),
      MyBooksPage(userId: widget.userId),
      const ProfilePage(),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Library Management')),
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.book_outlined),
            selectedIcon: Icon(Icons.book),
            label: 'My Books',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeContent extends StatefulWidget {
  final int userId;

  const HomeContent({super.key, required this.userId});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  late Future<List<Book>> futureBooks;
  String search = '';

  @override
  void initState() {
    super.initState();
    futureBooks = ApiService.getBooks();
  }

  void refreshBooks() {
    setState(() {
      futureBooks = ApiService.getBooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Book>>(
      future: futureBooks,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off, size: 60),
                  const SizedBox(height: 12),
                  const Text(
                    'Unable to connect to the library server.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: refreshBooks,
                    child: const Text('RETRY'),
                  ),
                ],
              ),
            ),
          );
        }

        final books = snapshot.data ?? [];
        final filtered = books.where((book) {
          final q = search.toLowerCase();
          return book.title.toLowerCase().contains(q) ||
              book.author.toLowerCase().contains(q) ||
              book.category.toLowerCase().contains(q);
        }).toList();

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Welcome, Student 👋',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (value) => setState(() => search = value),
              decoration: const InputDecoration(
                hintText: 'Search books...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '${filtered.length} Books',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...filtered.map(
              (book) => Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.menu_book),
                  ),
                  title: Text(book.title),
                  subtitle: Text('${book.author} • ${book.category}'),
                  trailing: book.available
                      ? const Chip(label: Text('Available'))
                      : const Chip(label: Text('Issued')),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookDetailsPage(
                          book: book,
                          userId: widget.userId,
                        ),
                      ),
                    );
                    refreshBooks();
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class BookDetailsPage extends StatelessWidget {
  final Book book;
  final int userId;

  const BookDetailsPage({
    super.key,
    required this.book,
    required this.userId,
  });

  Future<void> borrow(BuildContext context) async {
    try {
      final message = await ApiService.borrowBook(userId, book.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      Navigator.pop(context);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Details')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(child: Icon(Icons.menu_book, size: 110)),
            const SizedBox(height: 24),
            Text(
              book.title,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text('Author: ${book.author}',
                style: const TextStyle(fontSize: 17)),
            Text('Category: ${book.category}',
                style: const TextStyle(fontSize: 17)),
            const SizedBox(height: 20),
            Text(
              book.available ? 'Status: Available' : 'Status: Currently Issued',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: book.available ? Colors.green : Colors.red,
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: book.available ? () => borrow(context) : null,
                child: const Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('BORROW BOOK'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyBooksPage extends StatefulWidget {
  final int userId;

  const MyBooksPage({super.key, required this.userId});

  @override
  State<MyBooksPage> createState() => _MyBooksPageState();
}

class _MyBooksPageState extends State<MyBooksPage> {
  late Future<List<Borrowing>> futureBorrowings;

  @override
  void initState() {
    super.initState();
    futureBorrowings = ApiService.getBorrowings(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Borrowing>>(
      future: futureBorrowings,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Unable to load My Books'));
        }

        final books = snapshot.data ?? [];

        if (books.isEmpty) {
          return const Center(child: Text('No borrowed books yet.'));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'My Books',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...books.map(
              (book) => Card(
                child: ListTile(
                  leading: const Icon(Icons.book),
                  title: Text(book.title),
                  subtitle: Text(
                    '${book.author}\nDue date: ${book.dueDate}',
                  ),
                  isThreeLine: true,
                  trailing: Chip(
                    label: Text(
                      book.returnedAt == null ? 'Borrowed' : 'Returned',
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: const [
        CircleAvatar(
          radius: 48,
          child: Icon(Icons.person, size: 50),
        ),
        SizedBox(height: 16),
        Center(
          child: Text(
            'Demo Student',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(height: 8),
        Center(child: Text('student@example.com')),
        SizedBox(height: 30),
        ListTile(
          leading: Icon(Icons.history),
          title: Text('Borrowing History'),
          trailing: Icon(Icons.chevron_right),
        ),
        ListTile(
          leading: Icon(Icons.settings),
          title: Text('Settings'),
          trailing: Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class Book {
  final int id;
  final String title;
  final String author;
  final String category;
  final bool available;

  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.available,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      category: json['category'],
      available: json['available'] == true,
    );
  }
}

class Borrowing {
  final int id;
  final String title;
  final String author;
  final String dueDate;
  final String? returnedAt;

  const Borrowing({
    required this.id,
    required this.title,
    required this.author,
    required this.dueDate,
    required this.returnedAt,
  });

  factory Borrowing.fromJson(Map<String, dynamic> json) {
    return Borrowing(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      dueDate: json['due_date'].toString().split('T').first,
      returnedAt: json['returned_at']?.toString(),
    );
  }
}
