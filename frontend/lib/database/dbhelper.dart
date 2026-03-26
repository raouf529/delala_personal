import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;
  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('marketplace.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE locations (
        location_id INTEGER PRIMARY KEY AUTOINCREMENT,
        wilaya TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE users (
        user_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_name TEXT NOT NULL,
        user_email TEXT UNIQUE NOT NULL,
        user_phone TEXT,
        user_password TEXT NOT NULL,
        role TEXT NOT NULL,
        profile_photo TEXT,
        city_id INTEGER,
        is_verified INTEGER DEFAULT 0,
        created_at TEXT,
        FOREIGN KEY(city_id) REFERENCES locations(location_id)
      );
    ''');

    await db.execute('''
      CREATE TABLE categories (
        category_id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_name TEXT NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE products (
        product_id INTEGER PRIMARY KEY AUTOINCREMENT,
        seller_id INTEGER,
        category_id INTEGER,
        location_id INTEGER,
        product_name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        condition TEXT,
        status TEXT,
        quantity INTEGER DEFAULT 1,
        created_at TEXT,
        updated_at TEXT,
        FOREIGN KEY(seller_id) REFERENCES users(user_id),
        FOREIGN KEY(category_id) REFERENCES categories(category_id),
        FOREIGN KEY(location_id) REFERENCES locations(location_id)
      );
    ''');

    await db.execute('''
      CREATE TABLE product_images (
        image_id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER,
        image_path TEXT NOT NULL,
        uploaded_at TEXT,
        FOREIGN KEY(product_id) REFERENCES products(product_id)
      );
    ''');

    await db.execute('''
      CREATE TABLE chats (
        chat_id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER,
        buyer_id INTEGER,
        seller_id INTEGER,
        created_at TEXT,
        FOREIGN KEY(product_id) REFERENCES products(product_id),
        FOREIGN KEY(buyer_id) REFERENCES users(user_id),
        FOREIGN KEY(seller_id) REFERENCES users(user_id)
      );
    ''');

    await db.execute('''
      CREATE TABLE messages (
        message_id INTEGER PRIMARY KEY AUTOINCREMENT,
        chat_id INTEGER,
        sender_id INTEGER,
        text TEXT,
        message_type TEXT,
        is_read INTEGER DEFAULT 0,
        file_path TEXT,
        sent_at TEXT,
        FOREIGN KEY(chat_id) REFERENCES chats(chat_id),
        FOREIGN KEY(sender_id) REFERENCES users(user_id)
      );
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        user_id INTEGER,
        product_id INTEGER,
        created_at TEXT,
        PRIMARY KEY (user_id, product_id),
        FOREIGN KEY(user_id) REFERENCES users(user_id),
        FOREIGN KEY(product_id) REFERENCES products(product_id)
      );
    ''');
    await db.execute('''
    CREATE TABLE follows (
    follower_id INTEGER,
    followed_id INTEGER,
    created_at TEXT,
    PRIMARY KEY (follower_id, followed_id),
    FOREIGN KEY(follower_id) REFERENCES users(user_id),
    FOREIGN KEY(followed_id) REFERENCES users(user_id)
  );
''');

    await db.execute('''
      CREATE TABLE notifications (
        notification_id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        title TEXT,
        body TEXT,
        is_read INTEGER DEFAULT 0,
        created_at TEXT,
        FOREIGN KEY(user_id) REFERENCES users(user_id)
      );
    ''');
  }
}
