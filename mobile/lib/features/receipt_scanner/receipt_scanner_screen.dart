import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../../core/database/database_providers.dart';
import '../../core/money/money.dart';
import '../../core/money/money_formatter.dart';
import '../../core/state/app_notifications_provider.dart';
import '../../core/state/feature_permission_service.dart';
import '../../core/state/vault_state.dart';
import '../../core/theme/palette.dart';
import '../../core/theme/typography.dart';
import '../../core/widgets/fg_bottom_sheet.dart';
import '../../core/widgets/fg_button.dart';
import '../../core/widgets/fg_card.dart';
import '../../core/widgets/fg_text_field.dart';


void showReceiptReviewSheet(
  BuildContext context, {
  required ReceiptSuggestionPayload payload,
  String? notificationId,
  VoidCallback? onSaved,
}) {
  showFinGrowBottomSheet(
    context: context,
    title: 'Review receipt',
    child: ReceiptDraftSheet(
      initialMerchant: payload.merchant,
      initialAmountMinor: payload.amountMinor,
      initialCategory: payload.category,
      initialDate: payload.occurredAt,
      imageFile: File(payload.imagePath),
      usedCloudAi: payload.usedCloudAi,
      notificationId: notificationId,
      onSaved: onSaved ?? () {},
    ),
  );
}

class ReceiptScannerScreen extends ConsumerStatefulWidget {
  const ReceiptScannerScreen({super.key});

  @override
  ConsumerState<ReceiptScannerScreen> createState() =>
      _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends ConsumerState<ReceiptScannerScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isReadingOcr = false;
  bool _queuedForAi = false;
  File? _selectedImage;
  ReceiptSuggestionPayload? _ocrDraft;

