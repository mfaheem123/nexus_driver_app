import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:driver_app_alpha/Component/Network/API.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Message/Model/chat_models.dart';

class DriverChatController extends GetxController {
  // Storage references
  String get companyId {
    final dynamic cid = Api().sp.read('company_id') ?? Api().sp.read('selected_company_id');
    return (cid != null && cid.toString().trim().isNotEmpty) ? cid.toString().trim() : '3';
  }

  String get driverId {
    final dynamic did = Api().sp.read('id') ?? Api().sp.read('selected_driver_id');
    return (did != null && did.toString().trim().isNotEmpty) ? did.toString().trim() : '167';
  }

  // Reactive state
  var roles = <RoleModel>[].obs;
  var isLoadingRoles = false.obs;
  var activeRoleKey = 'SUPER ADMIN'.obs;
  var activeRoleName = 'Super Admin'.obs;

  // Real-time online presence for web roles (e.g. 'CONTROLLER', 'ADMIN', 'SUPER ADMIN')
  var onlineRoles = <String>{}.obs;
  final Map<String, Set<String>> _onlineUserIdsByRole = {};

  static String normalizeRole(String role) {
    return role.toUpperCase().replaceAll('_', ' ').replaceAll('-', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  bool isRoleOnline(String roleKey) {
    final target = normalizeRole(roleKey);
    return onlineRoles.any((r) {
      final normalized = normalizeRole(r);
      if (normalized == target) return true;
      if (target.contains('SUPER') && normalized.contains('SUPER')) return true;
      if (target.contains('CONTROL') && normalized.contains('CONTROL')) return true;
      if (target == 'ADMIN' && (normalized == 'ADMIN' || normalized == 'ADMINISTRATOR')) return true;
      return false;
    });
  }

  // Messages partitioned by roleKey (e.g. 'CONTROLLER', 'ADMIN')
  var messagesByRole = <String, RxList<ChatMessageModel>>{}.obs;
  var unreadByRole = <String, RxInt>{}.obs;
  var isTypingByRole = <String, RxBool>{}.obs;

  var connectionStatus = 'Offline'.obs; // 'Online', 'Connecting', 'Offline'
  var isConnected = false.obs;
  var isLoadingHistory = false.obs;

  // Active messages list getter
  RxList<ChatMessageModel> get currentMessages {
    return _getOrCreateListForRole(activeRoleKey.value);
  }

  // Active typing status
  bool get isCurrentRoleTyping {
    return isTypingByRole[activeRoleKey.value]?.value ?? false;
  }

  // Total unread count for badge
  RxInt get totalUnreadCount {
    int total = 0;
    for (var count in unreadByRole.values) {
      total += count.value;
    }
    return total.obs;
  }

  // Internal WebSocket and Timers
  WebSocketChannel? _channel;
  StreamSubscription? _channelSub;
  Timer? _reconnectTimer;
  Timer? _typingDebounceTimer;
  bool _isDisposed = false;

  @override
  void onInit() {
    super.onInit();
    initController();
  }

  @override
  void onClose() {
    _isDisposed = true;
    _typingDebounceTimer?.cancel();
    _reconnectTimer?.cancel();
    disconnectSocket();
    super.onClose();
  }

  void initController() {
    fetchRoles();
    connectSocket();
  }

  RxList<ChatMessageModel> _getOrCreateListForRole(String roleKey) {
    final key = roleKey.toUpperCase().trim();
    if (!messagesByRole.containsKey(key)) {
      messagesByRole[key] = <ChatMessageModel>[].obs;
    }
    if (!unreadByRole.containsKey(key)) {
      unreadByRole[key] = 0.obs;
    }
    if (!isTypingByRole.containsKey(key)) {
      isTypingByRole[key] = false.obs;
    }
    return messagesByRole[key]!;
  }

  // Resolve chat WebSocket URL from apiUrl dynamically
  String getWsChatUrl() {
    String base = apiUrl.trim();
    while (base.endsWith('/')) {
      base = base.substring(0, base.length - 1);
    }
    if (base.endsWith('/api')) {
      base = base.substring(0, base.length - 4);
    }

    if (base.startsWith('https://')) {
      base = 'wss://${base.substring(8)}';
    } else if (base.startsWith('http://')) {
      base = 'ws://${base.substring(7)}';
    } else if (!base.startsWith('ws://') && !base.startsWith('wss://')) {
      base = 'ws://$base';
    }
    return '$base/websocket/chat';
  }

  // 1. Fetch available roles
  Future<void> fetchRoles() async {
    try {
      isLoadingRoles.value = true;
      final response = await Api().get('roles');

      List<RoleModel> loadedRoles = [];
      if (response != null) {
        final data = response.data;
        List<dynamic>? rawList;
        if (data is Map && data['roles'] is List) {
          rawList = data['roles'];
        } else if (data is Map && data['data'] is List) {
          rawList = data['data'];
        } else if (data is List) {
          rawList = data;
        }

        if (rawList != null && rawList.isNotEmpty) {
          for (var item in rawList) {
            if (item is Map<String, dynamic>) {
              loadedRoles.add(RoleModel.fromJson(item));
            } else if (item is Map) {
              loadedRoles.add(RoleModel.fromJson(Map<String, dynamic>.from(item)));
            }
          }
        }
      }

      // Fallback if backend returned empty or couldn't reach
      if (loadedRoles.isEmpty) {
        loadedRoles = [
          RoleModel(id: 1, name: 'Controller'),
          RoleModel(id: 2, name: 'Admin'),
        ];
      }

      roles.value = loadedRoles;

      // Select SUPER ADMIN by default
      if (roles.isNotEmpty) {
        selectSuperAdminByDefault();
      }
    } catch (e) {
      debugPrint('fetchRoles error: $e');
      if (roles.isEmpty) {
        roles.value = [
          RoleModel(id: 3, name: 'Super Admin'),
          RoleModel(id: 1, name: 'Controller'),
          RoleModel(id: 2, name: 'Admin'),
        ];
        selectSuperAdminByDefault();
      }
    } finally {
      isLoadingRoles.value = false;
    }
  }

  void selectSuperAdminByDefault() {
    if (roles.isEmpty) return;
    final superAdmin = roles.firstWhereOrNull(
      (r) => r.roleKey == 'SUPER ADMIN' || r.roleKey.contains('SUPER'),
    );
    selectRole(superAdmin ?? roles.first);
  }

  // 2. Switch active role / tab
  void selectRole(RoleModel role) {
    activeRoleKey.value = role.roleKey;
    activeRoleName.value = role.name;

    // Reset unread count for this role
    if (unreadByRole.containsKey(role.roleKey)) {
      unreadByRole[role.roleKey]!.value = 0;
    }

    // Load history
    loadChatHistory(role.roleKey);
  }

  // 3. Connect to WebSocket
  void connectSocket() {
    if (_isDisposed) return;

    try {
      disconnectSocket();

      connectionStatus.value = 'Connecting';
      final wsUrl = '${getWsChatUrl()}?company_id=$companyId&user_id=$driverId&role=DRIVER';
      debugPrint('🔌 Driver Chat Connecting WS: $wsUrl');

      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));

      _channelSub = _channel!.stream.listen(
        (data) {
          if (!isConnected.value) {
            connectionStatus.value = 'Online';
            isConnected.value = true;
            debugPrint('✅ Driver Chat WS Connected Online');
          }
          _handleIncomingSocketMessage(data);
        },
        onError: (error) {
          debugPrint('❌ Driver Chat WS Error: $error');
          _onSocketDisconnected();
        },
        onDone: () {
          debugPrint('⚠️ Driver Chat WS Disconnected');
          _onSocketDisconnected();
        },
      );

      // Verify connection after short delay
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (_channel != null && connectionStatus.value == 'Connecting') {
          connectionStatus.value = 'Online';
          isConnected.value = true;
        }

      });
    } catch (e) {
      debugPrint('Error initiating Driver Chat WS: $e');
      _onSocketDisconnected();
    }
  }

  void _onSocketDisconnected() {
    connectionStatus.value = 'Offline';
    isConnected.value = false;
    _channelSub?.cancel();
    _channel = null;
    onlineRoles.clear();
    _onlineUserIdsByRole.clear();

    // Auto reconnect if not disposed
    if (!_isDisposed) {
      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(const Duration(seconds: 4), () {
        if (!_isDisposed && !isConnected.value) {
          connectSocket();
        }
      });
    }
  }

  void disconnectSocket() {
    _channelSub?.cancel();
    _channelSub = null;
    try {
      _channel?.sink.close();
    } catch (_) {}
    _channel = null;
    isConnected.value = false;
    onlineRoles.clear();
    _onlineUserIdsByRole.clear();
  }

  // 4. Handle incoming WebSocket events
  void _handleIncomingSocketMessage(dynamic rawData) {
    try {
      final Map<String, dynamic> payload =
          rawData is String ? jsonDecode(rawData) : Map<String, dynamic>.from(rawData);

      final String eventType = (payload['event'] ?? '').toString();
      final dynamic data = payload['data'];

      debugPrint('📩 Driver Chat WS Event: $eventType | Data: $data');

      switch (eventType) {
        // 🟢 PRESENCE EVENTS HANDLING (ONLINE / OFFLINE UPDATE)
        case 'presence_change':
          dynamic presenceData = data;
          if (presenceData is String) {
            try {
              presenceData = jsonDecode(presenceData);
            } catch (_) {}
          }
          if (presenceData != null && presenceData is Map) {
            final String rawRole = (presenceData['role'] ?? '').toString().trim();
            final String normalized = normalizeRole(rawRole);
            final String userId = (presenceData['user_id'] ?? '').toString().trim();
            final String status = (presenceData['status'] ?? '').toString().toUpperCase().trim();
            final bool isOnline = status == 'ONLINE' || status == '1' || status == 'TRUE';

            debugPrint('🟢 WS Presence Change -> RawRole: $rawRole, Normalized: $normalized, User: $userId, Status: $status (isOnline: $isOnline)');

            if (normalized.isNotEmpty) {
              final userSet = _onlineUserIdsByRole.putIfAbsent(normalized, () => <String>{});
              if (isOnline) {
                if (userId.isNotEmpty) {
                  userSet.add(userId);
                }
                onlineRoles.add(normalized);
                if (rawRole.isNotEmpty) onlineRoles.add(rawRole.toUpperCase());
              } else {
                if (userId.isNotEmpty) {
                  userSet.remove(userId);
                  if (userSet.isEmpty) {
                    onlineRoles.remove(normalized);
                    if (rawRole.isNotEmpty) onlineRoles.remove(rawRole.toUpperCase());
                  }
                } else {
                  userSet.clear();
                  onlineRoles.remove(normalized);
                  if (rawRole.isNotEmpty) onlineRoles.remove(rawRole.toUpperCase());
                }
              }
            }
          }
          break;

        case 'active_presence_list':
          debugPrint('🟢 WS Active Presence List: $data');
          dynamic listData = data;
          if (listData is String) {
            try {
              listData = jsonDecode(listData);
            } catch (_) {}
          }
          if (listData != null && listData is List) {
            onlineRoles.clear();
            _onlineUserIdsByRole.clear();

            for (var item in listData) {
              if (item is Map) {
                final String rawRole = (item['role'] ?? '').toString().trim();
                final String normalized = normalizeRole(rawRole);
                final String userId = (item['user_id'] ?? '').toString().trim();
                if (normalized.isNotEmpty) {
                  final userSet = _onlineUserIdsByRole.putIfAbsent(normalized, () => <String>{});
                  if (userId.isNotEmpty) {
                    userSet.add(userId);
                  }
                  onlineRoles.add(normalized);
                  if (rawRole.isNotEmpty) onlineRoles.add(rawRole.toUpperCase());
                }
              }
            }
            debugPrint('🟢 WS Active Online Roles: $onlineRoles');
          }
          break;

        case 'message_sent_ack':
          if (data != null && data['message'] != null) {
            final msgMap = Map<String, dynamic>.from(data['message']);
            final newMsg = ChatMessageModel.fromJson(msgMap);

            final targetRole = (newMsg.receiverRole ?? activeRoleKey.value).toUpperCase().trim();
            final list = _getOrCreateListForRole(targetRole);

            final existingIndex = list.indexWhere((m) => m.id != null && m.id == newMsg.id);
            if (existingIndex == -1) {
              list.add(newMsg);
            } else {
              list[existingIndex] = newMsg;
            }
          }
          break;

        case 'new_message':
          if (data != null) {
            final msgMap = Map<String, dynamic>.from(data);
            final newMsg = ChatMessageModel.fromJson(msgMap);

            final senderRole = (newMsg.senderRole ?? '').toUpperCase().trim();
            final list = _getOrCreateListForRole(senderRole);

            final existingIndex = list.indexWhere((m) => m.id != null && m.id == newMsg.id);
            if (existingIndex == -1) {
              list.add(newMsg);
            } else {
              list[existingIndex] = newMsg;
            }

            // Haptic vibration feedback
            HapticFeedback.lightImpact();

            // Check if currently viewing this role
            if (activeRoleKey.value == senderRole) {
              // Automatically mark as read
              if (newMsg.id != null) {
                sendMarkAsRead([newMsg.id], senderId: newMsg.senderId, senderRole: senderRole);
              }
            } else {
              // Increment unread count for this role
              unreadByRole[senderRole]?.value += 1;
            }
          }
          break;

        case 'message_status_update':
          if (data != null) {
            final dynamic messageId = data['message_id'];
            final String status = (data['status'] ?? 'DELIVERED').toString();

            if (status.toUpperCase() == 'DELIVERED') {
              _updateMessageStatusAcrossRoles(messageId, 'DELIVERED', isRead: false);
            }
          }
          break;

        case 'messages_read_ack':
          if (data != null && data['message_ids'] is List) {
            final List ids = data['message_ids'];
            for (var id in ids) {
              _updateMessageStatusAcrossRoles(id, 'READ', isRead: true);
            }
          }
          break;

        case 'user_typing':
          if (data != null) {
            final bool isTyping = data['is_typing'] == true;
            final String role = (data['role'] ?? data['sender_role'] ?? activeRoleKey.value)
                .toString()
                .toUpperCase()
                .trim();

            if (!isTypingByRole.containsKey(role)) {
              isTypingByRole[role] = false.obs;
            }
            isTypingByRole[role]!.value = isTyping;
          }
          break;

        default:
          debugPrint('Unknown chat WS event: $eventType');
      }
    } catch (e) {
      debugPrint('Error parsing chat socket message: $e');
    }
  }

  void _updateMessageStatusAcrossRoles(dynamic messageId, String status, {required bool isRead}) {
    if (messageId == null) return;
    for (var list in messagesByRole.values) {
      final index = list.indexWhere((m) => m.id != null && m.id.toString() == messageId.toString());
      if (index != -1) {
        list[index].status = status;
        if (isRead) list[index].isRead = true;
        list.refresh();
      }
    }
  }

  // 5. Load Chat History for a role
  Future<void> loadChatHistory(String roleKey) async {
    final key = roleKey.toUpperCase().trim();
    try {
      isLoadingHistory.value = true;
      final url = 'chat/history?company_id=$companyId&user_id=$driverId&role=DRIVER&target_id=$driverId&target_role=$key&chat_type=DRIVER_CHAT';
      debugPrint('📥 Loading Chat History: $url');

      final response = await Api().get(url);
      if (response != null && response.data != null) {
        final resData = response.data;
        List<dynamic>? rawMessages;

        if (resData is Map && resData['data'] is List) {
          rawMessages = resData['data'];
        } else if (resData is List) {
          rawMessages = resData;
        }

        final list = _getOrCreateListForRole(key);
        list.clear();

        final List<dynamic> unreadIds = [];

        if (rawMessages != null) {
          for (var item in rawMessages) {
            if (item is Map) {
              final msg = ChatMessageModel.fromJson(Map<String, dynamic>.from(item));
              list.add(msg);

              // If received by driver and not read yet
              if (!msg.isSentByMe(driverId) && !msg.isRead && msg.id != null) {
                unreadIds.add(msg.id);
              }
            }
          }
        }

        // If active screen is this role, mark all unread as read immediately
        if (unreadIds.isNotEmpty && activeRoleKey.value == key) {
          sendMarkAsRead(unreadIds, senderId: driverId, senderRole: key);
        }
      }
    } catch (e) {
      debugPrint('loadChatHistory error: $e');
    } finally {
      isLoadingHistory.value = false;
    }
  }

  // 6. Send Driver Message
  void sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    if (!isConnected.value || _channel == null) {
      Get.snackbar(
        'Offline',
        'Connecting to chat server, please wait...',
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
      connectSocket();
      return;
    }

    final payload = {
      'event': 'send_message',
      'receiver_role': activeRoleKey.value,
      'chat_type': 'DRIVER_CHAT',
      'message_type': 'text',
      'content': trimmed,
    };

    try {
      _channel?.sink.add(jsonEncode(payload));
      debugPrint('📤 Driver Sent Chat Msg: $payload');
    } catch (e) {
      debugPrint('Send message socket error: $e');
    }

    // Stop typing state immediately after send
    _sendTypingEvent(false);
    _typingDebounceTimer?.cancel();
  }

  // 7. Typing Indicator Handler
  void handleTyping() {
    if (!isConnected.value || _channel == null) return;

    _sendTypingEvent(true);

    _typingDebounceTimer?.cancel();
    _typingDebounceTimer = Timer(const Duration(milliseconds: 1500), () {
      _sendTypingEvent(false);
    });
  }

  void _sendTypingEvent(bool isTyping) {
    if (!isConnected.value || _channel == null) return;
    try {
      final payload = {
        'event': isTyping ? 'typing_start' : 'typing_stop',
        'target_role': activeRoleKey.value,
        'target_id': null,
      };
      _channel?.sink.add(jsonEncode(payload));
    } catch (_) {}
  }

  // 8. Mark Messages as Read
  void sendMarkAsRead(List<dynamic> messageIds, {dynamic senderId, String? senderRole}) {
    if (messageIds.isEmpty || _channel == null || !isConnected.value) return;

    try {
      final payload = {
        'event': 'mark_as_read',
        'message_ids': messageIds,
        'sender_id': senderId ?? driverId,
        'sender_role': senderRole ?? activeRoleKey.value,
      };
      _channel?.sink.add(jsonEncode(payload));
      debugPrint('👀 Sent mark_as_read: $payload');
    } catch (e) {
      debugPrint('sendMarkAsRead socket error: $e');
    }
  }
}
