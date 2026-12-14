import 'dart:io';
import 'dart:convert';
import 'dart:async';

import 'package:smart_laundry_locker/core/media/media.dart';
import 'package:smart_laundry_locker/core/network/api_client.dart';
import 'package:smart_laundry_locker/core/theme/shadcn_theme.dart';
import 'package:smart_laundry_locker/core/services/app_event_bus.dart';
import 'package:smart_laundry_locker/features/notifications/infrastructure/services/realtime_notification_service.dart';
import 'package:smart_laundry_locker/features/locker/domain/utils/locker_layout_helper.dart';
import 'package:smart_laundry_locker/features/locker_ops/data/locker_ops_service.dart';
import 'package:smart_laundry_locker/features/locker_ops/presentation/widgets/locker_picker.dart';
import 'package:smart_laundry_locker/features/maintenance/infrastructure/data_sources/maintenance_remote_datasource.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/providers/maintenance_injection.dart';
import 'package:smart_laundry_locker/features/maintenance/presentation/providers/maintenance_provider.dart';
import 'package:smart_laundry_locker/shared/widgets/app_bar.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:smart_laundry_locker/shared/widgets/custom_input.dart';
import 'package:smart_laundry_locker/shared/widgets/custom_textarea.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:smart_laundry_locker/core/l10n/l10n.dart';
import 'package:smart_laundry_locker/features/onboarding/presentation/tour_anchor.dart';
import 'package:smart_laundry_locker/shared/widgets/optional_text.dart';

class CreateReportPage extends StatefulWidget {
  final String lockerId;
  final String cabinetId;
  final String? lockerName;
  final String? cabinetName;
  final String? locationName;
  final int? initialBoxId;
  final Map<String, dynamic>? initialLayout;
  final List<Map<String, dynamic>>? initialCells;
  final bool isEmbedded;
  final VoidCallback? onSuccess;
  final VoidCallback? onCancel;

  /// Báo cáo sự cố từ trong một đơn hàng cụ thể:
  /// Thông tin tủ và ô được khoá cố định theo đơn, không thể thay đổi.
  final bool isFromOrder;
  final int? orderId;
  final String? orderCode;
  final int? boxNumber;
  final String? boxLabel;
  final LockerOpsService? service;
  final MediaUploadService? mediaUploadService;

  const CreateReportPage({
    super.key,
    required this.lockerId,
    required this.cabinetId,
    this.lockerName,
    this.cabinetName,
    this.locationName,
    this.initialBoxId,
    this.initialLayout,
    this.initialCells,
    this.isEmbedded = false,
    this.onSuccess,
    this.onCancel,
    this.isFromOrder = false,
    this.orderId,
    this.orderCode,
    this.boxNumber,
    this.boxLabel,
    this.service,
    this.mediaUploadService,
  });

  @override
  State<CreateReportPage> createState() => _CreateReportPageState();
}

