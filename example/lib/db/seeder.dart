import 'dart:typed_data';

import 'package:example/models/all_types.dart';
import 'package:example/models/user.dart';
import 'package:example/models/post.dart';
import 'package:example/models/comment.dart';
import 'package:example/models/category.dart';
import 'package:example/repos/repos.dart';

class DatabaseSeeder {
  static Future<void> seed() async {
    _seedAllTypes();

    // Repos.instance.users.deleteAll();
    // Repos.instance.posts.deleteAll();
    // Repos.instance.comments.deleteAll();
    // Repos.instance.categories.deleteAll();
    // return;
    if (Repos.instance.users.getAll().isNotEmpty) {
      return;
    }

    await _seedCategories();
    await _seedUsers();
    await _seedPosts();
    await _seedComments();
    await _seedShapes();
  }

  static void _seedAllTypes() {
    final box = Repos.instance.store.box<AllTypes>();
    if (!box.isEmpty()) return;

    box.putMany([
      AllTypes(name: 'Living room sensor')
        ..boolean = true
        ..byte = -12
        ..unsignedByte = 200
        ..short = -1200
        ..unsignedShort = 60000
        ..char = 65
        ..integer = -120000
        ..unsignedInteger = 4000000000
        ..long = 1234567890123
        ..unsignedLong = -1
        ..float = 21.4
        ..doubleValue = 0.1
        ..date = DateTime(2026, 3, 14, 15, 9, 26, 535)
        ..dateNano = DateTime(2026, 3, 14, 15, 9, 26, 535, 897)
        ..dateUtc = DateTime.utc(2026, 3, 14, 15, 9, 26, 535)
        ..dateNanoUtc = DateTime.utc(2026, 3, 14, 15, 9, 26, 535, 897)
        ..strings = ['indoor', 'battery']
        ..longs = [1, 2, 3]
        ..doubles = [0.1, 0.2]
        ..bytes = [-1, 2]
        ..chars = [72, 105]
        ..shorts = [-300, 300]
        ..integers = [-70000, 70000]
        ..floats = [0.1, 0.2]
        ..int8List = Int8List.fromList([-128, 127])
        ..uint8List = Uint8List.fromList(List.generate(256, (i) => i))
        ..int16List = Int16List.fromList([-32768, 32767])
        ..uint16List = Uint16List.fromList([0, 65535])
        ..int32List = Int32List.fromList([-2147483648, 2147483647])
        ..uint32List = Uint32List.fromList([0, 4294967295])
        ..int64List = Int64List.fromList([1, -1])
        ..uint64List = Uint64List.fromList([0, -1])
        ..float32List = Float32List.fromList(
          List.generate(384, (i) => (i * 37 % 200 - 100) / 100),
        )
        ..float64List = Float64List.fromList([0.1, 1e-7])
        ..flexMap = {
          'model': 'THX-2',
          'firmware': 3,
          'alerts': ['low battery'],
          'position': {'x': 1.5, 'y': 2},
        }
        ..flexList = [1, 'two', true, null]
        ..flexMaps = [
          {'day': 'Mon', 'max': 23},
          {'day': 'Tue', 'max': 21},
        ]
        ..flexValue = 'anything',
      AllTypes(name: 'Garden sensor')
        ..boolean = false
        ..unsignedByte = 12
        ..float = 8.5
        ..date = DateTime(2026, 3, 15, 8)
        ..strings = ['outdoor', 'solar'],
      AllTypes(name: 'Empty'),
    ]);
  }