  Future<void> _processImage(String imagePath) async {
    final file = File(imagePath);
    setState(() {
      _selectedImage = file;
      _isReadingOcr = true;
      _queuedForAi = false;
      _ocrDraft = null;
    });

    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final textRecognizer = TextRecognizer(
        script: TextRecognitionScript.latin,
      );
      final RecognizedText recognizedText = await textRecognizer.processImage(
        inputImage,
      );
      await textRecognizer.close();

      final parsed = _parseReceiptText(recognizedText.text);
      final draft = ReceiptSuggestionPayload(
        merchant: parsed.merchant,
        amountMinor: parsed.amountMinor,
        category: parsed.category,
        imagePath: imagePath,
        occurredAt: parsed.occurredAt,
        usedCloudAi: false,
      );


      ref.read(appNotificationsProvider.notifier).processReceiptInBackground(
            imagePath: imagePath,
            ocrText: recognizedText.text,
            fallbackMerchant: parsed.merchant,
            fallbackAmountMinor: parsed.amountMinor,
            fallbackCategory: parsed.category,
            fallbackDate: parsed.occurredAt,
          );

      if (!mounted) return;
      setState(() {
        _isReadingOcr = false;
        _queuedForAi = true;
        _ocrDraft = draft;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isReadingOcr = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not read receipt: $e')),
        );
      }
    }
  }

  ({
    String merchant,
    int? amountMinor,
    String category,
    DateTime? occurredAt,
  })
  _parseReceiptText(String fullText) {
    final lines = fullText
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) {
      return (
        merchant: '',
        amountMinor: null,
        category: 'Food & Dining',
        occurredAt: null,
      );
    }

    String merchant = lines.first;
    for (int i = 0; i < lines.length && i < 4; i++) {
      final l = lines[i];
      final lower = l.toLowerCase();
      if (!l.contains(RegExp(r'\d{2}[/-]\d{2}')) &&
          !lower.contains('tax invoice') &&
          !lower.contains('gstin') &&
          !lower.contains('receipt') &&
          !RegExp(r'^\+?\d[\d\s-]{6,}$').hasMatch(l) &&
          l.length > 2) {
        merchant = l;
        break;
      }
    }

    final totalRegex = RegExp(
      r'(?:grand\s*total|net\s*payable|total\s*amount|amount\s*paid|total|net|paid|balance)\s*[:=\-]?\s*(?:rs\.?|inr|₹|\$|€|£)?\s*([\d,]+(?:\.\d{1,2})?)',
      caseSensitive: false,
    );
    final numberRegex = RegExp(
      r'(?:rs\.?|inr|₹|\$|€|£)?\s*([\d,]+\.\d{2})',
      caseSensitive: false,
    );

    int? extractedMinor;
    for (int i = lines.length - 1; i >= 0; i--) {
      final match = totalRegex.firstMatch(lines[i]);
      if (match != null) {
        final raw = match.group(1)?.replaceAll(',', '');
        final val = double.tryParse(raw ?? '');
        if (val != null && val > 0) {
          extractedMinor = (val * 100).round();
          break;
        }
      }
    }

    if (extractedMinor == null) {
      for (int i = lines.length - 1; i >= 0; i--) {
        final match = numberRegex.firstMatch(lines[i]);
        if (match != null) {
          final raw = match.group(1)?.replaceAll(',', '');
          final val = double.tryParse(raw ?? '');
          if (val != null && val > 0) {
            extractedMinor = (val * 100).round();
            break;
          }
        }
      }
    }

    DateTime? parsedDate;
    final dateMatch = RegExp(
      r'\b(\d{1,2})[/\-](\d{1,2})[/\-](20\d{2})\b',
    ).firstMatch(fullText);
    if (dateMatch != null) {
      final d = int.tryParse(dateMatch.group(1)!);
      final m = int.tryParse(dateMatch.group(2)!);
      final y = int.tryParse(dateMatch.group(3)!);
      if (d != null && m != null && y != null && m >= 1 && m <= 12 && d <= 31) {
        parsedDate = DateTime(y, m, d);
      }
    }

    final lowerAll = fullText.toLowerCase();
    String category = 'Other';
    if (RegExp(
      r'cafe|coffee|restaurant|dining|zomato|swiggy|bakery|pizza|burger|kitchen|hotel',
    ).hasMatch(lowerAll)) {
      category = 'Food & Dining';
    } else if (RegExp(
      r'mart|supermarket|grocery|groceries|blinkit|zepto|instamart|dmart|reliance\s*fresh',
    ).hasMatch(lowerAll)) {
      category = 'Groceries';
    } else if (RegExp(
      r'petrol|diesel|fuel|hpcl|iocl|bpcl|shell|indian\s*oil',
    ).hasMatch(lowerAll)) {
      category = 'Fuel';
    } else if (RegExp(
      r'pharmacy|medical|apollo|medplus|clinic|hospital|diagnostic',
    ).hasMatch(lowerAll)) {
      category = 'Medical';
    } else if (RegExp(
      r'amazon|flipkart|mall|store|fashion|apparel|electronics',
    ).hasMatch(lowerAll)) {
      category = 'Shopping';
    }

    return (
      merchant: merchant,
      amountMinor: extractedMinor,
      category: category,
      occurredAt: parsedDate,
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final allowed = await FeaturePermissionService.ensureConsent(
      context,
      FinGrowFeature.camera,
    );
    if (!allowed || !mounted) return;
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (photo != null) {
        await _processImage(photo.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Camera/Gallery error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    return Scaffold(
      backgroundColor: fg.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Receipt scanner'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/home');
            }
          },
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FinGrowCard(
                backgroundColor: fg.pastelBlueBg,
                borderColor: fg.pastelBlueBorder,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI RECEIPT SCANNER',
                      style: FinGrowTypography.labelSmall.copyWith(
                        color: fg.primary,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Scan now, review when AI finishes.',
                      style: FinGrowTypography.headingMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your receipt is analyzed in the background. You can browse other tabs and tap the notification when suggestions are ready.',
                      style: FinGrowTypography.bodySmall.copyWith(
                        color: fg.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Center(
                  child: _isReadingOcr
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(color: fg.primary),
                            const SizedBox(height: 16),
                            Text(
                              'Capturing receipt…',
                              style: FinGrowTypography.bodyMedium,
                            ),
                          ],
                        )
                      : FinGrowCard(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_selectedImage != null) ...[
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.file(
                                    _selectedImage!,
                                    height: 120,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ] else ...[
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: fg.primarySoft,
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  child: Icon(
                                    Icons.document_scanner_rounded,
                                    size: 32,
                                    color: fg.primary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                              ],
                              if (_queuedForAi) ...[
                                Text(
                                  'Analyzing in background',
                                  style: FinGrowTypography.headingMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'You can leave this screen now. A notification will appear as soon as FinGrow AI is ready for your review.',
                                  style: FinGrowTypography.bodySmall.copyWith(
                                    color: fg.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 18),
                                Row(
                                  children: [
                                    Expanded(
                                      child: FinGrowButton(
                                        text: 'Back to Home',
                                        onPressed: () {
                                          if (context.canPop()) {
                                            context.pop();
                                          } else {
                                            context.go('/home');
                                          }
                                        },
                                      ),
                                    ),
                                    if (_ocrDraft != null) ...[
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: FinGrowButton(
                                          text: 'Review Now',
                                          variant: FinGrowButtonVariant.secondary,
                                          onPressed: () => showReceiptReviewSheet(
                                            context,
                                            payload: _ocrDraft!,
                                            onSaved: () {
                                              if (mounted && context.canPop()) {
                                                context.pop();
                                              }
                                            },
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                const SizedBox(height: 10),
                                TextButton(
                                  onPressed: () => setState(() {
                                    _queuedForAi = false;
                                    _selectedImage = null;
                                    _ocrDraft = null;
                                  }),
                                  child: const Text('Scan another receipt'),
                                ),
                              ] else ...[
                                Text(
                                  'Scan a receipt',
                                  style: FinGrowTypography.headingMedium,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Take a photo or choose one from your gallery.',
                                  style: FinGrowTypography.bodySmall.copyWith(
                                    color: fg.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    Expanded(
                                      child: FinGrowButton(
                                        text: 'Camera',
                                        icon: const Icon(
                                          Icons.camera_alt_outlined,
                                          size: 18,
                                        ),
                                        onPressed: () =>
                                            _pickImage(ImageSource.camera),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: FinGrowButton(
                                        text: 'Gallery',
                                        variant: FinGrowButtonVariant.secondary,
                                        icon: const Icon(
                                          Icons.photo_library_outlined,
                                          size: 18,
                                        ),
                                        onPressed: () =>
                                            _pickImage(ImageSource.gallery),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReceiptDraftSheet extends ConsumerStatefulWidget {
  const ReceiptDraftSheet({
    super.key,
    required this.initialMerchant,
    required this.initialAmountMinor,
    required this.initialCategory,
    required this.imageFile,
    required this.onSaved,
    this.initialDate,
    this.usedCloudAi = false,
    this.notificationId,
  });

  final String initialMerchant;
  final int? initialAmountMinor;
  final String initialCategory;
  final DateTime? initialDate;
  final File imageFile;
  final bool usedCloudAi;
  final String? notificationId;
  final VoidCallback onSaved;

  @override
  ConsumerState<ReceiptDraftSheet> createState() => _ReceiptDraftSheetState();
}

class _ReceiptDraftSheetState extends ConsumerState<ReceiptDraftSheet> {
  late final TextEditingController _merchantController;
  late final TextEditingController _amountController;
  late String _selectedCategory;
  String? _selectedAccountId;
  bool _saveToDocumentVault = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _merchantController = TextEditingController(text: widget.initialMerchant);
    _amountController = TextEditingController(
      text: widget.initialAmountMinor == null
          ? ''
          : (widget.initialAmountMinor! / 100.0).toStringAsFixed(2),
    );
    _selectedCategory = widget.initialCategory;
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final double? major = double.tryParse(_amountController.text.trim());
    if (major == null || major <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    final int minor = (major * 100).round();
    final accounts = ref.read(accountsStreamProvider).value ?? [];
    if (accounts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create an account in Money first to record expenses.'),
        ),
      );
      return;
    }

    final targetAccountId = _selectedAccountId ?? accounts.first.id;
    final profileId =
        ref.read(activeProfileIdProvider) ?? accounts.first.profileId;
    final merchant = _merchantController.text.trim().isEmpty
        ? 'Receipt expense'
        : _merchantController.text.trim();

    setState(() => _isSaving = true);
    try {
      final ledger = ref.read(ledgerServiceProvider);
      await ledger.recordExpense(
        profileId: profileId,
        accountId: targetAccountId,
        amountMinor: minor,
        category: _selectedCategory,
        merchant: merchant,
        occurredAt: widget.initialDate,
        notes: widget.usedCloudAi
            ? 'Scanned receipt (FinGrow AI)'
            : 'Scanned receipt (on-device OCR)',
        source: 'receipt',
      );

      if (_saveToDocumentVault) {
        final dbKey = ref.read(vaultSessionProvider).databaseKey;
        if (dbKey != null && await widget.imageFile.exists()) {
          final bytes = await widget.imageFile.readAsBytes();
          final ext = p.extension(widget.imageFile.path).toLowerCase();
          await ledger.saveDocument(
            profileId: profileId,
            title: 'Receipt - $merchant',
            category: 'receipts',
            mimeType: ext == '.png' ? 'image/png' : 'image/jpeg',
            data: bytes,
            databaseKey: dbKey,
          );
        }
      }

      if (widget.notificationId != null) {
        ref.read(appNotificationsProvider.notifier).dismiss(widget.notificationId!);
      }

      if (mounted) {
        final fg = FinGrowPalette.of(context);
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Recorded: ${MoneyFormatter.format(Money(minor))} ($merchant)',
            ),
            backgroundColor: fg.primary,
          ),
        );
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fg = FinGrowPalette.of(context);
    final accounts = ref.watch(accountsStreamProvider).value ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.usedCloudAi)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, size: 15, color: fg.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Extracted with FinGrow AI',
                    style: FinGrowTypography.caption.copyWith(
                      color: fg.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          FinGrowTextField(
            controller: _merchantController,
            label: 'DETECTED MERCHANT',
          ),
          const SizedBox(height: 12),
          FinGrowTextField(
            controller: _amountController,
            label: 'DETECTED AMOUNT',
            hintText: 'Enter amount if not detected',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedCategory,
            decoration: InputDecoration(
              filled: true,
              fillColor: fg.surfaceAlt,
              labelText: 'CATEGORY',
            ),
            items: const [
              DropdownMenuItem(
                value: 'Food & Dining',
                child: Text('Food & Dining'),
              ),
              DropdownMenuItem(value: 'Groceries', child: Text('Groceries')),
              DropdownMenuItem(value: 'Shopping', child: Text('Shopping')),
              DropdownMenuItem(value: 'Fuel', child: Text('Fuel')),
              DropdownMenuItem(
                value: 'Medical',
                child: Text('Medical / Pharmacy'),
              ),
              DropdownMenuItem(value: 'Other', child: Text('Other')),
            ],
            onChanged: (val) {
              if (val != null) setState(() => _selectedCategory = val);
            },
          ),
          const SizedBox(height: 12),
          if (accounts.isNotEmpty)
            DropdownButtonFormField<String>(
              initialValue: _selectedAccountId ?? accounts.first.id,
              decoration: InputDecoration(
                filled: true,
                fillColor: fg.surfaceAlt,
                labelText: 'ACCOUNT PAID FROM',
              ),
              items: accounts
                  .map(
                    (acc) => DropdownMenuItem(
                      value: acc.id,
                      child: Text(acc.name),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedAccountId = val);
              },
            ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _saveToDocumentVault,
            onChanged: (val) =>
                setState(() => _saveToDocumentVault = val ?? true),
            title: Text(
              'Save encrypted receipt to Document Vault',
              style: FinGrowTypography.bodySmall.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 14),
          FinGrowButton(
            text: 'Confirm & Save Expense',
            isLoading: _isSaving,
            onPressed: _handleSave,
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
