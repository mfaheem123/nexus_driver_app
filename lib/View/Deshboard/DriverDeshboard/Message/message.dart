import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:driver_app_alpha/Component/addsuggestion.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Message/Controller/driver_chat_controller.dart';
import 'package:driver_app_alpha/View/Deshboard/DriverDeshboard/Message/Model/chat_models.dart';

class DeshBoardMessageScreen extends StatefulWidget {
  const DeshBoardMessageScreen({super.key});

  @override
  State<DeshBoardMessageScreen> createState() => _DeshBoardMessageScreenState();
}

class _DeshBoardMessageScreenState extends State<DeshBoardMessageScreen> with TickerProviderStateMixin {
  final DriverChatController chatController = Get.isRegistered<DriverChatController>()
      ? Get.find<DriverChatController>()
      : Get.put(DriverChatController());

  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  TabController? _tabController;
  final RxString _inputText = ''.obs;
  final RxBool _showScrollToBottom = false.obs;

  final List<String> _quickSuggestions = [
    "PASSENGER ON BOARD",
    "STUCK IN TRAFFIC",
    "GOING ON BREAK",
    "I AM CLEAR",
    "BOOK ME ON",
    "CALL ME",
  ];

  @override
  void initState() {
    super.initState();
    _initTabController(forceSuperAdmin: true);

    _inputController.addListener(() {
      _inputText.value = _inputController.text;
    });

    _scrollController.addListener(() {
      if (_scrollController.hasClients) {
        final maxScroll = _scrollController.position.maxScrollExtent;
        final currentScroll = _scrollController.position.pixels;
        _showScrollToBottom.value = (maxScroll - currentScroll) > 120;
      }
    });

    // Listen for changes in roles
    ever(chatController.roles, (_) {
      _initTabController(forceSuperAdmin: true);
    });

    // When new message is added or sent, auto scroll to bottom
    ever(chatController.messagesByRole, (_) {
      _scrollToBottom();
    });
  }