  static Future<void> _seedCategories() async {
    Repos.instance.categories.create(
      Category(
        name: 'Category 1',
        int8ListProperty: Int8List.fromList([1, 2, 3]),
        uint8ListProperty: Uint8List.fromList([1, 2, 3]),
        int16ListProperty: Int16List.fromList([1, 2, 3]),
        uint16ListProperty: Uint16List.fromList([1, 2, 3]),
        int32ListProperty: Int32List.fromList([1, 2, 3]),
        uint32ListProperty: Uint32List.fromList([1, 2, 3]),
        int64ListProperty: Int64List.fromList([1, 2, 3]),
      ),
    );
    for (int index = 1; index < 100; index++) {
      final category = Category(
        name: 'Category $index',
        description: 'Description $index',
        iconName: 'icon_$index',
        amountOfItems: index,
        nonEditableProperty: index * 100,
        stringListProperty: List.generate(5, (i) => 'string$i'),
        intListProperty: List.generate(5, (i) => i),
        doubleListProperty: List.generate(5, (i) => i.toDouble()),
      );

      Repos.instance.categories.create(category);
    }
  }

  static Future<void> _seedUsers() async {
    final users = [
      User(email: 'john@example.com', name: 'John Doe'),
      User(email: 'jane@example.com', name: 'Jane Smith'),
      User(email: 'mike@example.com', name: 'Mike Wilson'),
      User(email: 'sarah@example.com', name: 'Sarah Parker'),
      User(email: 'alex@example.com', name: 'Alex Turner'),
    ];

    for (var user in users) {
      Repos.instance.users.create(user);
    }
  }

  static Future<void> _seedPosts() async {
    final users = Repos.instance.users.getAll();

    final posts = [
      Post(
        title: 'My Journey with Flutter',
        content:
            'Flutter has been an amazing journey. The hot reload feature is a game changer...',
      ),
      Post(
        title: 'Best Places to Visit in 2024',
        content:
            'After exploring various destinations, here are my top picks for 2024...',
      ),
      Post(
        title: 'Getting Started with ObjectBox',
        content:
            'ObjectBox is a fast and easy-to-use database solution for Flutter...',
      ),
      Post(
        title: 'Favorite Coffee Spots in Town',
        content: 'I\'ve discovered some hidden gems for coffee lovers...',
      ),
      Post(
        title: 'Mobile App Development Tips',
        content: 'Here are some essential tips I\'ve learned over the years...',
      ),
      Post(
        title: 'Weekend Getaway Ideas',
        content:
            'Looking for a quick escape? Here are some perfect weekend destinations...',
      ),
      Post(
        title: 'My Tech Stack for 2024',
        content: 'These are the technologies I\'m excited about this year...',
      ),
      Post(
        title: 'Remote Work Best Practices',
        content:
            'After working remotely for 2 years, here\'s what I\'ve learned...',
      ),
    ];

    // Distribute posts among users
    for (var i = 0; i < posts.length; i++) {
      posts[i].author.target = users[i % users.length];
      Repos.instance.posts.create(posts[i]);
    }
  }

  static Future<void> _seedComments() async {
    final users = Repos.instance.users.getAll();
    final posts = Repos.instance.posts.getAll();

    final commentTexts = [
      'Great post! Thanks for sharing.',
      'This is exactly what I needed to read today.',
      'Very informative, looking forward to more content like this.',
      'Interesting perspective! Have you considered...',
      'I completely agree with your points.',
      'This helped me a lot, thanks!',
      'Could you elaborate more on the second point?',
      'Well written and easy to understand.',
      'I had a similar experience.',
      'Looking forward to your next post!',
    ];

    // Add multiple comments to each post
    for (var post in posts) {
      // Add 2-4 random comments to each post
      final numberOfComments =
          2 + (post.id % 3); // Results in 2, 3, or 4 comments

      for (var i = 0; i < numberOfComments; i++) {
        final comment = Comment(
          content:
              commentTexts[((post.id + i) * 7) %
                  commentTexts.length], // Pseudo-random selection
        );

        // Assign a random user as the author
        comment.author.target = users[(post.id + i) % users.length];
        comment.post.target = post;

        Repos.instance.comments.create(comment);
      }
    }
  }

  static Future<void> _seedShapes() async {
    // keep empty to test empty box case.
    final shapes = [];

    for (var shape in shapes) {
      Repos.instance.shapes.create(shape);
    }
  }
}
