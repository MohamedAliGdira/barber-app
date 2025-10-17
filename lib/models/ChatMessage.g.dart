// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ChatMessage.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => ChatMessage(
  id: json['_id'] as String?,
  conversationId: json['conversationId'] as String,
  senderId: json['senderId'] as String,
  senderModel: json['senderModel'] as String,
  recipientId: json['recipientId'] as String,
  recipientModel: json['recipientModel'] as String,
  content: json['content'] as String,
  read: json['read'] as bool? ?? false,
  deletedAt:
      json['deletedAt'] == null
          ? null
          : DateTime.parse(json['deletedAt'] as String),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ChatMessageToJson(ChatMessage instance) =>
    <String, dynamic>{
      '_id': instance.id,
      'conversationId': instance.conversationId,
      'senderId': instance.senderId,
      'senderModel': instance.senderModel,
      'recipientId': instance.recipientId,
      'recipientModel': instance.recipientModel,
      'content': instance.content,
      'read': instance.read,
      'deletedAt': instance.deletedAt?.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