  void _initTabController({bool forceSuperAdmin = true}) {
    final roles = chatController.roles;
    if (roles.isEmpty) return;

    int targetIndex = 0;
    if (forceSuperAdmin) {
      final sIdx = roles.indexWhere(
        (r) => r.roleKey == 'SUPER ADMIN' || r.roleKey.contains('SUPER'),
      );
      if (sIdx >= 0) targetIndex = sIdx;
    } else {
      final curIdx = roles.indexWhere((r) => r.roleKey == chatController.activeRoleKey.value);
      targetIndex = curIdx >= 0 ? curIdx : 0;
    }

    _tabController?.dispose();
    _tabController = TabController(
      length: roles.length,
      vsync: this,
      initialIndex: targetIndex,
    );

    _tabController!.addListener(() {
      if (!_tabController!.indexIsChanging) {
        final selectedRole = chatController.roles[_tabController!.index];
        chatController.selectRole(selectedRole);
        _scrollToBottom();
      }
    });

    // Synchronize active role and load chat history immediately
    final targetRole = roles[targetIndex];
    chatController.selectRole(targetRole);

    if (mounted) setState(() {});
    _scrollToBottom();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _openSuggestionSheet() {
    Get.bottomSheet(
      AddsuggestionWidget(
        onSelect: (value) {
          _inputController.text = value.toString().toUpperCase();
          chatController.handleTyping();
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
    );
  }

  void _sendMessage() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;

    chatController.sendMessage(text);
    _inputController.clear();
    _scrollToBottom();
  }

  bool _isSameDay(DateTime? d1, DateTime? d2) {
    if (d1 == null || d2 == null) return false;
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  String _formatDateHeader(DateTime? date) {
    if (date == null) return '';
    final now = DateTime.now();
    final local = date.toLocal();
    final today = DateTime(now.year, now.month, now.day);
    final messageDay = DateTime(local.year, local.month, local.day);
    final difference = today.difference(messageDay).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';

    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  String _formatTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    final local = dateTime.toLocal();
    int hour = local.hour;
    final minute = local.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    hour = hour % 12;
    if (hour == 0) hour = 12;
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    const brandPurple = Color.fromARGB(255, 91, 19, 128);

    return Scaffold(
      backgroundColor: const Color(0xFFEFEAE2),
      appBar: AppBar(
        backgroundColor: brandPurple,
        elevation: 1,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: Obx(() {
          final isTyping = chatController.isCurrentRoleTyping;
          final status = chatController.connectionStatus.value;
          final isWsConnected = chatController.isConnected.value;
          final isRoleOnline = chatController.isRoleOnline(chatController.activeRoleKey.value);

          String subtitleText;
          Color dotColor;
          Color textColor;

          if (!isWsConnected) {
            subtitleText = status.toUpperCase();
            dotColor = (status == 'Connecting') ? Colors.amber : Colors.redAccent;
            textColor = Colors.white70;
          } else if (isTyping) {
            subtitleText = "TYPING...";
            dotColor = const Color(0xFF25D366);
            textColor = const Color(0xFF25D366);
          } else if (isRoleOnline) {
            subtitleText = "ONLINE";
            dotColor = const Color(0xFF25D366);
            textColor = const Color(0xFF81C784);
          } else {
            subtitleText = "OFFLINE";
            dotColor = Colors.white38;
            textColor = Colors.white60;
          }

          final activeName = chatController.activeRoleName.value.isNotEmpty
              ? chatController.activeRoleName.value.toUpperCase().trim()
              : "CHAT";

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                activeName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dotColor,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    subtitleText,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 11,
                      fontStyle: isTyping ? FontStyle.italic : FontStyle.normal,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
        actions: [
          // Driver ID & Company ID Info
          Padding(
            padding: const EdgeInsets.only(right: 6.0),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  "C:${chatController.companyId} | D:${chatController.driverId}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: "Reconnect & Refresh",
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              chatController.connectSocket();
              chatController.loadChatHistory(chatController.activeRoleKey.value);
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Obx(() {
            final roles = chatController.roles;
            if (roles.isEmpty || _tabController == null || _tabController!.length != roles.length) {
              return const SizedBox(height: 48);
            }

            return Container(
              color: brandPurple,
              child: TabBar(
                controller: _tabController,
                isScrollable: roles.length > 2,
                indicatorWeight: 3.5,
                indicatorColor: Colors.white,
                indicatorSize: TabBarIndicatorSize.tab,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white60,
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
                tabs: roles.map((role) {
                  return Obx(() {
                    final unreadCount = chatController.unreadByRole[role.roleKey]?.value ?? 0;
                    final isRoleOnline = chatController.isRoleOnline(role.roleKey);

                    return Tab(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            role.name.toUpperCase().trim(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                            ),
                          ),
                          if (isRoleOnline) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Color(0xFF25D366),
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x6625D366),
                                    blurRadius: 4,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (unreadCount > 0) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.redAccent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                unreadCount.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    );
                  });
                }).toList(),
              ),
            );
          }),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFEBE5DE),
        ),
        child: Column(
          children: [
            // Chat messages list + floating scroll button
            Expanded(
              child: Stack(
                children: [
                  Obx(() {
                    final messages = chatController.currentMessages;
                    final myDriverId = chatController.driverId;
                    final isLoading = chatController.isLoadingHistory.value;

                    if (isLoading && messages.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(color: brandPurple),
                      );
                    }

                    if (messages.isEmpty) {
                      return _buildEmptyState(brandPurple);
                    }

                    // Auto-scroll when messages change
                    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());

                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      itemCount: messages.length,
                      itemBuilder: (context, index) {
                        final msg = messages[index];
                        final isMe = msg.isSentByMe(myDriverId);

                        final showDateHeader = index == 0 ||
                            !_isSameDay(messages[index - 1].createdAt, msg.createdAt);

                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (showDateHeader) _buildDateChip(msg.createdAt),
                            _buildMessageBubble(msg, isMe, brandPurple),
                          ],
                        );
                      },
                    );
                  }),

                  // Floating Scroll To Bottom Button
                  Obx(() {
                    if (_showScrollToBottom.value) {
                      return Positioned(
                        bottom: 12,
                        right: 14,
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          elevation: 3,
                          shadowColor: Colors.black26,
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _scrollToBottom,
                            child: const Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Icon(
                                Icons.keyboard_arrow_down,
                                size: 22,
                                color: brandPurple,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ],
              ),
            ),

            // Live typing indicator banner
            Obx(() {
              if (chatController.isCurrentRoleTyping) {
                return Container(
                  alignment: Alignment.centerLeft,
                  margin: const EdgeInsets.only(left: 14, bottom: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.edit_note_rounded, size: 16, color: Color(0xFF128C7E)),
                      const SizedBox(width: 6),
                      Text(
                        "${chatController.activeRoleName.value} is typing...",
                        style: const TextStyle(
                          color: Color(0xFF128C7E),
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            }),

            // Chat input bar with quick templates row
            _buildChatInputBar(brandPurple),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(Color brandPurple) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: brandPurple.withValues(alpha: 0.12),
                    blurRadius: 16,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                size: 50,
                color: brandPurple,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              "CHAT WITH ${chatController.activeRoleName.value.toUpperCase()}",
              style: const TextStyle(
                color: Color(0xFF1E293B),
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              "Fast 2-way messaging with dispatch team.\nTap a quick template below or type your message.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12.5,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _quickSuggestions.map((text) {
                return InkWell(
                  onTap: () {
                    _inputController.text = text.toUpperCase();
                    chatController.handleTyping();
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: brandPurple.withValues(alpha: 0.35), width: 1.0),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 3,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Text(
                      text.toUpperCase(),
                      style: TextStyle(
                        color: brandPurple,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateChip(DateTime? date) {
    final text = _formatDateHeader(date);
    if (text.isEmpty) return const SizedBox.shrink();

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Text(
          text.toUpperCase(),
          style: TextStyle(
            color: Colors.blueGrey.shade700,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessageModel msg, bool isMe, Color brandPurple) {
    final timeStr = _formatTime(msg.createdAt);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        decoration: BoxDecoration(
          color: isMe ? const Color(0xFFD9FDD3) : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(14),
            topRight: const Radius.circular(14),
            bottomLeft: isMe ? const Radius.circular(14) : const Radius.circular(3),
            bottomRight: isMe ? const Radius.circular(3) : const Radius.circular(14),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
          border: Border.all(
            color: isMe ? const Color(0xFFBFEAB3) : Colors.black.withValues(alpha: 0.04),
            width: 0.7,
          ),
        ),
        padding: const EdgeInsets.only(left: 12, right: 12, top: 7, bottom: 5),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(bottom: 3.0),
                child: Text(
                  (msg.senderRole != null && msg.senderRole!.isNotEmpty)
                      ? msg.senderRole!.toUpperCase().trim()
                      : chatController.activeRoleName.value.toUpperCase().trim(),
                  style: TextStyle(
                    color: brandPurple,
                    fontWeight: FontWeight.w800,
                    fontSize: 11,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            Text(
              msg.content,
              style: const TextStyle(
                color: Color(0xFF111B21),
                fontSize: 14.5,
                height: 1.3,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  timeStr,
                  style: const TextStyle(
                    color: Color(0xFF667781),
                    fontSize: 10.5,
                  ),
                ),
                if (isMe) ...[
                  const SizedBox(width: 4),
                  _buildStatusTick(msg),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTick(ChatMessageModel msg) {
    if (msg.isRead || msg.status == 'READ') {
      return const Icon(Icons.done_all, size: 15, color: Color(0xFF53BDEB));
    } else if (msg.status == 'DELIVERED') {
      return const Icon(Icons.done_all, size: 15, color: Color(0xFF8696A0));
    } else {
      return const Icon(Icons.done, size: 15, color: Color(0xFF8696A0));
    }
  }

  Widget _buildQuickSuggestionsRow(Color brandPurple) {
    return Container(
      height: 32,
      margin: const EdgeInsets.only(bottom: 6),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        scrollDirection: Axis.horizontal,
        itemCount: _quickSuggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final suggestion = _quickSuggestions[index];
          return InkWell(
            onTap: () {
              _inputController.text = suggestion.toUpperCase();
              chatController.handleTyping();
            },
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: brandPurple.withValues(alpha: 0.35), width: 0.9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  suggestion.toUpperCase(),
                  style: TextStyle(
                    color: brandPurple,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildChatInputBar(Color brandPurple) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F2F5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 3,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildQuickSuggestionsRow(brandPurple),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Suggestion Sheet button (+)
                Container(
                  margin: const EdgeInsets.only(bottom: 2),
                  child: IconButton(
                    tooltip: "Quick Templates",
                    icon: Icon(Icons.add_circle, color: brandPurple, size: 30),
                    onPressed: _openSuggestionSheet,
                  ),
                ),
                // Text Input Pill
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.grey.shade300, width: 0.9),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            onChanged: (_) => chatController.handleTyping(),
                            onSubmitted: (_) => _sendMessage(),
                            minLines: 1,
                            maxLines: 4,
                            textInputAction: TextInputAction.send,
                            style: const TextStyle(fontSize: 14, color: Color(0xFF1E293B)),
                            decoration: const InputDecoration(
                              hintText: "Type a message...",
                              hintStyle: TextStyle(color: Colors.grey, fontSize: 13.5),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                        Obx(() {
                          if (_inputText.value.isNotEmpty) {
                            return GestureDetector(
                              onTap: () => _inputController.clear(),
                              child: Padding(
                                padding: const EdgeInsets.all(4.0),
                                child: Icon(Icons.close, size: 16, color: Colors.grey.shade400),
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Send button in brandPurple
                Container(
                  margin: const EdgeInsets.only(bottom: 2),
                  child: Material(
                    color: brandPurple,
                    shape: const CircleBorder(),
                    elevation: 2,
                    shadowColor: brandPurple.withValues(alpha: 0.35),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _sendMessage,
                      child: const Padding(
                        padding: EdgeInsets.all(10.0),
                        child: Icon(Icons.send_rounded, color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
