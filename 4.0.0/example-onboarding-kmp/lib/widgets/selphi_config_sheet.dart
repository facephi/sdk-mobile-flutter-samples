import 'package:example/models/selphi_face_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fphi_sdkmobile_selphi/fphi_sdkmobile_selphi_camera.dart';
import 'package:fphi_sdkmobile_selphi/fphi_sdkmobile_selphi_camera_shape.dart';
import 'package:fphi_sdkmobile_selphi/fphi_sdkmobile_selphi_compress_format.dart';
import 'package:fphi_sdkmobile_selphi/fphi_sdkmobile_selphi_configuration.dart';
import 'package:fphi_sdkmobile_selphi/fphi_sdkmobile_selphi_extraction_duration.dart';
import 'package:fphi_sdkmobile_selphi/fphi_sdkmobile_selphi_extraction_progress_mode.dart';
import 'package:fphi_sdkmobile_selphi/fphi_sdkmobile_selphi_liveness_mode.dart';

Future<void> showSelphiConfigSheet(BuildContext context, SelphiFaceConfiguration config) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
    builder: (sheetContext) {
      final double height = MediaQuery.sizeOf(sheetContext).height * 0.88;
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: SizedBox(
          height: height,
          child: _SelphiConfigSheet(config: config),
        ),
      );
    },
  );
}

class _Choice<T> {
  const _Choice(this.value, this.label);

  final T? value;
  final String label;
}

class _SelphiConfigSheet extends StatefulWidget {
  const _SelphiConfigSheet({required this.config});

  final SelphiFaceConfiguration config;

  @override
  State<_SelphiConfigSheet> createState() => _SelphiConfigSheetState();
}

class _SelphiConfigSheetState extends State<_SelphiConfigSheet> {
  static const List<_Choice<SelphiFaceLivenessMode>> _livenessModes = [
    _Choice(null, 'DEFAULT'),
    _Choice(SelphiFaceLivenessMode.LM_PASSIVE, 'PASSIVE'),
    _Choice(SelphiFaceLivenessMode.LM_MOVE, 'MOVE'),
    _Choice(SelphiFaceLivenessMode.LM_NONE, 'NONE'),
    _Choice(SelphiFaceLivenessMode.LM_NONE_STABILIZED, 'NONE_STABILIZED'),
  ];

  static const List<_Choice<SelphiExtractionDuration>> _extractionDurations = [
    _Choice(null, 'DEFAULT'),
    _Choice(SelphiExtractionDuration.SHORT, 'SHORT'),
    _Choice(SelphiExtractionDuration.MEDIUM, 'MEDIUM'),
    _Choice(SelphiExtractionDuration.LONG, 'LONG'),
  ];

  static const List<_Choice<SelphiCamera>> _cameras = [
    _Choice(SelphiCamera.T_FRONT, 'Front'),
    _Choice(SelphiCamera.T_BACK, 'Back'),
  ];

  static const List<_Choice<SelphiCameraShape>> _cameraShapes = [
    _Choice(null, 'DEFAULT'),
    _Choice(SelphiCameraShape.T_CIRCULAR, 'Circular'),
    _Choice(SelphiCameraShape.T_SQUARE, 'Square'),
  ];

  static const List<_Choice<SelphiCompressFormat>> _compressFormats = [
    _Choice(null, 'DEFAULT'),
    _Choice(SelphiCompressFormat.T_JPEG, 'JPEG'),
    _Choice(SelphiCompressFormat.T_PNG, 'PNG'),
  ];

  static const List<_Choice<SelphiExtractionProgressMode>> _progressModes = [
    _Choice(null, 'DEFAULT'),
    _Choice(SelphiExtractionProgressMode.RESET_ON_ERROR, 'RESET_ON_ERROR'),
    _Choice(SelphiExtractionProgressMode.PAUSE_AND_RESUME_ON_ERROR, 'PAUSE_AND_RESUME_ON_ERROR'),
  ];

  late final TextEditingController _jpgQuality = TextEditingController(text: '${widget.config.jpgQuality}');
  late final TextEditingController _maxAttempts = TextEditingController(text: _text(widget.config.maxAttempts));
  late final TextEditingController _moveSuccessful = TextEditingController(text: _text(widget.config.moveSuccessfulAttempts));
  late final TextEditingController _moveFailed = TextEditingController(text: _text(widget.config.moveFailedAttempts));
  late final TextEditingController _bundleTimeout = TextEditingController(text: _text(widget.config.bundleTimeoutMs));
  late final TextEditingController _qrTimeout = TextEditingController(text: _text(widget.config.qrTimeout));

