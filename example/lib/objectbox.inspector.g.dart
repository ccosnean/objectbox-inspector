// GENERATED CODE - DO NOT MODIFY BY HAND

import 'dart:typed_data';

import 'package:objectbox/objectbox.dart';
import 'package:objectbox_inspector/objectbox_inspector.dart';

import 'models/all_types.dart';
import 'models/category.dart';
import 'models/comment.dart';
import 'models/post.dart';
import 'models/shape.dart';
import 'models/user.dart';

List<InspectableBox> getInspectableBoxes(Store store) {
  return [
    buildAllTypesInspectableBox(store),
    buildCategoryInspectableBox(store),
    buildCommentInspectableBox(store),
    buildPostInspectableBox(store),
    buildShapeInspectableBox(store),
    buildUserInspectableBox(store),
  ];
}

InspectableBox buildAllTypesInspectableBox(Store store) {
  final box = store.box<AllTypes>();

  InspectableEntity inspect(AllTypes entity) {
    return InspectableEntity(
      id: entity.id,
      properties: [
        InspectableProperty<int>(
          name: 'id',
          value: entity.id,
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
        InspectableProperty<bool?>(
          name: 'boolean',
          value: entity.boolean,
          objectBoxType: ObjectBoxType.bool,
          onChanged: (value) {
            entity.boolean = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int?>(
          name: 'byte',
          value: entity.byte,
          objectBoxType: ObjectBoxType.byte,
          onChanged: (value) {
            entity.byte = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int?>(
          name: 'unsignedByte',
          value: entity.unsignedByte,
          objectBoxType: ObjectBoxType.byte,
          isUnsigned: true,
          onChanged: (value) {
            entity.unsignedByte = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int?>(
          name: 'short',
          value: entity.short,
          objectBoxType: ObjectBoxType.short,
          onChanged: (value) {
            entity.short = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int?>(
          name: 'unsignedShort',
          value: entity.unsignedShort,
          objectBoxType: ObjectBoxType.short,
          isUnsigned: true,
          onChanged: (value) {
            entity.unsignedShort = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int?>(
          name: 'char',
          value: entity.char,
          objectBoxType: ObjectBoxType.char,
          onChanged: (value) {
            entity.char = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int?>(
          name: 'integer',
          value: entity.integer,
          objectBoxType: ObjectBoxType.int,
          onChanged: (value) {
            entity.integer = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int?>(
          name: 'unsignedInteger',
          value: entity.unsignedInteger,
          objectBoxType: ObjectBoxType.int,
          isUnsigned: true,
          onChanged: (value) {
            entity.unsignedInteger = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int?>(
          name: 'long',
          value: entity.long,
          objectBoxType: ObjectBoxType.long,
          onChanged: (value) {
            entity.long = value;
            box.put(entity);
          },
        ),
        InspectableProperty<int?>(
          name: 'unsignedLong',
          value: entity.unsignedLong,
          objectBoxType: ObjectBoxType.long,
          isUnsigned: true,
          onChanged: (value) {
            entity.unsignedLong = value;
            box.put(entity);
          },
        ),
        InspectableProperty<double?>(
          name: 'float',
          value: entity.float,
          objectBoxType: ObjectBoxType.float,
          onChanged: (value) {
            entity.float = value;
            box.put(entity);
          },
        ),
        InspectableProperty<double?>(
          name: 'doubleValue',
          value: entity.doubleValue,
          objectBoxType: ObjectBoxType.double,
          onChanged: (value) {
            entity.doubleValue = value;
            box.put(entity);
          },
        ),
        InspectableProperty<DateTime?>(
          name: 'date',
          value: entity.date,
          objectBoxType: ObjectBoxType.date,
          onChanged: (value) {
            entity.date = value;
            box.put(entity);
          },
        ),
        InspectableProperty<DateTime?>(
          name: 'dateNano',
          value: entity.dateNano,
          objectBoxType: ObjectBoxType.dateNano,
          onChanged: (value) {
            entity.dateNano = value;
            box.put(entity);
          },
        ),
        InspectableProperty<DateTime?>(
          name: 'dateUtc',
          value: entity.dateUtc,
          objectBoxType: ObjectBoxType.dateUtc,
          onChanged: (value) {
            entity.dateUtc = value;
            box.put(entity);
          },
        ),
        InspectableProperty<DateTime?>(
          name: 'dateNanoUtc',
          value: entity.dateNanoUtc,
          objectBoxType: ObjectBoxType.dateNanoUtc,
          onChanged: (value) {
            entity.dateNanoUtc = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<String>?>(
          name: 'strings',
          value: entity.strings,
          objectBoxType: ObjectBoxType.stringVector,
          onChanged: (value) {
            entity.strings = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<int>?>(
          name: 'longs',
          value: entity.longs,
          objectBoxType: ObjectBoxType.longVector,
          onChanged: (value) {
            entity.longs = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<double>?>(
          name: 'doubles',
          value: entity.doubles,
          objectBoxType: ObjectBoxType.doubleVector,
          onChanged: (value) {
            entity.doubles = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<int>?>(
          name: 'bytes',
          value: entity.bytes,
          objectBoxType: ObjectBoxType.byteVector,
          onChanged: (value) {
            entity.bytes = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<int>?>(
          name: 'chars',
          value: entity.chars,
          objectBoxType: ObjectBoxType.charVector,
          onChanged: (value) {
            entity.chars = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<int>?>(
          name: 'shorts',
          value: entity.shorts,
          objectBoxType: ObjectBoxType.shortVector,
          onChanged: (value) {
            entity.shorts = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<int>?>(
          name: 'integers',
          value: entity.integers,
          objectBoxType: ObjectBoxType.intVector,
          onChanged: (value) {
            entity.integers = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<double>?>(
          name: 'floats',
          value: entity.floats,
          objectBoxType: ObjectBoxType.floatVector,
          onChanged: (value) {
            entity.floats = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Int8List?>(
          name: 'int8List',
          value: entity.int8List,
          objectBoxType: ObjectBoxType.byteVector,
          onChanged: (value) {
            entity.int8List = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Uint8List?>(
          name: 'uint8List',
          value: entity.uint8List,
          objectBoxType: ObjectBoxType.byteVector,
          onChanged: (value) {
            entity.uint8List = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Int16List?>(
          name: 'int16List',
          value: entity.int16List,
          objectBoxType: ObjectBoxType.shortVector,
          onChanged: (value) {
            entity.int16List = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Uint16List?>(
          name: 'uint16List',
          value: entity.uint16List,
          objectBoxType: ObjectBoxType.shortVector,
          onChanged: (value) {
            entity.uint16List = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Int32List?>(
          name: 'int32List',
          value: entity.int32List,
          objectBoxType: ObjectBoxType.intVector,
          onChanged: (value) {
            entity.int32List = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Uint32List?>(
          name: 'uint32List',
          value: entity.uint32List,
          objectBoxType: ObjectBoxType.intVector,
          onChanged: (value) {
            entity.uint32List = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Int64List?>(
          name: 'int64List',
          value: entity.int64List,
          objectBoxType: ObjectBoxType.longVector,
          onChanged: (value) {
            entity.int64List = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Uint64List?>(
          name: 'uint64List',
          value: entity.uint64List,
          objectBoxType: ObjectBoxType.longVector,
          onChanged: (value) {
            entity.uint64List = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Float32List?>(
          name: 'float32List',
          value: entity.float32List,
          objectBoxType: ObjectBoxType.floatVector,
          onChanged: (value) {
            entity.float32List = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Float64List?>(
          name: 'float64List',
          value: entity.float64List,
          objectBoxType: ObjectBoxType.doubleVector,
          onChanged: (value) {
            entity.float64List = value;
            box.put(entity);
          },
        ),
        InspectableProperty<Map<String, dynamic>?>(
          name: 'flexMap',
          value: entity.flexMap,
          objectBoxType: ObjectBoxType.flex,
          onChanged: (value) {
            entity.flexMap = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<dynamic>?>(
          name: 'flexList',
          value: entity.flexList,
          objectBoxType: ObjectBoxType.flex,
          onChanged: (value) {
            entity.flexList = value;
            box.put(entity);
          },
        ),
        InspectableProperty<List<Map<String, dynamic>>?>(
          name: 'flexMaps',
          value: entity.flexMaps,
          objectBoxType: ObjectBoxType.flex,
          onChanged: (value) {
            entity.flexMaps = value;
            box.put(entity);
          },
        ),
        InspectableProperty<dynamic>(
          name: 'flexValue',
          value: entity.flexValue,
          objectBoxType: ObjectBoxType.flex,
          onChanged: (value) {
            entity.flexValue = value;
            box.put(entity);
          },
        ),
      ],
    );
  }

  return InspectableBox(
    boxName: 'AllTypes',
    entityCounter: box.count,
    entityGetter: () => box.getAll().map(inspect).toList(),
  );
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
