import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';

part 'ChatMessage.g.dart';

@JsonSerializable()
class ChatMessage {
  @JsonKey(name: '_id')
  final String? id;
  final String conversationId;
  final String senderId;
  final String senderModel;
  final String recipientId;
  final String recipientModel;
  final String content;
  final bool read;
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatMessage({
    this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderModel,
    required this.recipientId,
    required this.recipientModel,
    required this.content,
    this.read = false,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) =>
      _$ChatMessageFromJson(json);

  Map<String, dynamic> toJson() => _$ChatMessageToJson(this);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ChatMessage &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              conversationId == other.conversationId;

  @override
  int get hashCode => id.hashCode ^ conversationId.hashCode;

  @override
  String toString() {
    return 'ChatMessage(id: $id, conversationId: $conversationId, senderId: $senderId, content: $content)';
  }

  ChatMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? senderModel,
    String? recipientId,
    String? recipientModel,
    String? content,
    bool? read,
    DateTime? deletedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      senderModel: senderModel ?? this.senderModel,
      recipientId: recipientId ?? this.recipientId,
      recipientModel: recipientModel ?? this.recipientModel,
      content: content ?? this.content,
      read: read ?? this.read,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}