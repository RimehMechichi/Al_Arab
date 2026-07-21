// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'article_model.dart';

class ArticleModelAdapter extends TypeAdapter<ArticleModel> {
  @override
  final int typeId = 1;

  @override
  ArticleModel read(BinaryReader reader) {
    final count = reader.readByte();
    final fields = <int, dynamic>{
      for (var index = 0; index < count; index++)
        reader.readByte(): reader.read(),
    };
    return ArticleModel(
      id: fields[0] as String,
      title: fields[1] as String,
      subtitle: fields[2] as String,
      description: fields[3] as String,
      imageUrl: fields[4] as String,
      category: fields[5] as String,
      author: fields[6] as String,
      publishedAt: fields[7] as DateTime,
      isBookmarked: fields[8] as bool? ?? false,
      viewCount: fields[9] as int? ?? 0,
      tags: (fields[10] as List?)?.cast<String>() ?? const [],
    );
  }

  @override
  void write(BinaryWriter writer, ArticleModel object) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(object.id)
      ..writeByte(1)
      ..write(object.title)
      ..writeByte(2)
      ..write(object.subtitle)
      ..writeByte(3)
      ..write(object.description)
      ..writeByte(4)
      ..write(object.imageUrl)
      ..writeByte(5)
      ..write(object.category)
      ..writeByte(6)
      ..write(object.author)
      ..writeByte(7)
      ..write(object.publishedAt)
      ..writeByte(8)
      ..write(object.isBookmarked)
      ..writeByte(9)
      ..write(object.viewCount)
      ..writeByte(10)
      ..write(object.tags);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ArticleModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
