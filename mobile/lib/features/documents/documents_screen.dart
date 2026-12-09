import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../../core/database/database.dart';
import '../../core/database/database_providers.dart';
import '../../core/encryption/document_vault_service.dart';
import '../../core/state/app_notifications_provider.dart';
import '../../core/state/feature_permission_service.dart';
import '../../core/state/vault_state.dart';
import '../../core/sync/backend_client.dart';
import '../../core/sync/backend_sync_credentials.dart';
import '../../core/sync/vault_sync_service.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/portfolio_visual_theme.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/desktop_atmosphere.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';
import '../../core/widgets/workspace_header.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key, this.reviewId});
  final String? reviewId;

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  String? _selectedCategory;
  String _activeFilter = 'recent';
  final Set<String> _pinnedDocIds = <String>{};
  bool _autoOpenedReview = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncCloudDocs());
  }

  void _showReviewDialog(AppNotificationItem review) {
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(review.title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(review.subtitle),
              const SizedBox(height: 12),
              for (final entry in (review.documentReview ?? {}).entries)
                if (entry.value is List && (entry.value as List).isNotEmpty) ...[
                  Text(
                    switch (entry.key) {
                      'investmentTransactions' => 'Investment transactions',
                      'accounts' => 'Accounts',
                      'holdings' => 'Holdings',
                      _ => 'Transactions',
                    },
                    style: Theme.of(dialog).textTheme.titleSmall,
                  ),
                  for (final row in (entry.value as List).whereType<Map>().take(100))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        [
                          row['symbol'] ?? row['name'] ?? row['note'] ?? row['category'],
                          row['occurredAt'],
                          if (row['quantity'] != null) 'Units: ${row['quantity']}',
                        ].whereType<Object>().join(' · '),
                      ),
                    ),
                ],
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Done')),
        ],
      ),
    );
  }

  Future<void> _syncCloudDocs() async {
    final profileId = ref.read(activeProfileIdProvider);
    final dbKey = ref.read(vaultSessionProvider).databaseKey;
    if (profileId == null || dbKey == null) return;
    try {
      await ref.read(ledgerServiceProvider).syncAndPruneDocuments(
            profileId: profileId,
            databaseKey: dbKey,
          );
    } catch (_) {

    }
  }

  void _showUploadModal(BuildContext context) {
    showFinGrowBottomSheet(
      context: context,
      title: 'Upload Document',
      child: const AddDocumentSheet(),
    );
  }

  void _togglePin(String docId) {
    setState(() {
      if (_pinnedDocIds.contains(docId)) {
        _pinnedDocIds.remove(docId);
      } else {
        _pinnedDocIds.add(docId);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _pinnedDocIds.contains(docId)
              ? 'Document pinned for offline use.'
              : 'Offline pin removed.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final docs = ref.watch(documentsStreamProvider).value ?? [];
    final themeState = ref.watch(portfolioThemeStateProvider);

    final review = ref.watch(appNotificationsProvider).items
        .where((item) => item.id == widget.reviewId).firstOrNull;
    if (review != null && !_autoOpenedReview) {
      _autoOpenedReview = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showReviewDialog(review);
      });
    }
    final insuranceDocs = docs.where((d) => d.category.toLowerCase().contains('insurance')).length;
    final statementDocs = docs.where((d) => d.category.toLowerCase().contains('statement')).length;
    final investmentDocs = docs.where((d) => d.category.toLowerCase().contains('investment') || d.category.toLowerCase().contains('tax')).length;
    final receiptDocs = docs.where((d) => d.category.toLowerCase().contains('receipt')).length;

    final now = DateTime.now();
    final renewalCutoff = now.add(const Duration(days: 60));
    final renewalPastCutoff = now.subtract(const Duration(days: 90));
    final expiringDocs = docs.where((doc) {
      if (doc.renewalAt == null) return false;
      return doc.renewalAt!.isAfter(renewalPastCutoff) && doc.renewalAt!.isBefore(renewalCutoff);
    }).toList();

    List<Document> filteredDocs = List.of(docs);
    if (_selectedCategory != null) {
      filteredDocs = filteredDocs.where((d) => d.category.toLowerCase().contains(_selectedCategory!)).toList();
    }
    if (_activeFilter == 'expiring') {
      filteredDocs = filteredDocs.where((d) => expiringDocs.any((e) => e.id == d.id)).toList();
    } else if (_activeFilter == 'updates') {
      filteredDocs = filteredDocs.where((d) => d.category.toLowerCase().contains('statement')).toList();
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DesktopAtmosphere(
        child: SafeArea(
          child: Column(
            children: [
              WorkspaceHeader(
                eyebrow: 'DOCUMENT GUARDIAN',
                title: 'Document vault',
                actions: [
                  FinGrowButton(
                    text: '+ Upload',
                    isCompact: true,
                    onPressed: () => _showUploadModal(context),
                  ),
                ],
              ),
              if (review != null)
                ListTile(title: Text(review.title), subtitle: Text(review.subtitle),
                  trailing: const Icon(Icons.fact_check_outlined),
                  onTap: () => _showReviewDialog(review),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      FinGrowCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SAFE DOCUMENT VAULT',
                              style: FinGrowTypography.caption.copyWith(
                                color: themeState.primaryAction,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Your financial life, protected.',
                              style: FinGrowTypography.headingMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Policies, statements, and IDs encrypted locally with AES-256-GCM before storage.',
                              style: FinGrowTypography.bodySmall,
                            ),
                            const SizedBox(height: 16),
                            FinGrowButton(
                              text: '+ Add Document to Vault',
                              icon: const Icon(Icons.upload_file_rounded, size: 18),
                              onPressed: () => _showUploadModal(context),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),


                      Builder(
                        builder: (context) {
                          final fg = FinGrowPalette.of(context);
                          return GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 1.35,
                            children: [
                              _buildCategoryCard(
                                title: 'Insurance',
                                count: '$insuranceDocs file${insuranceDocs == 1 ? "" : "s"}',
                                badge: 'Renewal Alerts',
                                bgColor: fg.pastelMintBg,
                                borderColor: fg.pastelMintBorder,
                                icon: Icons.health_and_safety_outlined,
                                accentColor: fg.pastelMintText,
                                isSelected: _selectedCategory == 'insurance',
                                onTap: () => setState(() => _selectedCategory = _selectedCategory == 'insurance' ? null : 'insurance'),
                              ),
                              _buildCategoryCard(
                                title: 'Statements',
                                count: '$statementDocs file${statementDocs == 1 ? "" : "s"}',
                                badge: 'Bank & CAS',
                                bgColor: fg.pastelBlueBg,
                                borderColor: fg.pastelBlueBorder,
                                icon: Icons.account_balance_outlined,
                                accentColor: fg.pastelBlueText,
                                isSelected: _selectedCategory == 'statement',
                                onTap: () => setState(() => _selectedCategory = _selectedCategory == 'statement' ? null : 'statement'),
                              ),
                              _buildCategoryCard(
                                title: 'Investments',
                                count: '$investmentDocs file${investmentDocs == 1 ? "" : "s"}',
                                badge: 'Certificates & Tax',
                                bgColor: fg.pastelPeachBg,
                                borderColor: fg.pastelPeachBorder,
                                icon: Icons.receipt_long_outlined,
                                accentColor: fg.pastelPeachText,
                                isSelected: _selectedCategory == 'investment' || _selectedCategory == 'tax',
                                onTap: () => setState(() => _selectedCategory = _selectedCategory == 'investment' ? null : 'investment'),
                              ),
                              _buildCategoryCard(
                                title: 'Receipts',
                                count: '$receiptDocs file${receiptDocs == 1 ? "" : "s"}',
                                badge: 'Scanned & Bills',
                                bgColor: fg.pastelPurpleBg,
                                borderColor: fg.pastelPurpleBorder,
                                icon: Icons.receipt_outlined,
                                accentColor: fg.pastelPurpleText,
                                isSelected: _selectedCategory == 'receipt',
                                onTap: () => setState(() => _selectedCategory = _selectedCategory == 'receipt' ? null : 'receipt'),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),


                      Row(
                        children: [
                          _buildFilterChip('Recent', 'recent', themeState),
                          const SizedBox(width: 8),
                          _buildFilterChip('Updates', 'updates', themeState),
                          const SizedBox(width: 8),
                          _buildFilterChip(
                            expiringDocs.isNotEmpty ? 'Expiring (${expiringDocs.length})' : 'Expiring',
                            'expiring',
                            themeState,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      Text(
                        _selectedCategory == null
                            ? 'STORED DOCUMENTS (${filteredDocs.length})'
                            : '${_selectedCategory!.toUpperCase()} DOCUMENTS (${filteredDocs.length})',
                        style: FinGrowTypography.labelSmall.copyWith(
                          color: FinGrowColors.textSecondary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 10),

                      if (filteredDocs.isEmpty)
                        FinGrowCard(
                          padding: const EdgeInsets.all(28),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.folder_open_rounded,
                                  size: 36,
                                  color: FinGrowColors.textSecondary,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'No documents found',
                                  style: FinGrowTypography.headingSmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Store your policies, statements, investments, and scanned receipts in your encrypted vault (cached 7 days locally, 30 days in cloud).',
                                  style: FinGrowTypography.bodySmall,
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        for (final doc in filteredDocs)
                          _buildDocumentRow(
                            document: doc,
                            isPinned: _pinnedDocIds.contains(doc.id),
                            onPinToggle: () => _togglePin(doc.id),
                            onTap: () => _showDocument(doc),
                            onDelete: () => _deleteDocument(doc),
                            themeState: themeState,
                          ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String key, PortfolioThemeState themeState) {
    final isSelected = _activeFilter == key;
    return GestureDetector(
      onTap: () => setState(() => _activeFilter = key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? themeState.primaryAction : FgThemeScope.palette.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? themeState.primaryAction : FgThemeScope.palette.border,
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: themeState.primaryAction.withValues(alpha: 0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: FinGrowTypography.labelSmall.copyWith(
            color: isSelected ? Colors.white : FgThemeScope.palette.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard({
    required String title,
    required String count,
    required String badge,
    required Color bgColor,
    required Color borderColor,
    required IconData icon,
    required Color accentColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final fg = FinGrowPalette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? bgColor : fg.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? accentColor : fg.borderSubtle,
            width: isSelected ? 1.8 : 1,
          ),
          boxShadow: fg.cardShadow,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  child: Icon(icon, color: accentColor, size: 17),
                ),
                Text(
                  badge,
                  style: FinGrowTypography.caption.copyWith(
                    color: accentColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: FinGrowTypography.headingSmall.copyWith(fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  count,
                  style: FinGrowTypography.caption.copyWith(
                    color: FinGrowColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentRow({
    required Document document,
    required bool isPinned,
    required VoidCallback onPinToggle,
    required VoidCallback onTap,
    required VoidCallback onDelete,
    required PortfolioThemeState themeState,
  }) {
    final fg = FinGrowPalette.of(context);
    final isImage = document.mimeType.startsWith('image/');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: fg.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: fg.borderSubtle, width: 1),
          boxShadow: fg.cardShadow,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: fg.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isImage ? Icons.image_outlined : Icons.description_outlined,
                color: fg.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    document.title,
                    style: FinGrowTypography.labelLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: fg.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${document.category.toUpperCase()} · ${(document.fileSize / 1024).toStringAsFixed(0)} KB · Encrypted',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                size: 20,
                color: isPinned ? fg.primary : fg.textMuted,
              ),
              onPressed: onPinToggle,
              tooltip: isPinned ? 'Unpin document' : 'Pin offline',
            ),
            PopupMenuButton<String>(
              tooltip: 'Document actions',
              onSelected: (action) {
                if (action == 'preview') onTap();
                if (action == 'delete') onDelete();
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'preview', child: Text('View Document')),
                PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete', style: TextStyle(color: fg.danger)),
                ),
              ],
              icon: Icon(
                Icons.more_vert_rounded,
                color: fg.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDocument(Document document) async {
    if (!document.mimeType.startsWith('image/')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preview is available for saved images.')),
      );
      return;
    }
    try {
      final session = ref.read(vaultSessionProvider);
      Uint8List bytes;
      if (await File(document.encryptedFilePath).exists()) {
        bytes = await DocumentVaultService.decrypt(
          encryptedPath: document.encryptedFilePath,
          documentId: document.id,
          profileId: document.profileId,
          databaseKey: session.databaseKey!,
        );
      } else {

        final creds = await BackendSyncCredentials.read();
        if (creds == null) {
          throw StateError('Local file expired after 7 days. Sign in online to fetch from cloud.');
        }
        final remote = await FinGrowBackendClient.downloadProfileDocument(
          token: creds.accessToken,
          profileId: creds.profileId,
          docId: document.id,
        );
        Uint8List? downloaded;
        if (remote?['encryptedEnvelope'] is Map) {
          final decrypted = await FinGrowBackendClient.decryptEnvelope(
            envelope: Map<String, dynamic>.from(
              remote!['encryptedEnvelope'] as Map,
            ),
            syncKeyHex: creds.syncKey,
            profileId: creds.profileId,
          );
          final b64 = decrypted['fileData']?.toString() ?? '';
          if (b64.isNotEmpty) downloaded = Uint8List.fromList(base64Decode(b64));
        } else {
          final b64 = (remote?['base64Content'] ?? remote?['contentBase64'] ?? '').toString();
          if (b64.isNotEmpty) downloaded = Uint8List.fromList(base64Decode(b64));
        }
        if (downloaded == null || downloaded.isEmpty) {
          throw StateError('Document is no longer available on the backend.');
        }
        bytes = downloaded;
        await DocumentVaultService.encryptAndStore(
          clearBytes: bytes,
          documentId: document.id,
          profileId: document.profileId,
          databaseKey: session.databaseKey!,
        );
      }
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => Dialog(
          backgroundColor: FinGrowPalette.of(context).surface,
          insetPadding: const EdgeInsets.all(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        document.title,
                        style: FinGrowTypography.headingSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                Flexible(
                  child: Image.memory(
                    bytes,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Text('This image could not be previewed.'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not decrypt this document: $error')),
        );
      }
    }
  }

  Future<void> _deleteDocument(Document document) async {
    final action = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove document?'),
        content: Text(
          'Choose whether to free local space for “${document.title}” (keeps cloud copy) or delete it everywhere.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'local'),
            child: const Text('Free local space'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FinGrowColors.danger),
            onPressed: () => Navigator.pop(context, 'everywhere'),
            child: const Text('Delete everywhere'),
          ),
        ],
      ),
    );
    if (action == null || !mounted) return;
    try {
      if (action == 'local') {
        await DocumentVaultService.delete(document.encryptedFilePath);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Local file removed. Cloud copy kept.')),
          );
        }
        return;
      }
      final creds = await BackendSyncCredentials.read();
      if (creds != null) {
        await FinGrowBackendClient.deleteProfileDocument(
          token: creds.accessToken,
          profileId: creds.profileId,
          docId: document.id,
        );
      }
      if (document.encryptedFilePath.isNotEmpty) {
        await DocumentVaultService.delete(document.encryptedFilePath);
      }
      final db = ref.read(databaseProvider);
      await (db.delete(db.documents)..where((row) => row.id.equals(document.id)))
          .go();
      await VaultSyncService.recordTombstone(
        db,
        profileId: document.profileId,
        collectionName: 'documents',
        recordId: document.id,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('“${document.title}” removed from vault.'),
            backgroundColor: FinGrowColors.primaryNavy,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not delete document: $error')),
        );
      }
    }
  }
}

class AddDocumentSheet extends ConsumerStatefulWidget {
  const AddDocumentSheet({super.key, this.onSaved});

  final void Function(String docId)? onSaved;

  @override
  ConsumerState<AddDocumentSheet> createState() => _AddDocumentSheetState();
}

class _AddDocumentSheetState extends ConsumerState<AddDocumentSheet> {
  final _titleController = TextEditingController();
  final _imagePicker = ImagePicker();
  static const _documentPicker = MethodChannel('com.fingrow.app/notification_service');
  Uint8List? _selectedBytes;
  String? _selectedFileName;
  String? _selectedMimeType;
  String _selectedCategory = 'insurance';
  bool _isSaving = false;
  DateTime? _renewalAt;

  Future<void> _pickImage(ImageSource source) async {
    final allowed = await FeaturePermissionService.ensureConsent(
      context,
      FinGrowFeature.camera,
    );
    if (!allowed || !mounted) return;
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
        maxWidth: 2400,
      );
      if (image == null || !mounted) return;
      final bytes = await image.readAsBytes();
      if (bytes.length > 10 * 1024 * 1024) {
        throw StateError('Images must be smaller than 10 MB.');
      }
      setState(() {
        _selectedBytes = bytes;
        _selectedFileName = image.name;
        _selectedMimeType = p.extension(image.name).toLowerCase() == '.png'
            ? 'image/png'
            : 'image/jpeg';
        if (_titleController.text.trim().isEmpty) {
          _titleController.text = p.basenameWithoutExtension(image.name);
        }
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not select image: $error')),
        );
      }
    }
  }

  Future<void> _pickDocument() async {
    final allowed = await FeaturePermissionService.ensureConsent(
      context,
      FinGrowFeature.files,
    );
    if (!allowed || !mounted) return;
    try {
      final selected = await _documentPicker.invokeMapMethod<String, dynamic>('pickDocument');
      if (selected == null || !mounted) return;
      final rawBytes = selected['bytes'];
      if (rawBytes is! Uint8List || rawBytes.isEmpty) {
        throw StateError('The selected document is empty or could not be read.');
      }
      if (rawBytes.length > 10 * 1024 * 1024) {
        throw StateError('Documents must be smaller than 10 MB.');
      }
      final name = selected['name'] as String? ?? 'document';
      final mimeType = selected['mimeType'] as String? ?? 'application/octet-stream';
      if (mimeType != 'application/pdf' && !mimeType.startsWith('image/')) {
        throw StateError('Only PDF documents and images are supported.');
      }
      setState(() {
        _selectedBytes = rawBytes;
        _selectedFileName = name;
        _selectedMimeType = mimeType;
        if (_titleController.text.trim().isEmpty) {
          _titleController.text = p.basenameWithoutExtension(name);
        }
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not select document: $error')),
        );
      }
    }
  }

  Future<void> _selectRenewalDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _renewalAt ?? now.add(const Duration(days: 365)),
      firstDate: now,
      lastDate: DateTime(now.year + 20),
      helpText: 'Select policy/document renewal date',
    );
    if (picked != null) setState(() => _renewalAt = picked);
  }

  Future<void> _handleSave() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a document title')),
      );
      return;
    }
    if (_selectedBytes == null || _selectedMimeType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a file or capture a photo')),
      );
      return;
    }

    final session = ref.read(vaultSessionProvider);
    final profileId = ref.read(activeProfileIdProvider);
    final databaseKey = session.databaseKey;
    if (profileId == null || databaseKey == null) return;

    setState(() => _isSaving = true);
    try {
      final notices = ref.read(appNotificationsProvider.notifier);
      final notifier = ref.read(vaultSessionProvider.notifier);
      bool isCurrentVault() => notifier.isUnlocked && notifier.currentProfileId == profileId;
      final docId = await ref.read(ledgerServiceProvider).saveDocument(
            profileId: profileId,
            title: title,
            category: _selectedCategory,
            mimeType: _selectedMimeType!,
            data: _selectedBytes!,
            databaseKey: databaseKey,
            renewalAt: _renewalAt,
          );


      final bytes = _selectedBytes!;
      final fileName = _selectedFileName ?? title;
      final mime = _selectedMimeType!;
      Future<void>(() async {
        try {
          final creds = await BackendSyncCredentials.read();
          final res = await FinGrowBackendClient.analyzeDocument(
            token: creds?.accessToken,
            fileName: fileName,
            mimeType: mime,
            docKind: 'auto',
            bytes: bytes,
          );
          if (!isCurrentVault() || res['ok'] != true || res['safe'] != true) return;
          notices.postMoneyNotification(
            id: docId,
            title: 'AI finished reviewing your upload',
            subtitle: 'Pending your review: $title',
            routeTarget: '/documents?review=$docId',
            documentReview: {for (final key in ['accounts', 'transactions', 'holdings', 'investmentTransactions'])
                if (res[key] != null) key: res[key]},
          );
        } catch (_) {}
      });

      if (mounted) {
        widget.onSaved?.call(docId);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('“$title” saved and encrypted locally.'),
            backgroundColor: FinGrowColors.primaryNavy,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not encrypt & save document: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          FinGrowTextField(
            controller: _titleController,
            label: 'DOCUMENT TITLE',
            hintText: 'e.g. Health Insurance Policy 2026',
          ),
          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: const InputDecoration(labelText: 'CATEGORY'),
            items: const [
              DropdownMenuItem(value: 'insurance', child: Text('Insurance')),
              DropdownMenuItem(value: 'statement', child: Text('Statements (Bank / CAS)')),
              DropdownMenuItem(value: 'tax', child: Text('Investments & Tax')),
              DropdownMenuItem(value: 'receipts', child: Text('Receipts')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _selectedCategory = val);
            },
          ),
          const SizedBox(height: 14),

          OutlinedButton.icon(
            onPressed: _selectRenewalDate,
            icon: const Icon(Icons.event_outlined, size: 18),
            label: Text(
              _renewalAt == null
                  ? 'Set Expiry / Renewal Date (Optional)'
                  : 'Renews: ${MaterialLocalizations.of(context).formatMediumDate(_renewalAt!)}',
            ),
          ),
          const SizedBox(height: 16),

          Text('ATTACH FILE', style: FinGrowTypography.labelSmall),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Camera'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_outlined, size: 18),
                  label: const Text('Gallery'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDocument,
                  icon: const Icon(Icons.attach_file_rounded, size: 18),
                  label: const Text('Files'),
                ),
              ),
            ],
          ),

          if (_selectedFileName != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFBBF7D0)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF166534), size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selectedFileName!,
                      style: FinGrowTypography.caption.copyWith(color: const Color(0xFF166534)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),

          FinGrowButton(
            text: 'Encrypt and Save to Vault',
            isLoading: _isSaving,
            onPressed: _isSaving ? null : _handleSave,
          ),
        ],
      ),
    );
  }
}