class _CreateReportPageState extends State<CreateReportPage> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<File> _capturedPhotos = [];
  final ImagePicker _picker = ImagePicker();
  MaintenanceProvider? _provider;
  late final LockerOpsService _service = widget.service ?? LockerOpsService();
  late final MediaUploadService _mediaUploadService =
      widget.mediaUploadService ?? MediaUploadService();

  /// Tủ chọn từ `GET /api/lockers` (id số). Không có tủ truyền vào thì khách
  /// phải tự chọn — không bao giờ mặc định một tủ nào.
  bool _isLoadingLockerOptions = true;
  String? _lockerOptionsError;
  List<Map<String, dynamic>> _lockers = [];
  int? _selectedLockerId;

  Map<String, dynamic>? _layout;
  List<Map<String, dynamic>> _boxes = [];
  int? _selectedBoxId;
  bool _isLoadingBoxes = false;
  bool _isPhysicalView = true;
  bool _isScreenIssueSelected = false;
  bool _isSubmitting = false;
  StreamSubscription<AppEvent>? _busSub;

  /// Tủ do nơi mở trang truyền vào. Nơi gọi cũ gửi `cabinetId` = tủ và
  /// `lockerId` = ô (mô hình cũ); nơi gọi mới gửi cả hai bằng id tủ — nên ưu tiên
  /// `cabinetId`.
  int? get _presetLockerId =>
      int.tryParse(widget.cabinetId) ?? int.tryParse(widget.lockerId);

  String? get _currentLockerId => _selectedLockerId?.toString();

  @override
  void initState() {
    super.initState();
    if (widget.initialBoxId != null) {
      _selectedBoxId = widget.initialBoxId;
    }
    if (widget.initialLayout != null) {
      _layout = LockerLayoutHelper.enrichLayout(widget.initialLayout!);
      _boxes = (_layout!['cells'] as List?)?.cast<Map<String, dynamic>>() ?? [];
    } else if (widget.initialCells != null) {
      _boxes = LockerLayoutHelper.enrichCells(widget.initialCells!);
    }

    if (widget.isFromOrder) {
      _selectedLockerId = _presetLockerId;
      final code = widget.orderCode ?? (widget.orderId != null ? '${widget.orderId}' : '');
      final bLabel = widget.boxLabel ?? (widget.boxNumber != null ? 'ô số ${widget.boxNumber}' : '');
      if (bLabel.isNotEmpty && code.isNotEmpty) {
        _titleController.text = 'Báo sự cố $bLabel - Đơn #$code';
      } else if (code.isNotEmpty) {
        _titleController.text = 'Báo sự cố đơn hàng #$code';
      } else if (bLabel.isNotEmpty) {
        _titleController.text = 'Báo sự cố $bLabel';
      }
      _isLoadingLockerOptions = false;
    } else {
      _provider = MaintenanceInjection.provideMaintenanceProvider(ApiClient());
      _selectedLockerId = _presetLockerId;
      _loadLockerAddressOptions();
    }

    // Lắng nghe sự kiện đồng bộ thời gian thực từ EventBus + STOMP lockerAvailability
    _busSub = AppEventBus.instance.events.listen((event) {
      if (!mounted) return;
      final currentId = _currentLockerId;
      if (currentId == null || currentId.isEmpty) return;
      if (event is LockerLayoutUpdatedEvent) {
        if (event.lockerId == null || event.lockerId == currentId) {
          _loadBoxesForLocker(currentId, silent: true);
        }
      } else if (event is OrderChangedEvent || event is RealtimeResyncEvent) {
        _loadBoxesForLocker(currentId, silent: true);
      }
    });
    _availabilitySub = RealtimeNotificationService.instance.lockerAvailability
        .listen((lockerId) {
      if (!mounted) return;
      final currentId = _currentLockerId;
      if (currentId != null && currentId == lockerId.toString()) {
        _loadBoxesForLocker(currentId, silent: true);
      }
    });
  }

  StreamSubscription<int>? _availabilitySub;

  @override
  void dispose() {
    _busSub?.cancel();
    _availabilitySub?.cancel();
    _titleController.dispose();
    _descriptionController.dispose();
    _provider?.dispose();
    super.dispose();
  }

  Future<void> _loadBoxesForLocker(
    String lockerId, {
    bool silent = false,
  }) async {
    final parsedId = int.tryParse(lockerId);
    if (parsedId == null) return;
    if (!silent) {
      setState(() => _isLoadingBoxes = true);
    }
    try {
      final data = await _service.layout(parsedId);
      if (!mounted || _selectedLockerId != parsedId) return;
      if (data['cells'] is List) {
        final enriched = LockerLayoutHelper.enrichLayout(data);
        setState(() {
          _layout = enriched;
          _boxes = (enriched['cells'] as List?)?.cast<Map<String, dynamic>>() ?? [];
          if (_selectedBoxId == null && widget.initialBoxId != null) {
            _selectedBoxId = widget.initialBoxId;
          }
        });
      }
    } catch (_) {
      // Không tải được sơ đồ ô: vẫn báo được sự cố cấp tủ (ô là tuỳ chọn).
    } finally {
      if (!silent && mounted) setState(() => _isLoadingBoxes = false);
    }
  }

  Future<void> _loadLockerAddressOptions() async {
    setState(() {
      _isLoadingLockerOptions = true;
      _lockerOptionsError = null;
    });
    try {
      final lockers = await _service.lockers();
      if (!mounted) return;
      final preset = _presetLockerId;
      setState(() {
        _lockers = lockers.where((l) => l['id'] is num).toList();
        // Tủ truyền vào không có trong danh sách (vd. đang bảo trì) vẫn giữ
        // nguyên lựa chọn — server sẽ kiểm tra.
        _selectedLockerId = preset ?? _selectedLockerId;
        _isLoadingLockerOptions = false;
        _lockerOptionsError = _lockers.isEmpty && preset == null
            ? context.l10n.crNoLockers
            : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingLockerOptions = false;
        _lockerOptionsError = _presetLockerId != null
            ? null
            : _friendlyErrorMessage(LockerOpsService.errorMessage(e));
      });
    }
    final current = _selectedLockerId;
    if (current != null && widget.initialLayout == null) {
      _loadBoxesForLocker('$current');
    }
  }

  void _selectLocker(Map<String, dynamic> locker) {
    final id = (locker['id'] as num?)?.toInt();
    if (id == null || id == _selectedLockerId) return;
    setState(() {
      _selectedLockerId = id;
      _selectedBoxId = null;
      _isScreenIssueSelected = false;
      _layout = null;
      _boxes = [];
    });
    _loadBoxesForLocker('$id');
  }

  /// Tên hiển thị của tủ đang chọn.
  String get _selectedLockerLabel {
    final id = _selectedLockerId;
    if (id == null) return '';
    for (final l in _lockers) {
      if ((l['id'] as num?)?.toInt() == id) {
        return '${l['name'] ?? l['code'] ?? context.l10n.lockerHash(id)}';
      }
    }
    return widget.cabinetName ?? widget.lockerName ?? context.l10n.lockerHash(id);
  }

  String _friendlyErrorMessage(String? rawError) {
    if (rawError == null || rawError.trim().isEmpty) {
      return context.l10n.errorGenericRetry;
    }

    var message = rawError.trim();

    try {
      if (message.startsWith('{') || message.startsWith('[')) {
        final decoded = jsonDecode(message);
        if (decoded is Map<String, dynamic>) {
          final apiMessage = decoded['message'];
          if (apiMessage is String && apiMessage.trim().isNotEmpty) {
            message = apiMessage.trim();
          }
        }
      }
    } catch (_) {}

    final normalized = message.toLowerCase();
    if (normalized.contains('network') ||
        normalized.contains('timeout') ||
        normalized.contains('socket')) {
      return context.l10n.crNetworkError;
    }
    if (normalized.contains('unauthorized') || normalized.contains('token')) {
      return context.l10n.crSessionExpired;
    }

    return message;
  }

  bool get _isSmartDialogReady {
    try {
      return FlutterSmartDialog.observer.navigator != null;
    } catch (_) {
      return false;
    }
  }

  void _safeShowLoading(String msg) {
    if (!_isSmartDialogReady) return;
    try {
      SmartDialog.showLoading<void>(msg: msg);
    } catch (_) {}
  }

  void _safeDismiss() {
    if (!_isSmartDialogReady) return;
    try {
      SmartDialog.dismiss<void>();
    } catch (_) {}
  }

  void _safeShowToast(String msg) {
    if (!_isSmartDialogReady) return;
    try {
      SmartDialog.showToast(msg);
    } catch (_) {}
  }

  Future<void> _submitReport() async {
    if (_isSubmitting) return;
    if (_titleController.text.trim().isEmpty) {
      _safeShowToast(context.l10n.crEnterTitle);
      return;
    }
    if (_descriptionController.text.trim().isEmpty) {
      _safeShowToast(context.l10n.crEnterDescription);
      return;
    }
    final lockerId = _selectedLockerId ?? _presetLockerId;
    if (lockerId == null && !widget.isFromOrder) {
      _safeShowToast(context.l10n.crChooseLocker);
      return;
    }
    if (!widget.isFromOrder && _capturedPhotos.isEmpty) {
      _safeShowToast(context.l10n.crAttachPhoto);
      return;
    }

    setState(() => _isSubmitting = true);
    _safeShowLoading(context.l10n.crSending);
    try {
      if (widget.isFromOrder && widget.orderId != null) {
        try {
          List<Map<String, dynamic>> attachments = const [];
          if (_capturedPhotos.isNotEmpty) {
            final uploads = await _mediaUploadService.uploadImages(
              _capturedPhotos
                  .take(_maxPhotos)
                  .map((p) => XFile(p.path))
                  .toList(growable: false),
              MediaPurpose.reportEvidence,
            );
            final capturedAt = DateTime.now();
            attachments = uploads
                .map((u) => u.toAttachmentJson(capturedAt: capturedAt))
                .toList();
          }

          final title = _titleController.text.trim();
          final desc = _descriptionController.text.trim();
          final reason = (title.isNotEmpty && title != desc) ? '$title\n$desc' : desc;

          await _service.reportOrderFault(
            widget.orderId!,
            reason.isNotEmpty ? reason : L10n.current.ordBoxFaultDefault,
            attachments: attachments.isNotEmpty ? attachments : null,
          );

          _safeDismiss();
          _safeShowToast(L10n.current.crSent);
          AppEventBus.instance.emit(ReportUpdatedEvent(reportId: '${widget.orderId}'));
          AppEventBus.instance.emit(OrderChangedEvent(orderId: '${widget.orderId}'));
          if (lockerId != null) {
            AppEventBus.instance.emit(LockerLayoutUpdatedEvent(
              lockerId: '$lockerId',
              boxId: _selectedBoxId?.toString(),
            ));
          }

          if (widget.onSuccess != null) {
            widget.onSuccess!();
          }
          if (!widget.isEmbedded && mounted) {
            Navigator.of(context).pop(true);
          }
          return;
        } catch (e) {
          _safeDismiss();
          final friendlyError = _friendlyErrorMessage(LockerOpsService.errorMessage(e));
          _safeShowToast(L10n.current.crSendFailed(friendlyError));
          return;
        }
      }

      final provider = _provider;
      if (provider == null) {
        _safeDismiss();
        return;
      }

      final result = await provider.createReport(
        lockerId: '$lockerId',
        cabinetId: '$lockerId',
        title: _titleController.text,
        description: _descriptionController.text,
        photos: _capturedPhotos,
        boxId: _selectedBoxId,
      );

      _safeDismiss();

      if (result != null) {
        _safeShowToast(L10n.current.crSent);
        AppEventBus.instance.emit(ReportUpdatedEvent(reportId: result.id.toString()));
        AppEventBus.instance.emit(LockerLayoutUpdatedEvent(
          lockerId: '$lockerId',
          boxId: _selectedBoxId?.toString(),
        ));
        if (widget.isEmbedded) {
          _titleController.clear();
          _descriptionController.clear();
          _capturedPhotos.clear();
          _selectedBoxId = null;
          _isScreenIssueSelected = false;
        }
        if (widget.onSuccess != null) {
          widget.onSuccess!();
        }
        if (!widget.isEmbedded && mounted) {
          Navigator.of(context).pop(true);
        }
      } else {
        final friendlyError = _friendlyErrorMessage(provider.error);
        _safeShowToast(L10n.current.crSendFailed(friendlyError));
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  /// Số ảnh tối đa khi tạo phiếu — admin cấu hình
  /// (`app.maintenance.report-photos-per-request-reporter`).
  int get _maxPhotos => MaintenanceRemoteDataSourceImpl.maxReportPhotos;

  int get _remainingPhotos => _maxPhotos - _capturedPhotos.length;

  /// Chụp ảnh bằng camera (1 ảnh)
  Future<void> _capturePhoto() async {
    if (_remainingPhotos <= 0) {
      SmartDialog.showToast(context.l10n.photoMax(_maxPhotos));
      return;
    }
    final image = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );
    if (image == null) return;
    setState(() {
      _capturedPhotos.add(File(image.path));
    });
  }

  /// Chọn nhiều ảnh cùng lúc từ thư viện
  Future<void> _pickMultiplePhotos() async {
    if (_remainingPhotos <= 0) {
      SmartDialog.showToast(context.l10n.photoMax(_maxPhotos));
      return;
    }
    final images = await _picker.pickMultiImage(
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
      limit: _remainingPhotos,
    );
    if (images.isEmpty) return;
    if (images.length > _remainingPhotos) {
      SmartDialog.showToast(
        L10n.current.crFirstPhotosOnly(_remainingPhotos, _maxPhotos),
      );
    }
    setState(() {
      _capturedPhotos.addAll(
        images.take(_remainingPhotos).map((x) => File(x.path)),
      );
    });
  }

  void _removePhoto(int index) {
    setState(() {
      _capturedPhotos.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isEmbedded ? const Color(0xFFF8FAFC) : const Color(0xFFF5F5F7),
      appBar: widget.isEmbedded
          ? null
          : CustomAppBar(
              title: context.l10n.crTitle,
              centerTitle: true,
              showBackButton: true,
            ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.isFromOrder && (widget.orderCode != null || widget.orderId != null)) ...[
              _buildOrderInfoBanner(),
              const SizedBox(height: 16),
            ],
            TourAnchor('my-report-create-title', child: _buildTextField(
              controller: _titleController,
              label: context.l10n.crTitleField,
              hint: context.l10n.crTitleHint,
            )),
            const SizedBox(height: 16),
            TourAnchor('my-report-create-description', child: _buildTextField(
              controller: _descriptionController,
              label: context.l10n.crDescriptionField,
              hint: context.l10n.crDescriptionHint,
              maxLines: 4,
              required: true,
            )),
            const SizedBox(height: 16),
            TourAnchor('my-report-create-locker', child: _buildLockerAddressDropdown()),
            const SizedBox(height: 16),
            TourAnchor('my-report-create-box', child: _buildBoxSelectionSection()),
            const SizedBox(height: 16),
            TourAnchor('my-report-create-photos', child: _buildPhotoSection()),
            const SizedBox(height: 40),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: TourAnchor('my-report-create-actions', child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    if (widget.onCancel != null) {
                      widget.onCancel!();
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.grey.shade400),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.isEmbedded ? context.l10n.crCancelOrList : context.l10n.crBack,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitReport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AISLShadcnTheme.navyPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    context.l10n.crSubmit,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          )),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int maxLines = 1,
    // Ghi "(Bắt buộc)" đỏ cạnh nhãn, giống mục ảnh hiện trường.
    bool required = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: required ? '$label ' : label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
            children: [
              if (required)
                TextSpan(
                  text: '(${context.l10n.techHomeRequiredBadge})',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFDC2626),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (maxLines > 1)
          CustomTextarea(
            controller: controller,
            placeholder: hint,
            maxLines: maxLines,
            minLines: maxLines,
            backgroundColor: Colors.white,
            borderColor: Colors.grey.shade300,
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.w500,
            ),
          )
        else
          CustomInput(
            controller: controller,
            placeholder: hint,
            backgroundColor: Colors.white,
            borderColor: Colors.grey.shade300,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
            cursorColor: Colors.black,
          ),
      ],
    );
  }

  Widget _buildOrderInfoBanner() {
    final code = widget.orderCode ?? (widget.orderId != null ? '${widget.orderId}' : '');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBBF7D0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFDCFCE7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(LucideIcons.receipt, size: 18, color: Color(0xFF16A34A)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.crOrderToReport,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF15803D),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '#$code',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF166534),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLockerAddressDropdown() {
    if (widget.isFromOrder) {
      final name = widget.cabinetName ?? widget.lockerName ?? _selectedLockerLabel;
      final address = widget.locationName;
      final displayLocker = name.isNotEmpty
          ? name
          : (widget.lockerId.isNotEmpty ? context.l10n.lockerHash(widget.lockerId) : context.l10n.crLockerOfOrder);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.crFaultyLocker,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFCBD5E1), width: 0.8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.lock, size: 11, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Text(
                      context.l10n.crFixedByOrder,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    LucideIcons.archive,
                    size: 20,
                    color: Colors.blue.shade700,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayLocker,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      if (address != null && address.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          address,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final presetOnly =
        _presetLockerId != null && _lockers.every((l) => l['id'] != _presetLockerId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.crFaultyLocker,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        if (_isLoadingLockerOptions)
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else if (_lockerOptionsError != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade300),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _lockerOptionsError!,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                  ),
                ),
                TextButton(
                  onPressed: _loadLockerAddressOptions,
                  child: Text(context.l10n.commonRetry),
                ),
              ],
            ),
          )
        else if (presetOnly)
          // Tủ do màn trước truyền vào nhưng không có trong danh sách tải được:
          // giữ đúng tủ đó, không cho đổi sang tủ khác.
          CustomInput(
            controller: TextEditingController(text: _selectedLockerLabel),
            enabled: false,
            backgroundColor: Colors.white,
            borderColor: Colors.grey.shade300,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
          )
        else
          LockerPickerField(
            lockers: _lockers,
            selectedId: _selectedLockerId,
            placeholder: context.l10n.crTapToChoose,
            onSelected: _selectLocker,
          ),
      ],
    );
  }

  Widget _buildBoxSelectionSection() {
    if (widget.isFromOrder) {
      final boxNum = widget.boxNumber;
      final label = widget.boxLabel ??
          (boxNum != null ? context.l10n.boxNumberLabel(boxNum) : (widget.initialBoxId != null ? context.l10n.boxHash(widget.initialBoxId!) : context.l10n.crBoxOfOrder));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.l10n.crChooseBox,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFCBD5E1), width: 0.8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.lock, size: 11, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Text(
                      context.l10n.crFixedByOrder,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    LucideIcons.box,
                    size: 20,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        context.l10n.crBoxInUseByOrder,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF059669),
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: context.l10n.crChooseBox,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  children: [
                    TextSpan(
                      text: context.l10n.crOptional,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kOptionalLabelColor,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Nút chuyển chế độ xem: Sơ đồ vật lý / Danh sách thẻ
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCBD5E1), width: 0.8),
                  ),
                  padding: const EdgeInsets.all(2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildViewModeButton(
                        icon: LucideIcons.layoutGrid,
                        label: context.l10n.crLayout,
                        isActive: _isPhysicalView,
                        onTap: () => setState(() => _isPhysicalView = true),
                      ),
                      _buildViewModeButton(
                        icon: LucideIcons.rows3,
                        label: context.l10n.crCards,
                        isActive: !_isPhysicalView,
                        onTap: () => setState(() => _isPhysicalView = false),
                      ),
                    ],
                  ),
                ),
                if (_selectedBoxId != null || _isScreenIssueSelected) ...[
                  const SizedBox(width: 6),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedBoxId = null;
                        _isScreenIssueSelected = false;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF2F2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFFECACA), width: 0.8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.close, size: 12, color: Color(0xFFDC2626)),
                          SizedBox(width: 2.5),
                          Text(
                            context.l10n.crDeselect,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (_isLoadingBoxes)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: const Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          )
        else if (_boxes.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(
              context.l10n.crNoBoxes,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          )
        else ...[
          // Thanh chú thích trực quan (Legend) đồng bộ 100% với Sơ đồ tủ vật lý
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 6,
              children: [
                _buildBoxLegendItem(
                  icon: LucideIcons.monitor,
                  label: context.l10n.lockerScreen7,
                  bg: const Color(0xFF0F172A),
                ),
                _buildBoxLegendItem(
                  icon: LucideIcons.box,
                  label: context.l10n.commonEmpty,
                  bg: const Color(0xFF00B4D8),
                ),
                _buildBoxLegendItem(
                  icon: LucideIcons.drone,
                  label: 'Drone',
                  bg: const Color(0xFF6366F1),
                ),
                _buildBoxLegendItem(
                  icon: LucideIcons.luggage,
                  label: context.l10n.cellTypeSuitcase,
                  bg: const Color(0xFF0284C7),
                ),
                _buildBoxLegendItem(
                  icon: Icons.circle,
                  label: context.l10n.commonInUseShort,
                  bg: const Color(0xFF64748B),
                ),
                _buildBoxLegendItem(
                  icon: Icons.circle,
                  label: context.l10n.commonBroken,
                  bg: const Color(0xFFDC2626),
                ),
                _buildBoxLegendItem(
                  icon: LucideIcons.doorOpen,
                  label: context.l10n.lockerDoorOpen,
                  bg: const Color(0xFFD97706),
                ),
              ],
            ),
          ),

          // Hiển thị Sơ đồ tủ vật lý hoặc Danh sách thẻ ô
          if (_isPhysicalView)
            _buildPhysicalDiagram(_boxes)
          else
            _buildCardListView(),

          // Card thông tin xác nhận khi khách hàng đã chọn ô hoặc màn hình
          if (_selectedBoxId != null) ...[
            const SizedBox(height: 10),
            Builder(
              builder: (_) {
                final match = _boxes.firstWhere(
                  (b) => (b['id'] as num?)?.toInt() == _selectedBoxId,
                  orElse: () => {},
                );
                final numVal = match['boxNumber'] ?? _selectedBoxId;
                final bIsDoorOpen = LockerLayoutHelper.isDoorOpen(match);
                final String typeLabel = LockerLayoutHelper.typeLabel(match);
                final String stLabel = LockerLayoutHelper.statusLabel(match);

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.check_circle_rounded,
                          size: 18, color: Color(0xFF059669)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.crSelectedBox(numVal, typeLabel, stLabel),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF065F46),
                              ),
                            ),
                            if (bIsDoorOpen) ...[
                              const SizedBox(height: 2),
                              Text(
                                context.l10n.crDoorOpenWarning,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedBoxId = null;
                            _isScreenIssueSelected = false;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFA7F3D0)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.close, size: 12, color: Color(0xFF065F46)),
                              SizedBox(width: 2.5),
                              Text(
                                context.l10n.crDeselect,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF065F46),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ] else if (_isScreenIssueSelected) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFBAE6FD)),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.monitor, size: 18, color: Color(0xFF0284C7)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.crSelectedKiosk,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0369A1),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          context.l10n.crKioskHint,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF0C4A6E),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _isScreenIssueSelected = false;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFFBAE6FD)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.close, size: 12, color: Color(0xFF0284C7)),
                          SizedBox(width: 2.5),
                          Text(
                            context.l10n.crDeselect,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF0284C7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildViewModeButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: isActive ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 12,
              color: isActive ? const Color(0xFF0F172A) : const Color(0xFF64748B),
            ),
            const SizedBox(width: 3.5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive ? const Color(0xFF0F172A) : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Sơ đồ tủ vật lý đồng bộ theo `rowIndex`/`colIndex`/`cellType` của backend
  /// giống `StoreLockersPage._CellGrid`: đặt màn hình kiosk ở ô trống đầu tiên
  /// của cột ngoài cùng bên trái, ô vali XL chiếm 2 hàng nếu ô bên dưới trống,
  /// và rơi về lưới 3 cột theo số ô nếu thiếu toạ độ hoặc trùng vị trí.
  Widget _buildPhysicalDiagram(List<Map<String, dynamic>> cells) {
    if (cells.isEmpty) return const SizedBox.shrink();

    final positioned = cells.every(
      (c) => c['rowIndex'] is num && c['colIndex'] is num,
    );

    var minRow = 1 << 30, maxRow = -1, minCol = 1 << 30, maxCol = -1;
    final grid = <int, Map<int, Map<String, dynamic>>>{};
    var hasCollision = false;

    if (positioned) {
      for (final c in cells) {
        final r = (c['rowIndex'] as num).toInt();
        final col = (c['colIndex'] as num).toInt();
        if (r < minRow) minRow = r;
        if (r > maxRow) maxRow = r;
        if (col < minCol) minCol = col;
        if (col > maxCol) maxCol = col;
        final colMap = grid.putIfAbsent(col, () => {});
        if (colMap.containsKey(r)) {
          hasCollision = true;
        }
        colMap[r] = c;
      }
    }

    const double baseCellHeight = 80.0;
    const double cellSpacing = 6.0;

    if (!positioned || hasCollision) {
      return _buildPhysicalFlowDiagram(
        cells,
        baseCellHeight: baseCellHeight,
        cellSpacing: cellSpacing,
      );
    }

    var screenPlaced = false;
    final columns = <Widget>[];
    for (var col = minCol; col <= maxCol; col++) {
      final colChildren = <Widget>[];
      var skip = 0;
      for (var row = minRow; row <= maxRow; row++) {
        if (skip > 0) {
          skip--;
          continue;
        }
        final cell = grid[col]?[row];
        if (cell == null) {
          final showScreen = !screenPlaced && col == minCol;
          if (showScreen) screenPlaced = true;
          colChildren.add(
            Padding(
              padding: const EdgeInsets.only(bottom: cellSpacing),
              child: SizedBox(
                height: baseCellHeight,
                child: showScreen
                    ? _buildPhysicalScreenTile()
                    : const SizedBox(),
              ),
            ),
          );
          continue;
        }
        // Ô vali XL chiếm 2 hàng nếu ô ngay dưới đang trống.
        final span = LockerLayoutHelper.isXl(cell) &&
                row < maxRow &&
                grid[col]?[row + 1] == null
            ? 2
            : 1;
        skip = span - 1;
        colChildren.add(
          Padding(
            padding: const EdgeInsets.only(bottom: cellSpacing),
            child: SizedBox(
              height: baseCellHeight * span + cellSpacing * (span - 1),
              child: _buildPhysicalCellTile(cell, isTall: span > 1),
            ),
          ),
        );
      }
      columns.add(
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: colChildren,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: columns,
          ),
          if (!screenPlaced)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: SizedBox(
                height: baseCellHeight,
                child: _buildPhysicalScreenTile(),
              ),
            ),
        ],
      ),
    );
  }

  /// Fallback khi dữ liệu tủ thiếu toạ độ hoặc có ô trùng vị trí:
  /// xếp theo số ô tăng dần (3 cột/hàng), kèm ô Màn hình Kiosk ở đầu.
  Widget _buildPhysicalFlowDiagram(
    List<Map<String, dynamic>> cells, {
    required double baseCellHeight,
    required double cellSpacing,
  }) {
    const perRow = 3;
    final items = <Widget>[
      _buildPhysicalScreenTile(),
      for (final c in cells) _buildPhysicalCellTile(c),
    ];
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += perRow) {
      final slice = items.skip(i).take(perRow).toList();
      rows.add(
        Row(
          children: [
            for (var j = 0; j < perRow; j++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Padding(
                    padding: EdgeInsets.only(bottom: cellSpacing),
                    child: SizedBox(
                      height: baseCellHeight,
                      child: j < slice.length ? slice[j] : null,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(children: rows),
    );
  }

  Widget _buildPhysicalScreenTile() {
    final isSel = _isScreenIssueSelected;

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_isScreenIssueSelected) {
            _isScreenIssueSelected = false;
          } else {
            _isScreenIssueSelected = true;
            _selectedBoxId = null;
            if (_titleController.text.trim().isEmpty) {
              _titleController.text = context.l10n.crKioskTitle;
            }
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
          ),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSel ? const Color(0xFF38BDF8) : const Color(0xFF334155),
            width: isSel ? 2.2 : 1.0,
          ),
          boxShadow: [
            if (isSel)
              BoxShadow(
                color: const Color(0xFF0284C7).withValues(alpha: 0.5),
                blurRadius: 8,
                spreadRadius: 1,
              ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 24,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(9)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(LucideIcons.monitor, size: 12, color: Color(0xFF38BDF8)),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          context.l10n.crKioskScreen,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 3.5, vertical: 0.5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0369A1).withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(
                            color: const Color(0xFF38BDF8).withValues(alpha: 0.4),
                            width: 0.6,
                          ),
                        ),
                        child: const Text(
                          '7"',
                          style: TextStyle(
                            color: Color(0xFFBAE6FD),
                            fontSize: 7.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Center(
                    child: Icon(
                      LucideIcons.tablet,
                      size: 18,
                      color: Color(0xFF67E8F9),
                    ),
                  ),
                  Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                    decoration: BoxDecoration(
                      color: isSel
                          ? const Color(0xFF0284C7).withValues(alpha: 0.6)
                          : const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      isSel ? context.l10n.rfSelected : context.l10n.crTapToReport,
                      style: TextStyle(
                        color: isSel ? Colors.white : const Color(0xFF94A3B8),
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            if (isSel)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: const BoxDecoration(
                    color: Color(0xFF38BDF8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 10, color: Colors.black87),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhysicalCellTile(Map<String, dynamic> c, {bool isTall = false}) {
    final cId = (c['id'] as num?)?.toInt();
    final isSel = cId != null && cId == _selectedBoxId;
    final boxNum = (c['boxNumber'] as num?)?.toInt() ?? 0;
    final isXl = LockerLayoutHelper.isXl(c);
    final isDrone = LockerLayoutHelper.isDrone(c);
    final isDoorOpen = LockerLayoutHelper.isDoorOpen(c);
    final bgGradient = LockerLayoutHelper.bgGradient(c);
    final icon = LockerLayoutHelper.cellIcon(c);
    final statusStr = LockerLayoutHelper.status(c);
    final statusLabel = LockerLayoutHelper.statusLabel(c);
    final typeLabel = isDrone
        ? 'Drone'
        : (isXl ? L10n.current.cellTypeSuitcase : L10n.current.cellTypeStandard);

    final bool isGreyedOut = statusStr == 'OCCUPIED' ||
        statusStr == 'IN_USE' ||
        (isDrone && statusStr == 'RESERVED');
    final Color textColor = isGreyedOut ? const Color(0xFF475569) : Colors.white;

    return GestureDetector(
      onTap: () {
        if (cId != null) {
          setState(() {
            _isScreenIssueSelected = false;
            _selectedBoxId = isSel ? null : cId;
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          gradient: bgGradient,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSel
                ? Colors.black87
                : (isDoorOpen
                    ? const Color(0xFFFBBF24)
                    : Colors.white.withValues(alpha: 0.35)),
            width: isSel ? 2.5 : (isDoorOpen ? 2.0 : 1.0),
          ),
          boxShadow: [
            if (isSel)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 8,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              )
            else if (isDoorOpen)
              BoxShadow(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.3),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          '#$boxNum',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: textColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(icon, size: 13, color: textColor.withValues(alpha: 0.9)),
                    ],
                  ),
                  if (isTall) ...[
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.luggage,
                            size: 28,
                            color: textColor.withValues(alpha: 0.85),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            context.l10n.crSuitcaseBayUpper,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: textColor.withValues(alpha: 0.85),
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        typeLabel,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: textColor.withValues(alpha: 0.85),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              statusLabel,
                              style: TextStyle(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                color: textColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isDoorOpen)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3.5,
                                vertical: 0.5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD97706),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: Text(
                                context.l10n.crOpen,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 7.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              right: 4,
              top: 0,
              bottom: 0,
              child: Center(
                child: Container(
                  width: 3,
                  height: isTall ? 32 : 18,
                  decoration: BoxDecoration(
                    color: textColor.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
              ),
            ),
            if (isSel)
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: const BoxDecoration(
                    color: Colors.black87,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 11, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardListView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double cardWidth = (constraints.maxWidth - 16) / 3;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _boxes.map((c) {
            return SizedBox(
              width: cardWidth,
              child: _buildVisualBoxCard(c),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildBoxLegendItem({
    required IconData icon,
    required String label,
    required Color bg,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(3),
          ),
          child: Icon(icon, size: 9, color: Colors.white),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            color: Color(0xFF334155),
          ),
        ),
      ],
    );
  }

  Widget _buildVisualBoxCard(Map<String, dynamic> c) {
    final cId = (c['id'] as num?)?.toInt();
    final isSel = cId != null && cId == _selectedBoxId;
    final boxNum = (c['boxNumber'] as num?)?.toInt() ?? 0;
    final isDoorOpen = LockerLayoutHelper.isDoorOpen(c);
    final bgGradient = LockerLayoutHelper.bgGradient(c);
    final boxIcon = LockerLayoutHelper.cellIcon(c);
    final typeNote = LockerLayoutHelper.typeLabel(c);
    final statusNote = LockerLayoutHelper.statusLabel(c);

    return GestureDetector(
      onTap: () {
        if (cId != null) {
          setState(() {
            _isScreenIssueSelected = false;
            _selectedBoxId = isSel ? null : cId;
          });
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
        decoration: BoxDecoration(
          gradient: bgGradient,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSel
                ? Colors.black87
                : (isDoorOpen ? const Color(0xFFFBBF24) : Colors.white.withValues(alpha: 0.35)),
            width: isSel ? 2.5 : (isDoorOpen ? 2.0 : 1.0),
          ),
          boxShadow: [
            if (isSel)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 8,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              )
            else
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    '#$boxNum',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isSel)
                  Container(
                    padding: const EdgeInsets.all(1.5),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      size: 10,
                      color: Color(0xFF0F172A),
                    ),
                  )
                else if (isDoorOpen)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 0.5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF08A),
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: const Color(0xFFEAB308), width: 0.6),
                    ),
                    child: Text(
                      context.l10n.crOpen,
                      style: TextStyle(
                        fontSize: 7.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF854D0E),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Center(
              child: Icon(
                boxIcon,
                color: Colors.white.withValues(alpha: 0.95),
                size: 20,
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$typeNote • $statusNote',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    final photoRequired = !widget.isFromOrder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: '${context.l10n.crPhotos} ',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  children: [
                    TextSpan(
                      text: photoRequired
                          ? '(${context.l10n.techHomeRequiredBadge})'
                          : context.l10n.crOptional,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: photoRequired
                            ? const Color(0xFFDC2626)
                            : kOptionalLabelColor,
                      ),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                context.l10n.crPhotoCount(_capturedPhotos.length),
                style: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFF2E7D32),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          context.l10n.crPhotosHint(_maxPhotos),
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        const SizedBox(height: 10),
        // Action buttons: Camera + Gallery
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _capturePhoto,
                icon: const Icon(Icons.camera_alt_rounded, size: 18),
                label: Text(context.l10n.epTakePhoto),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  foregroundColor: const Color(0xFF1A237E),
                  side: const BorderSide(color: Color(0xFF1A237E)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickMultiplePhotos,
                icon: const Icon(Icons.photo_library_rounded, size: 18),
                label: Text(context.l10n.crPickMany),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  foregroundColor: const Color(0xFF1A237E),
                  side: const BorderSide(color: Color(0xFF1A237E)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_capturedPhotos.isNotEmpty) ...[
          const SizedBox(height: 10),
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _capturedPhotos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      // Web không đọc được File: đường dẫn của image_picker là blob URL ⇒ Image.network.
                      child: kIsWeb
                          ? Image.network(
                              _capturedPhotos[index].path,
                              width: 110,
                              height: 110,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              _capturedPhotos[index],
                              width: 110,
                              height: 110,
                              fit: BoxFit.cover,
                            ),
                    ),
                    // Photo count badge
                    Positioned(
                      bottom: 4,
                      left: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          context.l10n.photoNumber(index + 1),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    // Remove button
                    Positioned(
                      top: 3,
                      right: 3,
                      child: InkWell(
                        onTap: () => _removePhoto(index),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
