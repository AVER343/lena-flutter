// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memory.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$MemoryImpl _$$MemoryImplFromJson(Map<String, dynamic> json) => _$MemoryImpl(
  id: json['id'] as String,
  content: json['content'] as String,
  type: $enumDecode(_$MemoryTypeEnumMap, json['type']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  importance: (json['importance'] as num?)?.toInt() ?? 0,
  metadata: json['metadata'] as Map<String, dynamic>?,
);

Map<String, dynamic> _$$MemoryImplToJson(_$MemoryImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'content': instance.content,
      'type': _$MemoryTypeEnumMap[instance.type]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'importance': instance.importance,
      'metadata': instance.metadata,
    };

const _$MemoryTypeEnumMap = {
  MemoryType.fact: 'fact',
  MemoryType.preference: 'preference',
  MemoryType.goal: 'goal',
  MemoryType.habit: 'habit',
};