  @override
  void dispose() {
    _jpgQuality.dispose();
    _maxAttempts.dispose();
    _moveSuccessful.dispose();
    _moveFailed.dispose();
    _bundleTimeout.dispose();
    _qrTimeout.dispose();
    super.dispose();
  }

  bool get _isMoveLiveness => widget.config.livenessMode == SelphiFaceLivenessMode.LM_MOVE;

  @override
  Widget build(BuildContext context) {
    final SelphiFaceConfiguration config = widget.config;
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: scheme.outline.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(2)),
          ),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Text('Configuración Selphi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 2, 16, 8),
          child: Text(
            'Estos valores se usan al pulsar Selphi.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface.withValues(alpha: 0.62)),
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.paddingOf(context).bottom),
            children: [
              _dropdown<SelphiFaceLivenessMode>(
                label: 'LivenessMode',
                value: config.livenessMode,
                options: _livenessModes,
                onChanged: (value) => setState(() => config.livenessMode = value),
              ),
              _dropdown<SelphiExtractionDuration>(
                label: 'ExtractionDuration',
                value: config.extractionDuration,
                options: _extractionDurations,
                onChanged: (value) => setState(() => config.extractionDuration = value),
              ),
              _dropdownRequired<SelphiCamera>(
                label: 'CameraPreferred',
                value: config.cameraPreferred,
                options: _cameras,
                onChanged: (value) => setState(() => config.cameraPreferred = value),
              ),
              _dropdown<SelphiCameraShape>(
                label: 'CameraShape',
                value: config.cameraShape,
                options: _cameraShapes,
                onChanged: (value) => setState(() => config.cameraShape = value),
              ),
              _dropdown<SelphiCompressFormat>(
                label: 'CompressFormat',
                value: config.compressFormat,
                options: _compressFormats,
                onChanged: (value) => setState(() => config.compressFormat = value),
              ),
              _dropdown<SelphiExtractionProgressMode>(
                label: 'ProgressMode',
                value: config.progressMode,
                options: _progressModes,
                onChanged: (value) => setState(() => config.progressMode = value),
              ),
              _field(_jpgQuality, 'JPG Quality', null, (value) {
                final int? quality = _number(value);
                if (quality != null) config.jpgQuality = quality;
              }, digits: true),
              _switchBool('EnableGenerateTemplateRaw', config.enableGenerateTemplateRaw, (value) {
                setState(() => config.enableGenerateTemplateRaw = value);
              }),
              _switchBool('IadEnabled', config.iadEnabled, (value) {
                setState(() => config.iadEnabled = value);
              }),
              _switchBool('EnableQrReader', config.enableQrReader, (value) {
                setState(() => config.enableQrReader = value);
              }),
              _switch('ShowTutorial', config.showTutorial, (value) => setState(() => config.showTutorial = value)),
              _switch('ShowPreviousTips', config.showPreviousTip, (value) => setState(() => config.showPreviousTip = value)),
              _switch('ShowResultAfterCapture', config.showResultAfterCapture, (value) {
                setState(() => config.showResultAfterCapture = value);
              }),
              _switch('ShowDiagnostic', config.showDiagnostic, (value) => setState(() => config.showDiagnostic = value)),
              _switch('VibrationEnabled', config.vibrationEnabled, (value) => setState(() => config.vibrationEnabled = value)),
              if (config.enableQrReader) ...[
                _dropdownRequired<SelphiCamera>(
                  label: 'QrCameraPreferred',
                  value: config.qrCameraPreferred,
                  options: _cameras,
                  onChanged: (value) => setState(() => config.qrCameraPreferred = value),
                ),
                _switch('ShowQrTutorial', config.showQrTutorial, (value) => setState(() => config.showQrTutorial = value)),
                _switch('ShowQrDiagnostic', config.showQrDiagnostic, (value) => setState(() => config.showQrDiagnostic = value)),
                _switch('ShowQrPreviousTips', config.showQrPreviousTip, (value) => setState(() => config.showQrPreviousTip = value)),
                _field(_qrTimeout, 'QrTimeout', null, (value) => config.qrTimeout = _number(value), digits: true),
              ],
              if (_isMoveLiveness) ...[
                _field(_moveSuccessful, 'MoveSuccessfulAttempts', null, (value) {
                  config.moveSuccessfulAttempts = _number(value);
                }, digits: true),
                _field(_moveFailed, 'MoveFailedAttempts', null, (value) {
                  config.moveFailedAttempts = _number(value);
                }, digits: true),
                _field(_bundleTimeout, 'BundleTimeoutMs', null, (value) {
                  config.bundleTimeoutMs = _number(value);
                }, digits: true),
                _field(_maxAttempts, 'MaxAttempts', null, (value) => config.maxAttempts = _number(value), digits: true),
              ],
              const SizedBox(height: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _restore,
                child: const Text('Restaurar valores'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _restore() {
    final SelphiFaceConfiguration standard = SelphiFaceWidget().createStandardConfiguration();
    final SelphiFaceConfiguration config = widget.config;

    config.livenessMode = standard.livenessMode;
    config.extractionDuration = null;
    config.cameraPreferred = standard.cameraPreferred;
    config.qrCameraPreferred = standard.qrCameraPreferred;
    config.cameraShape = null;
    config.compressFormat = null;
    config.progressMode = null;
    config.jpgQuality = standard.jpgQuality;
    config.enableGenerateTemplateRaw = standard.enableGenerateTemplateRaw;
    config.iadEnabled = standard.iadEnabled;
    config.enableQrReader = standard.enableQrReader;
    config.showTutorial = standard.showTutorial;
    config.showPreviousTip = standard.showPreviousTip;
    config.showDiagnostic = null;
    config.showResultAfterCapture = null;
    config.vibrationEnabled = null;
    config.showQrTutorial = null;
    config.showQrDiagnostic = null;
    config.showQrPreviousTip = null;
    config.qrTimeout = null;
    config.moveSuccessfulAttempts = null;
    config.moveFailedAttempts = null;
    config.bundleTimeoutMs = null;
    config.maxAttempts = null;
    config.videoFilename = null;
    config.customBitRate = null;
    config.bitRate = null;
    config.params = null;
    config.parameters = null;
    config.payloadSize = null;
    config.qrCameraShape = null;

    _jpgQuality.text = '${standard.jpgQuality}';
    _maxAttempts.clear();
    _moveSuccessful.clear();
    _moveFailed.clear();
    _bundleTimeout.clear();
    _qrTimeout.clear();
    setState(() {});
  }

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<_Choice<T>> options,
    required ValueChanged<T?> onChanged,
  }) {
    final _Choice<T> selected = options.firstWhere((option) => identical(option.value, value));
    return _dropdownRow(
      label: label,
      child: DropdownButton<_Choice<T>>(
        value: selected,
        isExpanded: true,
        isDense: true,
        items: [
          for (final _Choice<T> option in options)
            DropdownMenuItem<_Choice<T>>(value: option, child: Text(option.label)),
        ],
        onChanged: (option) {
          if (option != null) onChanged(option.value);
        },
      ),
    );
  }

  Widget _dropdownRequired<T>({
    required String label,
    required T value,
    required List<_Choice<T>> options,
    required ValueChanged<T> onChanged,
  }) {
    final _Choice<T> selected = options.firstWhere((option) => identical(option.value, value));
    return _dropdownRow(
      label: label,
      child: DropdownButton<_Choice<T>>(
        value: selected,
        isExpanded: true,
        isDense: true,
        items: [
          for (final _Choice<T> option in options)
            if (option.value != null)
              DropdownMenuItem<_Choice<T>>(value: option, child: Text(option.label)),
        ],
        onChanged: (option) {
          if (option?.value != null) onChanged(option!.value as T);
        },
      ),
    );
  }

  Widget _dropdownRow({required String label, required Widget child}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: InputDecorator(
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              child: DropdownButtonHideUnderline(child: child),
            ),
          ),
        ],
      ),
    );
  }

  Widget _switch(String label, bool? value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: value ?? false,
      onChanged: onChanged,
    );
  }

  Widget _switchBool(String label, bool value, ValueChanged<bool> onChanged) {
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: value,
      onChanged: onChanged,
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    String? helper,
    ValueChanged<String> onChanged, {
    bool digits = false,
    int lines = 1,
  }) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: lines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.only(top: lines > 1 ? 12 : 0),
                  child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: TextField(
                  controller: controller,
                  textAlign: TextAlign.right,
                  keyboardType: digits ? TextInputType.number : TextInputType.text,
                  inputFormatters: digits ? [FilteringTextInputFormatter.digitsOnly] : null,
                  minLines: lines,
                  maxLines: lines,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
          if (helper != null && helper.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                helper,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface.withValues(alpha: 0.62)),
              ),
            ),
        ],
      ),
    );
  }

  String _text(int? value) => value?.toString() ?? '';

  int? _number(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed);
  }
}
