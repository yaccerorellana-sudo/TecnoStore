
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'cart_manager.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('tecnostore.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 3,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE productos ADD COLUMN imagen TEXT NOT NULL DEFAULT ''",
          );
        }

        if (oldVersion < 3) {
          await _createOrderTables(db);
          await _normalizeCatalogText(db);
        }
      },
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE productos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        categoria TEXT NOT NULL,
        descripcion TEXT NOT NULL,
        precio REAL NOT NULL,
        cantidad INTEGER NOT NULL DEFAULT 0,
        imagen TEXT NOT NULL DEFAULT ''
      )
    ''');

    await _createOrderTables(db);
    await _insertInitialProducts(db);
  }

  Future<void> _createOrderTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS pedidos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fecha TEXT NOT NULL,
        total REAL NOT NULL,
        estado TEXT NOT NULL DEFAULT 'Completado'
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS detalle_pedido (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pedido_id INTEGER NOT NULL,
        producto_id INTEGER,
        nombre_producto TEXT NOT NULL,
        precio REAL NOT NULL,
        cantidad INTEGER NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (pedido_id)
          REFERENCES pedidos (id),
        FOREIGN KEY (producto_id)
          REFERENCES productos (id)
          ON DELETE SET NULL
      )
    ''');
  }

  Future<void> _normalizeCatalogText(Database db) async {
    for (final column in ['nombre', 'categoria', 'descripcion']) {
      await db.execute('''
        UPDATE productos
        SET $column = REPLACE(
          REPLACE(
            REPLACE(
              REPLACE(
                REPLACE(
                  REPLACE($column,
                    'Ã¡', 'á'),
                  'Ã©', 'é'),
                'Ã­', 'í'),
              'Ã³', 'ó'),
            'Ãº', 'ú'),
          'Ã±', 'ñ')
        WHERE $column LIKE '%Ã%'
      ''');
    }
  }

  Future<void> _insertInitialProducts(Database db) async {
    final products = [
      // CELULARES
      {
        'nombre': 'iPhone 15',
        'categoria': 'Celulares',
        'descripcion': '128 GB, pantalla de 6.1 pulgadas',
        'precio': 699.99,
        'cantidad': 10,
        'imagen': 'assets/images/celulares/iphone15.jpg',
      },
      {
        'nombre': 'Samsung Galaxy S24',
        'categoria': 'Celulares',
        'descripcion': '256 GB, pantalla Dynamic AMOLED',
        'precio': 749.99,
        'cantidad': 12,
        'imagen': 'assets/images/celulares/samsung_s24.jpg',
      },
      {
        'nombre': 'Xiaomi Redmi Note 13',
        'categoria': 'Celulares',
        'descripcion': 'Smartphone Xiaomi de la serie Redmi Note 13',
        'precio': 249.99,
        'cantidad': 15,
        'imagen': 'assets/images/celulares/Xiaomi Redmi Note 13.jpg',
      },
      {
        'nombre': 'Motorola Edge 50',
        'categoria': 'Celulares',
        'descripcion': 'Smartphone Motorola Edge 50',
        'precio': 399.99,
        'cantidad': 8,
        'imagen': 'assets/images/celulares/Motorola Edge 50.jpg',
      },

      // LAPTOPS
      {
        'nombre': 'ASUS VivoBook 15',
        'categoria': 'Laptops',
        'descripcion': 'Laptop ASUS VivoBook de 15 pulgadas',
        'precio': 699.99,
        'cantidad': 7,
        'imagen': 'assets/images/laptops/asus_vivobook_15.jpg',
      },
      {
        'nombre': 'HP Pavilion 15',
        'categoria': 'Laptops',
        'descripcion': 'Laptop HP Pavilion de 15 pulgadas',
        'precio': 749.99,
        'cantidad': 6,
        'imagen': 'assets/images/laptops/hp_pavilion_15.jpg',
      },
      {
        'nombre': 'Lenovo IdeaPad Slim 3',
        'categoria': 'Laptops',
        'descripcion': 'Laptop Lenovo IdeaPad Slim 3',
        'precio': 599.99,
        'cantidad': 9,
        'imagen': 'assets/images/laptops/lenovo_ideapad_slim_3.jpg',
      },
      {
        'nombre': 'MacBook Air M2',
        'categoria': 'Laptops',
        'descripcion': 'Apple M2, almacenamiento de 256 GB',
        'precio': 1099.99,
        'cantidad': 5,
        'imagen': 'assets/images/laptops/macbook_air_m2.webp',
      },

      // PERIFÉRICOS
      {
        'nombre': 'Teclado Logitech G213',
        'categoria': 'Periféricos',
        'descripcion': 'Teclado Logitech G213 para gaming',
        'precio': 59.99,
        'cantidad': 12,
        'imagen': 'assets/images/perifericos/logitech_g213.jpg',
      },
      {
        'nombre': 'Mouse Logitech G305',
        'categoria': 'Periféricos',
        'descripcion': 'Mouse inalámbrico Logitech G305',
        'precio': 49.99,
        'cantidad': 15,
        'imagen': 'assets/images/perifericos/logitech_g305.jpg',
      },
      {
        'nombre': 'Monitor ASUS TUF',
        'categoria': 'Periféricos',
        'descripcion': 'Monitor ASUS TUF para gaming',
        'precio': 299.99,
        'cantidad': 6,
        'imagen': 'assets/images/perifericos/asus_tuf_monitor.jpg',
      },
      {
        'nombre': 'Webcam Logitech C922',
        'categoria': 'Periféricos',
        'descripcion': 'Cámara web Logitech C922',
        'precio': 89.99,
        'cantidad': 10,
        'imagen': 'assets/images/perifericos/logitech_c922.jpg',
      },

      // CÁMARAS
      {
        'nombre': 'Canon EOS R50',
        'categoria': 'Cámaras',
        'descripcion': 'Cámara digital Canon EOS R50',
        'precio': 679.99,
        'cantidad': 4,
        'imagen': 'assets/images/camaras/canon_eos_r50.jpg',
      },
      {
        'nombre': 'Sony Alpha a6400',
        'categoria': 'Cámaras',
        'descripcion': 'Cámara digital Sony Alpha a6400',
        'precio': 899.99,
        'cantidad': 5,
        'imagen': 'assets/images/camaras/sony_alpha_a6400.jpg',
      },
      {
        'nombre': 'GoPro HERO12',
        'categoria': 'Cámaras',
        'descripcion': 'Cámara de acción GoPro HERO12',
        'precio': 349.99,
        'cantidad': 8,
        'imagen': 'assets/images/camaras/gopro_hero12.jpg',
      },
      {
        'nombre': 'Nikon Z30',
        'categoria': 'Cámaras',
        'descripcion': 'Cámara digital Nikon Z30',
        'precio': 599.99,
        'cantidad': 4,
        'imagen': 'assets/images/camaras/nikon_z30.jpg',
      },

      // ACCESORIOS
      {
        'nombre': 'Audífonos JBL Tune 520BT',
        'categoria': 'Accesorios',
        'descripcion': 'Audífonos inalámbricos JBL Tune 520BT',
        'precio': 39.99,
        'cantidad': 20,
        'imagen': 'assets/images/accesorios/jbl_tune_520bt.jpg',
      },
      {
        'nombre': 'AirPods 3',
        'categoria': 'Accesorios',
        'descripcion': 'Audífonos inalámbricos Apple AirPods 3',
        'precio': 149.99,
        'cantidad': 10,
        'imagen': 'assets/images/accesorios/airpods_3.jpg',
      },
      {
        'nombre': 'Galaxy Watch 6',
        'categoria': 'Accesorios',
        'descripcion': 'Reloj inteligente Samsung Galaxy Watch 6',
        'precio': 199.99,
        'cantidad': 7,
        'imagen': 'assets/images/accesorios/galaxy_watch_6.jpg',
      },
      {
        'nombre': 'Cargador Anker 20W',
        'categoria': 'Accesorios',
        'descripcion': 'Cargador Anker de 20W',
        'precio': 19.99,
        'cantidad': 25,
        'imagen': 'assets/images/accesorios/anker_20w.jpg',
      },

      // GAMING
      {
        'nombre': 'PlayStation 5 Slim',
        'categoria': 'Gaming',
        'descripcion': 'Consola Sony PlayStation 5 Slim',
        'precio': 499.99,
        'cantidad': 5,
        'imagen': 'assets/images/gaming/playstation_5_slim.jpg',
      },
      {
        'nombre': 'Control Xbox Wireless',
        'categoria': 'Gaming',
        'descripcion': 'Control inalámbrico Xbox',
        'precio': 59.99,
        'cantidad': 12,
        'imagen': 'assets/images/gaming/xbox_wireless_controller.jpg',
      },
      {
        'nombre': 'Headset Logitech G733',
        'categoria': 'Gaming',
        'descripcion': 'Audífonos Logitech G733 para gaming',
        'precio': 129.99,
        'cantidad': 6,
        'imagen': 'assets/images/gaming/logitech_g733.jpg',
      },
      {
        'nombre': 'Mousepad RGB Redragon',
        'categoria': 'Gaming',
        'descripcion': 'Alfombrilla gaming Redragon con iluminación RGB',
        'precio': 29.99,
        'cantidad': 15,
        'imagen': 'assets/images/gaming/redragon_mousepad_rgb.jpg',
      },
    ];

    for (final product in products) {
      await db.insert('productos', product);
    }
  }

  // CONSULTAR PRODUCTOS
  Future<List<Map<String, dynamic>>> getProducts() async {
    final db = await database;

    return await db.query(
      'productos',
      orderBy: 'id DESC',
    );
  }

  // INSERTAR PRODUCTO
  Future<int> insertProduct(Map<String, dynamic> product) async {
    final db = await database;
    return await db.insert('productos', product);
  }

  // ACTUALIZAR PRODUCTO
  Future<int> updateProduct(
    int id,
    Map<String, dynamic> product,
  ) async {
    final db = await database;

    return await db.update(
      'productos',
      product,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ELIMINAR PRODUCTO
  Future<int> deleteProduct(int id) async {
    final db = await database;

    return await db.delete(
      'productos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // REGISTRAR PEDIDO Y DESCONTAR INVENTARIO
  Future<int> createOrder(List<CartItem> items) async {
    if (items.isEmpty) {
      throw StateError('El carrito está vacío.');
    }

    final db = await database;

    return await db.transaction((txn) async {
      double total = 0;

      final productsData = <Map<String, dynamic>>[];

      for (final item in items) {
        final productId = item.product.id;
        final requestedQuantity = item.quantity;

        if (productId == null || requestedQuantity <= 0) {
          throw StateError('Hay un producto inválido en el carrito.');
        }

        final result = await txn.query(
          'productos',
          where: 'id = ?',
          whereArgs: [productId],
          limit: 1,
        );

        if (result.isEmpty) {
          throw StateError(
            'El producto ${item.product.name} ya no existe.',
          );
        }

        final product = result.first;
        final stock = product['cantidad'] as int;

        if (stock < requestedQuantity) {
          throw StateError(
            'Stock insuficiente para ${product['nombre']}. '
            'Disponibles: $stock.',
          );
        }

        final price = (product['precio'] as num).toDouble();
        final subtotal = price * requestedQuantity;

        total += subtotal;

        productsData.add({
          'id': productId,
          'nombre': product['nombre'],
          'precio': price,
          'cantidad': requestedQuantity,
          'subtotal': subtotal,
        });
      }

      final orderId = await txn.insert('pedidos', {
        'fecha': DateTime.now().toIso8601String(),
        'total': total,
        'estado': 'Registrado',
      });

      for (final product in productsData) {
        final productId = product['id'] as int;
        final quantity = product['cantidad'] as int;

        final updated = await txn.rawUpdate(
          '''
          UPDATE productos
          SET cantidad = cantidad - ?
          WHERE id = ? AND cantidad >= ?
          ''',
          [quantity, productId, quantity],
        );

        if (updated != 1) {
          throw StateError(
            'No se pudo actualizar el stock de ${product['nombre']}.',
          );
        }

        await txn.insert('detalle_pedido', {
          'pedido_id': orderId,
          'producto_id': productId,
          'nombre_producto': product['nombre'],
          'precio': product['precio'],
          'cantidad': quantity,
          'subtotal': product['subtotal'],
        });
      }

      return orderId;
    });
  }

  // NUEVO: CONSULTAR HISTORIAL DE PEDIDOS
  Future<List<Map<String, dynamic>>> getOrders() async {
    final db = await database;

    return await db.query(
      'pedidos',
      orderBy: 'id DESC',
    );
  }

  // NUEVO: CONSULTAR DETALLES DE UN PEDIDO
  Future<List<Map<String, dynamic>>> getOrderDetails(
    int orderId,
  ) async {
    final db = await database;

    return await db.query(
      'detalle_pedido',
      where: 'pedido_id = ?',
      whereArgs: [orderId],
      orderBy: 'id ASC',
    );
  }
}
