import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart' hide Card;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/encryption/document_vault_service.dart';
import '../../core/state/app_notifications_provider.dart';
import '../../core/state/feature_permission_service.dart';
import '../../core/state/vault_state.dart';
import '../../core/sync/backend_client.dart';
import '../../core/sync/backend_sync_credentials.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/desktop_atmosphere.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';
import '../../core/widgets/workspace_header.dart';
import '../documents/documents_screen.dart';
import 'portfolio_draft_sheet.dart';

class _ChatMessage {
  const _ChatMessage({required this.role, required this.text});

  final String role;
  final String text;

  Map<String, dynamic> toJson() => {'role': role, 'text': text};

  factory _ChatMessage.fromJson(Map<String, dynamic> json) => _ChatMessage(
    role: json['role']?.toString() ?? 'user',
    text: json['text']?.toString() ?? '',
  );
}

class _AiChatSession {
  const _AiChatSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.messages,
  });

  final String id;
  final String title;
  final String createdAt;
  final List<_ChatMessage> messages;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'createdAt': createdAt,
    'messages': [for (final m in messages) m.toJson()],
  };

  factory _AiChatSession.fromJson(Map<String, dynamic> json) => _AiChatSession(
    id: json['id']?.toString() ?? const Uuid().v4(),
    title: json['title']?.toString() ?? 'FinGrow AI Chat',
    createdAt: json['createdAt']?.toString() ?? '',
    messages: (json['messages'] is List)
        ? (json['messages'] as List)
              .whereType<Map>()
              .map((m) => _ChatMessage.fromJson(Map<String, dynamic>.from(m)))
              .where((m) => m.text.isNotEmpty)
              .toList()
        : const <_ChatMessage>[],
  );
}

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key, this.openChat = false});

  final bool openChat;

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  static const _chatStorage = FlutterSecureStorage();
  static const _samplePrompts = [
    'Why did my spending change recently?',
    'Analyze my investments & portfolio performance',
    'How can I increase my monthly surplus?',
  ];

  final _inputController = TextEditingController();
  final _scrollController = ScrollController();

  List<_AiChatSession> _sessions = [];
  String? _activeSessionId;
  List<_ChatMessage> _messages = [];
  final Set<String> _attachedDocIds = <String>{};
  bool _sending = false;
  bool _restored = false;

  String get _storageKey {
    final profileId = ref.read(vaultSessionProvider).activeProfileId ?? 'local';
    return 'fingrow.ai.chats.v2:$profileId';
  }

  @override
  void initState() {
    super.initState();
    _restoreSessions();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _restoreSessions() async {
    try {
      final raw = await _chatStorage.read(key: _storageKey);
      if (!mounted) return;
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          final loaded = decoded
              .whereType<Map>()
              .map(
                (item) => _AiChatSession.fromJson(Map<String, dynamic>.from(item)),
              )
              .toList();
          if (loaded.isNotEmpty) {
            setState(() {
              _sessions = loaded;
              _activeSessionId = loaded.first.id;
              _messages = List.of(loaded.first.messages);
              _restored = true;
            });
            return;
          }
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _restored = true);
  }

  Future<void> _persistSessions(List<_AiChatSession> next) async {
    try {
      await _chatStorage.write(
        key: _storageKey,
        value: jsonEncode([for (final s in next.take(25)) s.toJson()]),
      );
    } catch (_) {}
  }

  void _startNewChat() {
    setState(() {
      _activeSessionId = null;
      _messages = [];
      _attachedDocIds.clear();
      _inputController.clear();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Map<String, dynamic> _buildFinancialSummary() {
    final accounts = ref.read(accountsStreamProvider).value ?? const <Account>[];
    final txs = ref.read(transactionsStreamProvider).value ?? const <Transaction>[];
    final cards = ref.read(cardsStreamProvider).value ?? const <Card>[];
    final holdings =
        ref.read(investmentHoldingsProvider).value ?? const <InvestmentHolding>[];

    final totalBalanceMinor = accounts.fold<int>(
      0,
      (sum, a) => sum + a.balanceMinor,
    );
    final now = DateTime.now();
    int monthlyIncome = 0;
    int monthlyExpense = 0;
    final categoryTotals = <String, int>{};

    for (final tx in txs) {
      if (tx.type == 'income') monthlyIncome += tx.amountMinor;
      if (tx.type == 'expense') {
        monthlyExpense += tx.amountMinor;
        categoryTotals[tx.category] =
            (categoryTotals[tx.category] ?? 0) + tx.amountMinor;
      }
    }

    final overdueMinor = cards
        .where(
          (c) =>
              c.paymentDueAt != null &&
              c.paymentDueAt!.isBefore(now) &&
              c.outstandingMinor > 0,
        )
        .fold<int>(0, (sum, c) => sum + c.outstandingMinor);

    var investedMinor = 0;
    var investmentCurrentMinor = 0;
    for (final h in holdings) {
      investedMinor += (h.quantity * h.averagePriceMinor).round();
      investmentCurrentMinor += (h.quantity * h.currentPriceMinor).round();
    }

    final sortedCategories = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'currency': accounts.isNotEmpty ? accounts.first.currency : 'INR',
      'totalBalanceMinor': totalBalanceMinor,
      'monthlyIncomeMinor': monthlyIncome,
      'monthlyExpenseMinor': monthlyExpense,
      'overdueMinor': overdueMinor,
      'investedMinor': investedMinor,
      'investmentCurrentMinor': investmentCurrentMinor,
      'holdingsCount': holdings.length,
      'accountCount': accounts.length,
      'cardCount': cards.length,
      'topCategories': [
        for (final entry in sortedCategories.take(5))
          {'category': entry.key, 'amountMinor': entry.value},
      ],
    };
  }

  Future<List<Map<String, dynamic>>> _prepareAttachedDocuments(
    List<Document> docs,
  ) async {
    final session = ref.read(vaultSessionProvider);
    final dbKey = session.databaseKey;
    final out = <Map<String, dynamic>>[];
    for (final doc in docs) {
      String? b64;
      if (dbKey != null &&
          doc.encryptedFilePath.isNotEmpty &&
          await File(doc.encryptedFilePath).exists()) {
        try {
          final bytes = await DocumentVaultService.decrypt(
            encryptedPath: doc.encryptedFilePath,
            documentId: doc.id,
            profileId: doc.profileId,
            databaseKey: dbKey,
          );
          if (bytes.length <= 8 * 1024 * 1024) {
            b64 = base64Encode(bytes);
          }
        } catch (_) {}
      }
      out.add({
        'id': doc.id,
        'title': doc.title,
        'category': doc.category,
        'mimeType': doc.mimeType,
        'base64Content': ?b64,
      });
    }
    return out;
  }

  Future<void> _sendPrompt([String? preset]) async {
    final question = (preset ?? _inputController.text).trim();
    if (question.isEmpty || _sending) return;

    final allowed = await FeaturePermissionService.ensureConsent(
      context,
      FinGrowFeature.ai,
    );
    if (!allowed || !mounted) return;

    final allDocs =
        ref.read(documentsStreamProvider).value ?? const <Document>[];
    final selectedDocs = allDocs
        .where((d) => _attachedDocIds.contains(d.id))
        .toList();
    final attachedIds = selectedDocs.map((d) => d.id).toList();

    final displayQuestion = selectedDocs.isNotEmpty
        ? '$question\n\n[Attached: ${selectedDocs.map((d) => d.title).join(', ')}]'
        : question;

    final userMsg = _ChatMessage(role: 'user', text: displayQuestion);
    final priorHistory = List.of(_messages);
    final nextMessages = [...priorHistory, userMsg];

    if (preset == null) _inputController.clear();
    setState(() {
      _messages = nextMessages;
      _sending = true;
    });
    _scrollToBottom();

    final notices = ref.read(appNotificationsProvider.notifier);
    final vault = ref.read(vaultSessionProvider.notifier);
    final profileId = vault.currentProfileId;
    final summary = _buildFinancialSummary();

    try {
      final creds = await BackendSyncCredentials.read();
      final attachedPayloads = selectedDocs.isNotEmpty
          ? await _prepareAttachedDocuments(selectedDocs)
          : const <Map<String, dynamic>>[];

      final reply = await FinGrowBackendClient.askAiChat(
        token: creds?.accessToken,
        question: question,
        history: priorHistory
            .reversed
            .take(12)
            .toList()
            .reversed
            .map((m) => {'role': m.role, 'text': m.text})
            .toList(),
        summary: summary,
        attachedDocumentIds: attachedIds,
        attachedDocuments: attachedPayloads,
      );

      if (!vault.isUnlocked || vault.currentProfileId != profileId) return;

      final assistantMsg = _ChatMessage(role: 'assistant', text: reply);
      final updatedMessages = [...nextMessages, assistantMsg];

      final sessionId = _activeSessionId ?? const Uuid().v4();
      final existingIndex = _sessions.indexWhere((s) => s.id == sessionId);
      final title = existingIndex >= 0
          ? _sessions[existingIndex].title
          : question.length > 54
          ? '${question.substring(0, 54)}…'
          : question;
      final createdAt = existingIndex >= 0
          ? _sessions[existingIndex].createdAt
          : DateTime.now().toIso8601String();
      final updatedSession = _AiChatSession(
        id: sessionId,
        title: title,
        createdAt: createdAt,
        messages: updatedMessages,
      );
      final nextSessions = existingIndex >= 0
          ? [
              for (final s in _sessions)
                if (s.id == sessionId) updatedSession else s,
            ]
          : [updatedSession, ..._sessions];

      await _persistSessions(nextSessions);

      final isViewingScreen =
          mounted &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

      if (mounted) {
        setState(() {
          _sessions = nextSessions;
          _activeSessionId = sessionId;
          _messages = updatedMessages;
          _attachedDocIds.clear();
          _sending = false;
        });
        _scrollToBottom();
      }


      if (!isViewingScreen) {
        notices.postMoneyNotification(
          id: 'ai_reply_${sessionId}_${updatedMessages.length}',
          title: 'FinGrow AI replied',
          subtitle: 'Open Insights to read the response.',
          routeTarget: '/insights?chat=1',
        );
      }
    } catch (error) {
      final errText = error is StateError
          ? error.message
          : 'FinGrow AI could not respond right now. Check your connection and try again.';
      final errMessages = [
        ...nextMessages,
        _ChatMessage(role: 'assistant', text: errText),
      ];
      if (mounted) {
        setState(() {
          _messages = errMessages;
          _attachedDocIds.clear();
          _sending = false;
        });
        _scrollToBottom();
      }
    }
  }

  void _openAttachPicker() {
    final fg = FinGrowPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          final docs =
              ref.watch(documentsStreamProvider).value ?? const <Document>[];
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetCtx).size.height * 0.72,
            ),
            decoration: BoxDecoration(
              color: fg.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border(top: BorderSide(color: fg.borderSubtle)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: fg.border,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Attach or Upload Document',
                            style: FinGrowTypography.headingSmall,
                          ),
                        ),
                        FinGrowButton(
                          text: '+ Upload file',
                          isCompact: true,
                          isFullWidth: false,
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            showFinGrowBottomSheet(
                              context: context,
                              title: 'Upload Document',
                              child: AddDocumentSheet(
                                onSaved: (docId) {
                                  if (!mounted) return;
                                  setState(() => _attachedDocIds.add(docId));
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Select saved vault documents to include with your AI question, or upload a new file for review.',
                      style: FinGrowTypography.caption.copyWith(
                        color: fg.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (docs.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Text(
                            'No documents in your vault yet. Tap + Upload file above.',
                            style: FinGrowTypography.bodySmall.copyWith(
                              color: fg.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: docs.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, index) {
                            final doc = docs[index];
                            final selected = _attachedDocIds.contains(doc.id);
                            return ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: selected
                                      ? fg.primary
                                      : fg.borderSubtle,
                                ),
                              ),
                              tileColor: selected
                                  ? fg.primarySoft.withValues(alpha: 0.45)
                                  : fg.surfaceAlt,
                              leading: Icon(
                                doc.mimeType.startsWith('image/')
                                    ? Icons.image_outlined
                                    : Icons.description_outlined,
                                color: selected ? fg.primary : fg.textSecondary,
                              ),
                              title: Text(
                                doc.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: FinGrowTypography.labelLarge,
                              ),
                              subtitle: Text(
                                doc.category.toUpperCase(),
                                style: FinGrowTypography.caption.copyWith(
                                  color: fg.textSecondary,
                                ),
                              ),
                              trailing: Icon(
                                selected
                                    ? Icons.check_circle_rounded
                                    : Icons.add_circle_outline_rounded,
                                color: selected ? fg.primary : fg.textMuted,
                              ),
                              onTap: () {
                                setState(() {
                                  if (selected) {
                                    _attachedDocIds.remove(doc.id);
                                  } else {
                                    _attachedDocIds.add(doc.id);
                                  }
                                });
                                setSheetState(() {});
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _openHistorySheet() {
    final fg = FinGrowPalette.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) {
          return Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(sheetCtx).size.height * 0.7,
            ),
            decoration: BoxDecoration(
              color: fg.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border(top: BorderSide(color: fg.borderSubtle)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'AI Chat History (${_sessions.length})',
                            style: FinGrowTypography.headingSmall,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(sheetCtx).pop();
                            _startNewChat();
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('New chat'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_sessions.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text(
                            'Your FinGrow AI conversations will appear here.',
                            style: FinGrowTypography.bodySmall.copyWith(
                              color: fg.textSecondary,
                            ),
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: _sessions.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, index) {
                            final session = _sessions[index];
                            final active = session.id == _activeSessionId;
                            return ListTile(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                                side: BorderSide(
                                  color: active ? fg.primary : fg.borderSubtle,
                                ),
                              ),
                              tileColor: active
                                  ? fg.primarySoft.withValues(alpha: 0.4)
                                  : fg.surfaceAlt,
                              leading: Icon(
                                Icons.chat_bubble_outline_rounded,
                                color: active ? fg.primary : fg.textSecondary,
                                size: 20,
                              ),
                              title: Text(
                                session.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: FinGrowTypography.labelLarge,
                              ),
                              subtitle: Text(
                                '${session.messages.length} messages',
                                style: FinGrowTypography.caption.copyWith(
                                  color: fg.textSecondary,
                                ),
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: fg.textMuted,
                                ),
                                onPressed: () async {
                                  final next = _sessions
                                      .where((s) => s.id != session.id)
                                      .toList();
                                  await _persistSessions(next);
                                  if (!mounted) return;
                                  setState(() {
                                    _sessions = next;
                                    if (_activeSessionId == session.id) {
                                      _activeSessionId = null;
                                      _messages = [];
                                    }
                                  });
                                  setSheetState(() {});
                                },
                              ),
                              onTap: () {
                                Navigator.of(sheetCtx).pop();
                                setState(() {
                                  _activeSessionId = session.id;
                                  _messages = List.of(session.messages);
                                });
                                _scrollToBottom();
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final allDocs =
        ref.watch(documentsStreamProvider).value ?? const <Document>[];
    final attachedDocs = allDocs
        .where((d) => _attachedDocIds.contains(d.id))
        .toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DesktopAtmosphere(
        child: SafeArea(
          child: Column(
            children: [
              WorkspaceHeader(
                eyebrow: 'FINGROW AI · RESEARCH & DOCUMENTS',
                title: 'Insights',
                actions: [
                  FinGrowButton(
                    text: '+ New chat',
                    isCompact: true,
                    isFullWidth: false,
                    onPressed: _sending ? null : _startNewChat,
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () => showFinGrowBottomSheet(
                      context: context,
                      title: 'Draft a portfolio purchase',
                      child: const PortfolioDraftSheet(),
                    ),
                    icon: const Icon(Icons.show_chart_rounded, size: 16),
                    label: const Text('Stock draft'),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Chat history',
                    icon: Icon(
                      Icons.history_rounded,
                      color: fg.textSecondary,
                    ),
                    onPressed: _openHistorySheet,
                  ),
                ],
              ),
              Expanded(
                child: !_restored
                    ? const Center(child: CircularProgressIndicator())
                    : _messages.isEmpty
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                        child: FinGrowCard(
                          child: Column(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: fg.primarySoft,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  Icons.auto_awesome_rounded,
                                  color: fg.primary,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'What would you like to research?',
                                style: FinGrowTypography.headingMedium,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Ask any question about your spending, accounts, or investments, or attach/upload documents for FinGrowVL to analyze.',
                                style: FinGrowTypography.bodySmall.copyWith(
                                  color: fg.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 18),
                              for (final prompt in _samplePrompts) ...[
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: _sending
                                        ? null
                                        : () => _sendPrompt(prompt),
                                    child: Text(
                                      prompt,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ],
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        itemCount: _messages.length + (_sending ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, index) {
                          if (_sending && index == _messages.length) {
                            return Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: fg.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: fg.borderSubtle),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: fg.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Researching with FinGrowVL…',
                                      style: FinGrowTypography.caption.copyWith(
                                        color: fg.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          final msg = _messages[index];
                          final isUser = msg.role == 'user';
                          return Align(
                            alignment: isUser
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: BoxConstraints(
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.82,
                              ),
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: isUser ? fg.primary : fg.surface,
                                borderRadius: BorderRadius.circular(16),
                                border: isUser
                                    ? null
                                    : Border.all(color: fg.borderSubtle),
                              ),
                              child: Text(
                                msg.text,
                                style: FinGrowTypography.bodySmall.copyWith(
                                  color: isUser
                                      ? fg.textOnAccent
                                      : fg.textPrimary,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              if (attachedDocs.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final doc in attachedDocs)
                        InputChip(
                          avatar: Icon(
                            Icons.description_outlined,
                            size: 16,
                            color: fg.primary,
                          ),
                          label: Text(
                            doc.title,
                            style: FinGrowTypography.caption,
                          ),
                          onDeleted: () => setState(
                            () => _attachedDocIds.remove(doc.id),
                          ),
                        ),
                    ],
                  ),
                ),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                decoration: BoxDecoration(
                  color: fg.surface,
                  border: Border(top: BorderSide(color: fg.borderSubtle)),
                ),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Attach or upload document',
                      onPressed: _sending ? null : _openAttachPicker,
                      icon: Icon(
                        Icons.add_circle_outline_rounded,
                        color: fg.primary,
                      ),
                    ),
                    Expanded(
                      child: FinGrowTextField(
                        controller: _inputController,
                        hintText: 'Ask FinGrow AI…',
                        onSubmitted: (_) => _sendPrompt(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _sending ? null : _sendPrompt,
                      icon: const Icon(Icons.send_rounded),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
