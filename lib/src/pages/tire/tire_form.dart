part of 'tire_inspection.dart';

class _TireForm extends StatefulWidget {
  final String position, vehicle;
  final _Record? tire;
  final List<_Record> statuses, drafts;
  final Future<bool> Function() editPosition;

  const _TireForm({
    required this.position,
    required this.vehicle,
    required this.tire,
    required this.statuses,
    required this.drafts,
    required this.editPosition,
  });

  @override
  State<_TireForm> createState() => _TireFormState();
}

class _TireFormState extends State<_TireForm> {
  final _form = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _photos = <String, File>{};
  final _fields = {
    for (final key in [
      'in_depth',
      'mid1_depth',
      'mid2_depth',
      'out_dept',
      'tekanan_angin',
      'note'
    ])
      key: TextEditingController(),
  };
  static const _statusLabels = {
    'ETC': 'Alasan unit',
    'COND': 'Status ban',
    'DAMAGE': 'Kerusakan ban',
    'IMPACT': 'Masalah unit',
  };
  final _selected = <String, String>{};
  final _db = DatabaseHelper.instance;
  late final _drafts = List<_Record>.of(widget.drafts);
  bool _replace = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    for (final key in _statusLabels.keys) {
      final items = _options(key);
      _selected[key] = items.keys.firstOrNull ?? '';
    }
  }

  Map<String, String> _options(String key) => {
        for (final row in widget.statuses)
          if (row['status'] == key) _value(row['id']): _value(row['alias']),
      };

  @override
  void dispose() {
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _capture(String key) async {
    try {
      final image =
          await _picker.pickImage(source: ImageSource.camera, imageQuality: 50);
      if (mounted && image != null) {
        setState(() => _photos[key] = File(image.path));
      }
    } catch (_) {
      if (mounted) _message('Kamera tidak dapat dibuka.');
    }
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final serial = _value(widget.tire?['tyresn']);
    final pattern = _value(widget.tire?['pattern']);
    if (serial == '—' || pattern == '—') {
      _message('Nomor seri atau pola tapak belum tersedia.');
      return;
    }
    if (_drafts.any((item) =>
        _value(item['fitpost']).split('\n').first == widget.position)) {
      _message('Posisi ${widget.position} sudah ada di draf.');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final item = <String, dynamic>{
        'id_tire': serial,
        'vhcid': widget.vehicle,
        'serial_no': serial,
        'pattern': pattern,
        'fitpost': widget.position,
        for (final field in _fields.entries) field.key: field.value.text.trim(),
        'casing_yes': _replace ? 1 : 0,
        'casing_no': 0,
        'alasan_unit': _selected['ETC'],
        'status_unit': _selected['COND'],
        'kerusakan_ban': _selected['DAMAGE'],
        'masalah_unit': _selected['IMPACT'],
        for (final key in ['photo_ban', 'photo_tapak', 'photo_damage'])
          key: _photos[key] == null
              ? ''
              : base64Encode(await _photos[key]!.readAsBytes()),
      };
      await _db.insertItemLogs(item);
      if (mounted) Navigator.pop(context, 'saved');
    } catch (_) {
      if (mounted) _message('Draf gagal disimpan. Coba lagi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete([_Record? row]) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: HseTheme.cardColor,
        title: const Text('Hapus draf?'),
        content: Text(row == null
            ? 'Hapus semua draf inspeksi kendaraan ini?'
            : 'Hapus draf posisi ${_value(row['fitpost']).split('\n').first}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Batal')),
          ElevatedButton(
            style: HseTheme.btnStyle(HseTheme.lockRed),
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => _busy = true);
    try {
      if (row == null) {
        final db = await _db.database;
        await db.delete('tire_logs',
            where: 'vhcid = ?', whereArgs: [widget.vehicle]);
      } else {
        await _db.deleteItemLogs(row['id'] as int);
      }
      if (mounted) {
        setState(() {
          if (row == null) {
            _drafts.clear();
          } else {
            _drafts.remove(row);
          }
        });
      }
    } catch (_) {
      if (mounted) _message('Draf gagal dihapus.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _edit() async {
    setState(() => _busy = true);
    try {
      final success = await widget.editPosition();
      if (!mounted) return;
      if (success) {
        Navigator.pop(context, 'changed');
      } else {
        _message('Posisi ban gagal diperbarui.');
      }
    } catch (_) {
      if (mounted) _message('Posisi ban gagal diperbarui.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final installed = _value(widget.tire?['tyresn']) != '—';
    return PopScope(
      canPop: !_busy,
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: FractionallySizedBox(
          heightFactor: .96,
          child: AbsorbPointer(
            absorbing: _busy,
            child: Column(children: [
              _SheetTitle(
                  title: 'Inspeksi Ban ${widget.position}',
                  subtitle: widget.vehicle.split('/').first),
              if (_busy) const LinearProgressIndicator(),
              Expanded(
                  child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.all(14),
                  children: [
                    _section('Data ban', [
                      _DetailRow('Nomor seri', widget.tire?['tyresn']),
                      _DetailRow('Pola tapak', widget.tire?['pattern']),
                      if (!installed)
                        const Text('Belum ada ban pada posisi ini.'),
                      Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _edit,
                            icon: const Icon(Icons.swap_horiz),
                            label: const Text('Edit Posisi'),
                          )),
                    ]),
                    if (installed) ...[
                      _section('Kedalaman tapak dan tekanan', [
                        Row(children: [
                          Expanded(child: _field('in_depth', 'IN *')),
                          const SizedBox(width: 10),
                          Expanded(child: _field('mid1_depth', 'MID 1')),
                        ]),
                        Row(children: [
                          Expanded(child: _field('mid2_depth', 'MID 2')),
                          const SizedBox(width: 10),
                          Expanded(child: _field('out_dept', 'OUT *')),
                        ]),
                        _field('tekanan_angin', 'Tekanan angin *'),
                      ]),
                      _section('Kondisi ban', [
                        for (final option in _statusLabels.entries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: DropdownButtonFormField<String>(
                              initialValue:
                                  _selected[option.key]?.isEmpty == true
                                      ? null
                                      : _selected[option.key],
                              decoration:
                                  HseTheme.softDecoration(label: option.value),
                              isExpanded: true,
                              items: [
                                for (final item in _options(option.key).entries)
                                  DropdownMenuItem(
                                      value: item.key,
                                      child: Text(item.value,
                                          overflow: TextOverflow.ellipsis)),
                              ],
                              onChanged: (value) =>
                                  _selected[option.key] = value ?? '',
                            ),
                          ),
                        _field('note', 'Catatan'),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Ganti ban'),
                          activeColor: HseTheme.darkOrange,
                          value: _replace,
                          onChanged: (value) =>
                              setState(() => _replace = value ?? false),
                        ),
                      ]),
                      _section('Foto inspeksi', [
                        Row(children: [
                          _photo('photo_ban', 'Ban'),
                          _photo('photo_tapak', 'Tapak'),
                          _photo('photo_damage', 'Kerusakan'),
                        ]),
                      ]),
                    ],
                    _section('Draf inspeksi (${_drafts.length})', [
                      if (_drafts.isEmpty)
                        const Text('Belum ada draf untuk kendaraan ini.'),
                      for (final row in _drafts) _draftCard(row),
                      if (_drafts.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => _delete(),
                          icon: const Icon(Icons.delete_sweep_outlined),
                          label: const Text('Hapus semua draf'),
                          style: TextButton.styleFrom(
                              foregroundColor: HseTheme.lockRed),
                        ),
                    ]),
                  ],
                ),
              )),
              SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(14, 6, 14, 12),
                child: Row(children: [
                  TextButton(
                      onPressed: () => Navigator.pop(context, 'finish'),
                      child: const Text('Finish')),
                  const SizedBox(width: 8),
                  Expanded(
                      child: ElevatedButton.icon(
                    style: HseTheme.btnStyle(HseTheme.primaryOrange),
                    onPressed: installed && !_busy ? _save : null,
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text('Tambah ke Draf'),
                  )),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) => Container(
        decoration: HseTheme.softCardDecoration(),
        padding: const EdgeInsets.all(14),
        margin: const EdgeInsets.only(bottom: 14),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(title,
              style: const TextStyle(
                  color: Color(0xFF9A481F),
                  fontSize: 15,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...children,
        ]),
      );

  Widget _field(String key, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: _fields[key],
          decoration: HseTheme.softDecoration(label: label),
          keyboardType: key == 'note'
              ? TextInputType.multiline
              : const TextInputType.numberWithOptions(decimal: true),
          maxLines: key == 'note' ? 3 : 1,
          validator: (value) =>
              label.endsWith('*') && (value ?? '').trim().isEmpty
                  ? 'Wajib diisi'
                  : null,
        ),
      );

  Widget _photo(String key, String label) => Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _capture(key),
            child: Column(children: [
              Container(
                height: 64,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: HseTheme.lightOrange,
                    borderRadius: BorderRadius.circular(10)),
                clipBehavior: Clip.antiAlias,
                child: _photos[key] == null
                    ? const Icon(Icons.add_a_photo_outlined,
                        color: HseTheme.darkOrange)
                    : Image.file(_photos[key]!, fit: BoxFit.cover),
              ),
              const SizedBox(height: 4),
              Text(label, style: const TextStyle(fontSize: 12)),
            ]),
          ),
        ),
      );

  Widget _draftCard(_Record row) {
    final photos = ['photo_ban', 'photo_tapak', 'photo_damage']
        .where((key) => _value(row[key]) != '—')
        .length;
    return Container(
      padding: const EdgeInsets.all(10),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(children: [
        Row(children: [
          Expanded(
              child: Text(
                  '${_value(row['fitpost']).split('\n').first}  •  SN ${_value(row['serial_no'])}',
                  style: const TextStyle(fontWeight: FontWeight.bold))),
          IconButton(
              tooltip: 'Hapus draf',
              onPressed: () => _delete(row),
              icon: const Icon(Icons.delete_outline, color: HseTheme.lockRed)),
        ]),
        _DetailRow('Pola tapak', row['pattern']),
        _DetailRow('IN / MID 1',
            '${_value(row['in_depth'])} / ${_value(row['mid1_depth'])}'),
        _DetailRow('MID 2 / OUT',
            '${_value(row['mid2_depth'])} / ${_value(row['out_dept'])}'),
        _DetailRow('Tekanan', row['tekanan_angin']),
        _DetailRow(
            'Ganti ban', row['casing_yes'].toString() == '1' ? 'Ya' : 'Tidak'),
        _DetailRow('Foto', '$photos dari 3'),
        _DetailRow('Catatan', row['note']),
      ]),
    );
  }
}
