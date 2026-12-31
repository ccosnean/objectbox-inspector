// GENERATED CODE - DO NOT MODIFY BY HAND

import 'dart:typed_data';

import 'package:objectbox/objectbox.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';

import 'models/category.dart';
import 'models/comment.dart';
import 'models/post.dart';
import 'models/shape.dart';
import 'models/user.dart';

List<InspectableBox> getInspectableBoxes(Store store) {
  return [
    buildCategoryInspectableBox(store),
    buildCommentInspectableBox(store),
    buildPostInspectableBox(store),
    buildShapeInspectableBox(store),
    buildUserInspectableBox(store),
  ];
}

InspectableBox buildCategoryInspectableBox(Store store) {
  final box = store.box<Category>();

  InspectableEntity inspect(Category entity) {
    return InspectableEntity(
      id: entity.dbId,
      properties: [
        InspectableProperty<int>(
          name: 'dbId',
          value: entity.dbId,
          objectBoxType: ObjectBoxType.long,
        ),
        InspectableProperty<String>(
          name: 'name',
          value: entity.name,
          objectBoxType: ObjectBoxType.string,
          onChanged: (value) {
            entity.name = value;
            box.put(entity);
          },
        ),
        InspectableProperty<String?>(
          name: 'description',
          value: entity.description,
          objectBoxType: ObjectBoxType.string,
          onChanged: (value) {
            entity.description = value;
            box.put(entity);
          },
        ),
        InspectableProperty<String?>(
          name: 'iconName',
          value: entity.iconName,
          objectBoxType: ObjectBoxType.string,
          onChanged: (value) {
            entity.iconName = value;
            box.put(entity);
          },
        ),
        InspectableProperty<bool>(
          name: 'boolProperty',
          value: entity.boolProperty,
          objectBoxType: ObjectBoxType.bool,
          onChanged: (value) {
            entity.boolProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<bool?>(
          name: 'nullableBoolProperty',
          value: entity.nullableBoolProperty,
          objectBoxType: ObjectBoxType.bool,
          onChanged: (value) {
            entity.nullableBoolProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int>(
          name: 'amountOfItems',
          value: entity.amountOfItems,
          objectBoxType: ObjectBoxType.long,
          onChanged: (value) {
            entity.amountOfItems = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int?>(
          name: 'nullableAmountOfItems',
          value: entity.nullableAmountOfItems,
          objectBoxType: ObjectBoxType.long,
          onChanged: (value) {
            entity.nullableAmountOfItems = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int>(
          name: 'nonEditableProperty',
          value: entity.nonEditableProperty,
          objectBoxType: ObjectBoxType.long,
        ),
        InspectableProperty<double>(
          name: 'doubleProperty',
          value: entity.doubleProperty,
          objectBoxType: ObjectBoxType.double,
          onChanged: (value) {
            entity.doubleProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<double?>(
          name: 'nullableDoubleProperty',
          value: entity.nullableDoubleProperty,
          objectBoxType: ObjectBoxType.double,
          onChanged: (value) {
            entity.nullableDoubleProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<String>>(
          name: 'stringListProperty',
          value: entity.stringListProperty,
          objectBoxType: ObjectBoxType.stringVector,
          onChanged: (value) {
            entity.stringListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<String>?>(
          name: 'nullableStringListProperty',
          value: entity.nullableStringListProperty,
          objectBoxType: ObjectBoxType.stringVector,
          onChanged: (value) {
            entity.nullableStringListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<int>>(
          name: 'intListProperty',
          value: entity.intListProperty,
          objectBoxType: ObjectBoxType.longVector,
          onChanged: (value) {
            entity.intListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<int>?>(
          name: 'nullableIntListProperty',
          value: entity.nullableIntListProperty,
          objectBoxType: ObjectBoxType.longVector,
          onChanged: (value) {
            entity.nullableIntListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<double>>(
          name: 'doubleListProperty',
          value: entity.doubleListProperty,
          objectBoxType: ObjectBoxType.doubleVector,
          onChanged: (value) {
            entity.doubleListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<double>?>(
          name: 'optionalDoubleListProperty',
          value: entity.optionalDoubleListProperty,
          objectBoxType: ObjectBoxType.doubleVector,
          onChanged: (value) {
            entity.optionalDoubleListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Int8List?>(
          name: 'int8ListProperty',
          value: entity.int8ListProperty,
          objectBoxType: ObjectBoxType.byteVector,
          onChanged: (value) {
            entity.int8ListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Uint8List?>(
          name: 'uint8ListProperty',
          value: entity.uint8ListProperty,
          objectBoxType: ObjectBoxType.byteVector,
          onChanged: (value) {
            entity.uint8ListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Int16List?>(
          name: 'int16ListProperty',
          value: entity.int16ListProperty,
          objectBoxType: ObjectBoxType.shortVector,
          onChanged: (value) {
            entity.int16ListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Uint16List?>(
          name: 'uint16ListProperty',
          value: entity.uint16ListProperty,
          objectBoxType: ObjectBoxType.shortVector,
          onChanged: (value) {
            entity.uint16ListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Int32List?>(
          name: 'int32ListProperty',
          value: entity.int32ListProperty,
          objectBoxType: ObjectBoxType.intVector,
          onChanged: (value) {
            entity.int32ListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Uint32List?>(
          name: 'uint32ListProperty',
          value: entity.uint32ListProperty,
          objectBoxType: ObjectBoxType.intVector,
          onChanged: (value) {
            entity.uint32ListProperty = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Int64List?>(
          name: 'int64ListProperty',
          value: entity.int64ListProperty,
          objectBoxType: ObjectBoxType.longVector,
          onChanged: (value) {
            entity.int64ListProperty = value;
            box.put(entity);
          },
        ),
      ],
    );
  }

  return InspectableBox(
    boxName: 'Category',
    entityCounter: box.count,
    entityGetter: () => box.getAll().map(inspect).toList(),
  );
}

InspectableBox buildCommentInspectableBox(Store store) {
  final box = store.box<Comment>();

  InspectableEntity inspect(Comment entity) {
    return InspectableEntity(
      id: entity.id,
      properties: [
        InspectableProperty<int>(
          name: 'id',
          value: entity.id,
          objectBoxType: ObjectBoxType.long,
        ),
        InspectableProperty<String>(
          name: 'content',
          value: entity.content,
          objectBoxType: ObjectBoxType.string,
          onChanged: (value) {
            entity.content = value;
            box.put(entity);
          },
        ),
        InspectableProperty<DateTime>(
          name: 'createdAt',
          value: entity.createdAt,
          objectBoxType: ObjectBoxType.date,
          onChanged: (value) {
            entity.createdAt = value;
            box.put(entity);
          },
        ),
        InspectableProperty(
          name: 'author',
          toOneRelation: ToOneRelation<User>(rel: entity.author),
        ),
        InspectableProperty(
          name: 'post',
          toOneRelation: ToOneRelation<Post>(rel: entity.post),
        ),
      ],
    );
  }

  return InspectableBox(
    boxName: 'Comment',
    entityCounter: box.count,
    entityGetter: () => box.getAll().map(inspect).toList(),
  );
}

InspectableBox buildPostInspectableBox(Store store) {
  final box = store.box<Post>();

  InspectableEntity inspect(Post entity) {
    return InspectableEntity(
      id: entity.id,
      properties: [
        InspectableProperty<int>(
          name: 'id',
          value: entity.id,
          objectBoxType: ObjectBoxType.long,
        ),
        InspectableProperty<String>(
          name: 'title',
          value: entity.title,
          objectBoxType: ObjectBoxType.string,
          onChanged: (value) {
            entity.title = value;
            box.put(entity);
          },
        ),
        InspectableProperty<String>(
          name: 'content',
          value: entity.content,
          objectBoxType: ObjectBoxType.string,
          onChanged: (value) {
            entity.content = value;
            box.put(entity);
          },
        ),
        InspectableProperty<DateTime>(
          name: 'createdAt',
          value: entity.createdAt,
          objectBoxType: ObjectBoxType.date,
          onChanged: (value) {
            entity.createdAt = value;
            box.put(entity);
          },
        ),
        InspectableProperty<DateTime?>(
          name: 'updatedAt',
          value: entity.updatedAt,
          objectBoxType: ObjectBoxType.date,
          onChanged: (value) {
            entity.updatedAt = value;
            box.put(entity);
          },
        ),
        InspectableProperty(
          name: 'author',
          toOneRelation: ToOneRelation<User>(rel: entity.author),
        ),
        InspectableProperty(
          name: 'comments',
          toManyRelation: ToManyRelation<Comment>(
            rel: entity.comments,
            ids: entity.comments.map((e) => e.id).toList(),
          ),
        ),
      ],
    );
  }

  return InspectableBox(
    boxName: 'Post',
    entityCounter: box.count,
    entityGetter: () => box.getAll().map(inspect).toList(),
  );
}

InspectableBox buildShapeInspectableBox(Store store) {
  final box = store.box<Shape>();

  InspectableEntity inspect(Shape entity) {
    return InspectableEntity(
      id: entity.dbId,
      properties: [
        InspectableProperty<int>(
          name: 'dbId',
          value: entity.dbId,
          objectBoxType: ObjectBoxType.long,
        ),
        InspectableProperty<String>(
          name: 'name',
          value: entity.name,
          objectBoxType: ObjectBoxType.string,
          onChanged: (value) {
            entity.name = value;
            box.put(entity);
          },
        ),
      ],
    );
  }

  return InspectableBox(
    boxName: 'Shape',
    entityCounter: box.count,
    entityGetter: () => box.getAll().map(inspect).toList(),
  );
}

InspectableBox buildUserInspectableBox(Store store) {
  final box = store.box<User>();

  InspectableEntity inspect(User entity) {
    return InspectableEntity(
      id: entity.id,
      properties: [
        InspectableProperty<int>(
          name: 'id',
          value: entity.id,
          objectBoxType: ObjectBoxType.long,
        ),
        InspectableProperty<String>(
          name: 'email',
          value: entity.email,
          objectBoxType: ObjectBoxType.string,
          onChanged: (value) {
            entity.email = value;
            box.put(entity);
          },
        ),
        InspectableProperty<String>(
          name: 'name',
          value: entity.name,
          objectBoxType: ObjectBoxType.string,
          onChanged: (value) {
            entity.name = value;
            box.put(entity);
          },
        ),
      ],
    );
  }

  return InspectableBox(
    boxName: 'User',
    entityCounter: box.count,
    entityGetter: () => box.getAll().map(inspect).toList(),
  );
}
