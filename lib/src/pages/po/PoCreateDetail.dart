part of '../pb/PrCreateTab.dart';

class _PoCreateDetail extends StatefulWidget {
  const _PoCreateDetail({required this.number, required this.request});

  final String number;
  final _PrRequest request;

  @override
  State<_PoCreateDetail> createState() => _PoCreateDetailState();
}

class _PoCreateDetailState extends State<_PoCreateDetail> {
  late Future<_PrRow> _detail = _request('detail');
  bool _busy = false;

  Future<_PrRow> _request(String method,
          [Map<String, String> fields = const {}]) =>
      widget.request(method, {'ponbr': widget.number, ...fields});

  void _reload() {
    final detail = _request('detail');
    setState(() {
      _detail = detail;
    });
  }

  Future<void> _form(List<_PrRow> units, [_PrRow? line]) async {
    setState(() => _busy = true);
    try {
      await _openPrModal<void>(
        context,
        _PoLineForm(request: _request, units: units, initial: line),
      );
      if (mounted) _reload();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(_PrRow line) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Hapus detail PO?'),
        content: Text('${line['item']} · ${line['name']}'),
        actions: [
          _prButton('Batal', () => Navigator.pop(dialog, false),
              color: Colors.grey.shade600),
          _prButton('Delete', () => Navigator.pop(dialog, true),
              color: _prDark),
        ],
      ),
    );
    if (confirmed != true || !mounted || _busy) return;
    setState(() => _busy = true);
    try {
      await _request('delete-line', {
        'line': line['line'] as String,
        'version': line['version'] as String,
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_poError(error))));
      }
    } finally {
      if (mounted) {
        _reload();
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !_busy,
        child: Scaffold(
          appBar: _prListBar('Transaction Detail'),
          backgroundColor: _prBackground,
          body: _PrResult(
            future: _detail,
            retry: _reload,
            errorMessage: _poError,
            builder: (data) {
              final header = data['header'] as _PrRow;
              final lines = _prRows(data, 'items');
              final units = _prRows(data, 'units');
              final editable = data['editable'] == true;
              return ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _PrCard(
                    title: widget.number,
                    status: header['status'] as String,
                    children: [
                      _prValue('Tanggal PO', header['date']),
                      _prValue('Vendor', header['vendor']),
                      _prValue('Gudang', header['warehouse']),
                      _prValue('Pembayaran', header['payment']),
                      _prValue('Notes', header['notes']),
                      if (editable)
                        _prButton('Add Item', _busy ? null : () => _form(units),
                            icon: Icons.add),
                    ],
                  ),
                  if (_busy) const LinearProgressIndicator(color: _prPrimary),
                  if (lines.isEmpty) _prEmpty('Belum ada detail barang.'),
                  for (final line in lines)
                    _PrCard(
                      title: line['name'] as String,
                      children: [
                        _prValue('Item ID', line['item']),
                        _prValue('PB Number', line['pb']),
                        _prValue('PB Line Number', line['pb_line']),
                        _prValue('Qty', '${line['qty']} ${line['unit']}'),
                        _prValue(
                            'Unit Cost', '${line['currency']} ${line['cost']}'),
                        _prValue('Extended Cost After Discount', line['net']),
                        if (editable && line['editable'] == '1')
                          Wrap(
                            spacing: 8,
                            children: [
                              _prButton('Edit',
                                  _busy ? null : () => _form(units, line),
                                  icon: Icons.edit_outlined),
                              _prButton(
                                  'Delete', _busy ? null : () => _delete(line),
                                  color: _prDark, icon: Icons.delete_outline),
                            ],
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
      );
}

class _PoLineForm extends StatefulWidget {
  const _PoLineForm({required this.request, required this.units, this.initial});

  final _PrRequest request;
  final List<_PrRow> units;
  final _PrRow? initial;

  @override
  State<_PoLineForm> createState() => _PoLineFormState();
}

class _PoLineFormState extends State<_PoLineForm> {
  final _form = GlobalKey<FormState>();
  late _PrRow? _item = widget.initial;
  late String? _unit = _item?['unit'] as String?;
  late String _currency = _item?['currency'] == 'USD' ? 'USD' : 'RP';
  late final _qty = _controller('qty', '');
  late final _cost = _controller('cost', '');
  late final _percent = _controller('percent', '0');
  late final _discount = _controller('discount', '0');
  bool _saving = false;
  bool _uncertain = false;
  String? _error;

  TextEditingController _controller(String key, String fallback) =>
      TextEditingController(text: widget.initial?[key] as String? ?? fallback);

  @override
  void dispose() {
    for (final controller in [_qty, _cost, _percent, _discount]) {
      controller.dispose();
    }
    super.dispose();
  }

  String _number(TextEditingController field) =>
      field.text.trim().replaceAll(',', '.');

  Future<void> _choose() async {
    final item = await _openPrModal<_PrRow>(
        context, _PoPartList(request: widget.request));
    if (!mounted || item == null) return;
    setState(() {
      _item = item;
      _unit = item['unit'] as String;
      _qty.text = item['qty'] as String;
      _error = null;
    });
  }

  void _showPrices(String item) {
    _openPrModal<void>(
      context,
      _PoPrices(request: widget.request, item: item),
    );
  }

  Future<void> _save() async {
    if (_saving || _uncertain) return;
    if (_item == null) {
      setState(() => _error = 'Pilih part terlebih dahulu.');
      return;
    }
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.request('save-line', {
        if (widget.initial != null) ...{
          'line': widget.initial!['line'] as String,
          'version': widget.initial!['version'] as String,
        },
        'pb': _item!['pb'] as String,
        'pb_line': _item!['pb_line'] as String,
        'unit': _unit!,
        'qty': _number(_qty),
        'cost': _number(_cost),
        'percent': _number(_percent).isEmpty ? '0' : _number(_percent),
        'discount': _number(_discount).isEmpty ? '0' : _number(_discount),
        'currency': _currency,
      });
      if (mounted) Navigator.pop(context);
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _uncertain = true;
          _error = 'Respons terputus. Kembali ke daftar dan periksa detail PO.';
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = _poError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _numeric(String label, TextEditingController controller,
          {bool positive = false,
          bool optional = false,
          bool percentage = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          enabled: !_saving,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: _prInput(label),
          onChanged: (_) => setState(() {}),
          validator: (_) {
            final text = _number(controller);
            if (optional && text.isEmpty) return null;
            final value = double.tryParse(text);
            if (!RegExp(r'^\d{1,12}(\.\d{1,4})?$').hasMatch(text) ||
                value == null ||
                (positive && value == 0) ||
                (percentage && value > 100)) {
              return 'Isi $label dengan angka yang valid.';
            }
            return null;
          },
        ),
      );

  @override
  Widget build(BuildContext context) {
    final gross = (double.tryParse(_number(_qty)) ?? 0) *
        (double.tryParse(_number(_cost)) ?? 0);
    final net = gross * (1 - (double.tryParse(_number(_percent)) ?? 0) / 100) -
        (double.tryParse(_number(_discount)) ?? 0);
    final units = [
      ...widget.units,
      if (_unit != null && !widget.units.any((row) => row['id'] == _unit))
        {'id': _unit, 'label': _unit},
    ];
    final item = _item;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: _prListBar(widget.initial == null ? 'Add Item' : 'Edit Detail'),
        backgroundColor: _prBackground,
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _PrCard(
                title: 'Detail Barang',
                form: true,
                children: [
                  _prButton('Select Part', _saving ? null : _choose,
                      icon: Icons.search),
                  if (item != null) ...[
                    _prValue('PB Number', item['pb']),
                    _prValue('PB Line Number', item['pb_line']),
                    _prValue('Item ID', item['item']),
                    _prValue('Part Name', item['name']),
                    _prValue('Merek', item['brand']),
                    _prValue('Tipe', item['type']),
                    _prValue('Aksesori', item['access']),
                  ],
                  const SizedBox(height: 12),
                  _numeric('Qty', _qty, positive: true),
                  _poSelect(
                      'Satuan',
                      _unit,
                      units,
                      _saving
                          ? null
                          : (value) => setState(() => _unit = value)),
                  _numeric('Unit Cost', _cost),
                  if (item != null)
                    _prButton(
                      'Cek Harga',
                      _saving
                          ? null
                          : () => _showPrices(item['item'] as String),
                      color: _prAccent,
                      icon: Icons.history,
                    ),
                  _poSelect(
                      'Currency',
                      _currency,
                      _poOptions(const ['RP', 'USD']),
                      _saving
                          ? null
                          : (value) => setState(() => _currency = value!)),
                  _prValue('Extended Cost', gross.toStringAsFixed(2)),
                  _numeric('Discount (%)', _percent,
                      optional: true, percentage: true),
                  _numeric('Discount (nominal)', _discount, optional: true),
                  _prValue(
                      'Extended Cost After Discount', net.toStringAsFixed(2)),
                ],
              ),
              if (_error case final message?) Text(message),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                children: [
                  _prButton('Batal',
                      _saving ? null : () => Navigator.pop(context),
                      color: Colors.grey.shade600),
                  _prButton(_saving ? 'Menyimpan…' : 'Simpan',
                      _saving || _uncertain ? null : _save,
                      icon: Icons.save_outlined),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PoPrices extends StatefulWidget {
  const _PoPrices({required this.request, required this.item});

  final _PrRequest request;
  final String item;

  @override
  State<_PoPrices> createState() => _PoPricesState();
}

class _PoPricesState extends State<_PoPrices> {
  late Future<List<_PrRow>> _prices = _load();

  Future<List<_PrRow>> _load() async => _prRows(
        await widget.request('price-history', {'item': widget.item}),
        'prices',
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: _prListBar('Cek Harga'),
        backgroundColor: _prBackground,
        body: _PrResult(
          future: _prices,
          retry: () {
            final prices = _load();
            setState(() {
              _prices = prices;
            });
          },
          errorMessage: _poError,
          builder: (rows) => rows.isEmpty
              ? _prEmpty('Belum ada riwayat harga.')
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: rows.length,
                  itemBuilder: (context, index) {
                    final row = rows[index];
                    return _PrCard(
                      title: row['ponbr'] as String,
                      children: [
                        _prValue('Tanggal', row['date']),
                        _prValue('Vendor', row['vendor']),
                        _prValue(
                            'Unit Cost', '${row['cost']} / ${row['unit']}'),
                      ],
                    );
                  },
                ),
        ),
      );
}

class _PoPartList extends StatefulWidget {
  const _PoPartList({required this.request});

  final _PrRequest request;

  @override
  State<_PoPartList> createState() => _PoPartListState();
}

class _PoPartListState extends State<_PoPartList> {
  String _query = '';
  late Future<List<_PrRow>> _items = _load('');

  Future<List<_PrRow>> _load(String query) async =>
      _prRows(await widget.request('parts', {'search': query}), 'items');

  void _search(String query) => setState(() {
        _query = query.trim();
        _items = _load(_query);
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: _prListBar('Select Part'),
        backgroundColor: _prBackground,
        body: Column(
          children: [
            _PrSearch(
                label: 'Cari nomor PB, kode, atau nama part',
                onSearch: _search),
            Expanded(
              child: _PrResult(
                future: _items,
                retry: () => _search(_query),
                errorMessage: _poError,
                builder: (rows) => rows.isEmpty
                    ? _prEmpty('Tidak ada part PR yang tersedia.')
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: rows.length,
                        itemBuilder: (context, index) {
                          final row = rows[index];
                          return _PrCard(
                            title: row['name'] as String,
                            children: [
                              _prValue('Item ID', row['item']),
                              _prValue(
                                  'PB', '${row['pb']} · ${row['pb_line']}'),
                              _prValue('Qty', '${row['qty']} ${row['unit']}'),
                              _prValue('Merek', row['brand']),
                              _prButton(
                                  'Pilih', () => Navigator.pop(context, row)),
                            ],
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      );
}
