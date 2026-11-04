import 'package:example/models/selphi_face_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fphi_sdkmobile_selphi_classic/fphi_sdkmobile_selphi_camera.dart';
import 'package:fphi_sdkmobile_selphi_classic/fphi_sdkmobile_selphi_compress_format.dart';
import 'package:fphi_sdkmobile_selphi_classic/fphi_sdkmobile_selphi_configuration.dart';
import 'package:fphi_sdkmobile_selphi_classic/fphi_sdkmobile_selphi_extraction_duration.dart';
import 'package:fphi_sdkmobile_selphi_classic/fphi_sdkmobile_selphi_liveness_mode.dart';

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
  ];

  static const List<_Choice<SelphiFaceExtractionDuration>> _extractionDurations = [
    _Choice(null, 'DEFAULT'),
    _Choice(SelphiFaceExtractionDuration.T_SHORT, 'SHORT'),
    _Choice(SelphiFaceExtractionDuration.T_MEDIUM, 'MEDIUM'),
    _Choice(SelphiFaceExtractionDuration.T_LONG, 'LONG'),
  ];

  static const List<_Choice<SelphiCamera>> _cameras = [
    _Choice(SelphiCamera.T_FRONT, 'Front'),
    _Choice(SelphiCamera.T_BACK, 'Back'),
  ];

  static const List<_Choice<SelphiCompressFormat>> _compressFormats = [
    _Choice(SelphiCompressFormat.T_JPEG, 'JPEG'),
    _Choice(SelphiCompressFormat.T_PNG, 'PNG'),
  ];

  late final TextEditingController _jpgQuality = TextEditingController(text: '${widget.config.jpgQuality}');
  late final TextEditingController _moveSuccessful = TextEditingController(text: _text(widget.config.moveSuccessfulAttempts));
  late final TextEditingController _moveFailed = TextEditingController(text: _text(widget.config.moveFailedAttempts));

  @override
  void dispose() {
    _jpgQuality.dispose();
    _moveSuccessful.dispose();
    _moveFailed.dispose();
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
              _dropdown<SelphiFaceExtractionDuration>(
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
              _dropdownRequired<SelphiCompressFormat>(
                label: 'CompressFormat',
                value: config.compressFormat,
                options: _compressFormats,
                onChanged: (value) => setState(() => config.compressFormat = value),
              ),
              _field(_jpgQuality, 'JPG Quality', null, (value) {
                final double? quality = _decimal(value);
                if (quality != null) config.jpgQuality = quality;
              }),
              _switchBool('EnableGenerateTemplateRaw', config.enableGenerateTemplateRaw, (value) {
                setState(() => config.enableGenerateTemplateRaw = value);
              }),
              _switch('QrMode', config.qrMode, (value) => setState(() => config.qrMode = value)),
              _switch('ShowTutorial', config.showTutorial, (value) => setState(() => config.showTutorial = value)),
              _switch('ShowPreviousTips', config.showPreviousTip, (value) => setState(() => config.showPreviousTip = value)),
              _switch('ShowResultAfterCapture', config.showResultAfterCapture, (value) {
                setState(() => config.showResultAfterCapture = value);
              }),
              _switch('ShowDiagnostic', config.showDiagnostic, (value) => setState(() => config.showDiagnostic = value)),
              _switch('VibrationEnabled', config.vibrationEnabled, (value) => setState(() => config.vibrationEnabled = value)),
              if (_isMoveLiveness) ...[
                _field(_moveSuccessful, 'MoveSuccessfulAttempts', null, (value) {
                  config.moveSuccessfulAttempts = _number(value);
                }, digits: true),
                _field(_moveFailed, 'MoveFailedAttempts', null, (value) {
                  config.moveFailedAttempts = _number(value);
                }, digits: true),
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
    config.compressFormat = standard.compressFormat;
    config.jpgQuality = standard.jpgQuality;
    config.enableGenerateTemplateRaw = standard.enableGenerateTemplateRaw;
    config.qrMode = standard.qrMode;
    config.showTutorial = standard.showTutorial;
    config.showPreviousTip = standard.showPreviousTip;
    config.showDiagnostic = null;
    config.showResultAfterCapture = null;
    config.vibrationEnabled = null;
    config.moveSuccessfulAttempts = null;
    config.moveFailedAttempts = null;
    config.videoFilename = null;
    config.params = null;

    _jpgQuality.text = '${standard.jpgQuality}';
    _moveSuccessful.clear();
    _moveFailed.clear();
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

  double? _decimal(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed);
  }
}
