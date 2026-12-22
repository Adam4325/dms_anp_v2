part of 'PrCreateTab.dart';

typedef _PrRequest = Future<Map<String, dynamic>> Function(
    String method, Map<String, String> fields);

typedef _PrRow = Map<String, dynamic>;

Future<T?> _openPrModal<T>(BuildContext context, Widget page) =>
    Navigator.of(context).push<T>(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => page),
    );

List<_PrRow> _prRows(_PrRow data, String key) =>
    (data[key] as List).cast<_PrRow>();

String _prDetailError(Object? error) =>
    error is _PrError ? error.message : 'Tidak dapat terhubung ke server PR.';

class _PrLine {
  final String line;
  final String item;
  final String name;
  final String qty;
  final String unit;
  final String brand;
  final String status;
  final String type;
  final String access;
  final String size;
  final String truckType;
  final String genuine;
  final String stock;

  const _PrLine({
    required this.item,
    required this.name,
    required this.unit,
    required this.brand,
    required this.type,
    required this.access,
    required this.size,
    required this.truckType,
    required this.genuine,
    required this.stock,
    required this.line,
    required this.qty,
    required this.status,
  });

  factory _PrLine.fromJson(_PrRow row) => _PrLine(
        item: row['item'] as String,
        name: row['name'] as String,
        unit: row['unit'] as String,
        brand: row['brand'] as String? ?? '',
        type: row['type'] as String? ?? '',
        access: row['access'] as String? ?? '',
        size: row['size'] as String? ?? '',
        truckType: row['truck_type'] as String? ?? '',
        genuine: row['genuine'] as String? ?? '',
        stock: row['stock'] as String? ?? '',
        line: row['line'] as String? ?? '',
        qty: row['qty'] as String? ?? '',
        status: row['status'] as String? ?? '',
      );

  _PrLine withQty(String quantity) => _PrLine(
        item: item,
        name: name,
        unit: unit,
        brand: brand,
        type: type,
        access: access,
        size: size,
        truckType: truckType,
        genuine: genuine,
        stock: stock,
        line: line,
        qty: quantity,
        status: status,
      );
}

AppBar _prListBar(String title) => AppBar(
      title: Text(title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      centerTitle: true,
      backgroundColor: _prPrimary,
      foregroundColor: Colors.white,
    );

Future<void> _openPrWeb(BuildContext context, _PrRow header) async {
  final type = header['type'] as String? ?? '';
  final page = switch (type) {
    'MATERIAL' => 'permintaan-detailmt_new.jsp',
    'BK' ||
    'CAPEX' ||
    'OPEX' ||
    'INVENTORY HR&GA' ||
    'INVESTASI' =>
      'permintaan-detailbk_new.jsp',
    _ => 'permintaan-detail_new.jsp',
  };
  final uri =
      Uri.parse(GlobalData.baseUrlOri).resolve('inventory/$page').replace(
    queryParameters: {
      'number': header['pbnbr'] as String,
      'date': header['date'] as String,
      'warehouse': header['warehouse'] as String,
      'typeee': type,
      'showClose': '1',
      'showLeft': '0',
    },
  );
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {
    // Report a browser launch failure through the same UI.
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Halaman web PR tidak bisa dibuka.')),
    );
  }
}

Widget _prTransactionActions(
  BuildContext context,
  _PrRow header,
  VoidCallback openItems,
) =>
    Wrap(
      spacing: 8,
      children: [
        _prButton('Transaction Detail', () => _openPrWeb(context, header),
            icon: Icons.open_in_new),
        _prButton('Detail Barang', openItems,
            icon: Icons.list_alt, color: _prAccent),
      ],
    );

class _PrSearch extends StatefulWidget {
  final String label;
  final ValueChanged<String> onSearch;

  const _PrSearch({required this.label, required this.onSearch});

  @override
  State<_PrSearch> createState() => _PrSearchState();
}

class _PrSearchState extends State<_PrSearch> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                cursorColor: _prPrimary,
                textInputAction: TextInputAction.search,
                onSubmitted: widget.onSearch,
                decoration: _prInput(widget.label, icon: Icons.search),
              ),
            ),
            const SizedBox(width: 8),
            _prButton('Cari', () {
              FocusScope.of(context).unfocus();
              widget.onSearch(_controller.text);
            }),
          ],
        ),
      );
}

class _PrResult<T> extends StatelessWidget {
  final Future<T> future;
  final VoidCallback retry;
  final Widget Function(T) builder;

  const _PrResult({
    required this.future,
    required this.retry,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: _prPrimary));
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_prDetailError(snapshot.error),
                        textAlign: TextAlign.center),
                    _prButton('Coba lagi', retry),
                  ],
                ),
              ),
            );
          }
          return builder(snapshot.data as T);
        },
      );
}

class _PrRequestsPage extends StatefulWidget {
  final _PrRequest request;

  const _PrRequestsPage({required this.request});

  @override
  State<_PrRequestsPage> createState() => _PrRequestsPageState();
}

class _PrRequestsPageState extends State<_PrRequestsPage> {
  late Future<List<_PrRow>> _results = _load('');
  String _query = '';

  Future<List<_PrRow>> _load(String query) async => _prRows(
      await widget.request('list-pr', {'search': query.trim()}), 'requests');

  void _search(String query) => setState(() {
        _query = query;
        _results = _load(query);
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: _prListBar('Detail List'),
        backgroundColor: _prBackground,
        body: SafeArea(
          child: Column(
            children: [
              _PrSearch(label: 'Cari nomor PR atau catatan', onSearch: _search),
              Expanded(
                child: _PrResult(
                  future: _results,
                  retry: () => _search(_query),
                  builder: (rows) => rows.isEmpty
                      ? _prEmpty('PR tidak ditemukan.')
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: rows.length,
                          itemBuilder: (context, index) {
                            final row = rows[index];
                            final number = row['pbnbr'] as String;
                            return _PrCard(
                              title: number,
                              status: row['status'] as String,
                              children: [
                                _prValue('Tanggal PR', row['date']),
                                _prValue('Gudang', row['warehouse']),
                                _prValue('Tipe PO', row['type']),
                                _prValue('Catatan', row['notes']),
                                _prTransactionActions(
                                  context,
                                  row,
                                  () async {
                                    await _openPrModal<void>(
                                      context,
                                      _PrItemsPage(
                                          request: widget.request,
                                          number: number),
                                    );
                                    if (mounted) _search(_query);
                                  },
                                ),
                              ],
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _PrItemsPage extends StatefulWidget {
  final _PrRequest request;
  final String? number;
  final String? company;
  final String? warehouse;
  final List<_PrLine> draft;
  final ValueChanged<List<_PrLine>>? onDraftChanged;

  const _PrItemsPage({
    required this.request,
    this.number,
    this.company,
    this.warehouse,
    this.draft = const [],
    this.onDraftChanged,
  });

  @override
  State<_PrItemsPage> createState() => _PrItemsPageState();
}

class _PrItemsPageState extends State<_PrItemsPage> {
  bool get _draft => widget.number == null;
  late List<_PrLine> _lines = List.of(widget.draft);
  late Future<_PrRow> _details = _load();
  bool _saving = false;

  Future<_PrRow> _load() =>
      widget.request('pr-detail', {'pbnbr': widget.number!});

  void _refresh() {
    final details = _load();
    setState(() {
      _details = details;
    });
  }

  Future<_PrLine?> _chooseItem() => _openPrModal<_PrLine>(
        context,
        _PrCatalogPage(
          request: widget.request,
          fields: _draft
              ? {'company': widget.company!, 'warehouse': widget.warehouse!}
              : {'pbnbr': widget.number!},
        ),
      );

  Future<void> _edit({int? draftIndex, _PrLine? existing}) async {
    final item = await showDialog<_PrLine>(
      context: context,
      builder: (_) => _PrLineDialog(initial: existing, chooseItem: _chooseItem),
    );
    if (!mounted || item == null) return;
    if (_draft) {
      setState(() {
        if (draftIndex == null) {
          _lines.add(item);
        } else {
          _lines[draftIndex] = item;
        }
        widget.onDraftChanged!(List.of(_lines));
      });
      return;
    }
    setState(() => _saving = true);
    try {
      await widget.request('save-pr-detail', {
        'pbnbr': widget.number!,
        'item': item.item,
        'qty': item.qty,
        if (existing != null) ...{
          'line': existing.line,
          'original_item': existing.item,
        },
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_prDetailError(error))),
        );
      }
    } finally {
      if (mounted) {
        final details = _load();
        setState(() {
          _saving = false;
          _details = details;
        });
      }
    }
  }

  Widget _body(List<_PrLine> lines,
          {required Widget header, required bool editable}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: header,
          ),
          if (editable)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: _prButton('Add Item', _saving ? null : () => _edit(),
                  icon: Icons.add),
            ),
          if (_saving) const LinearProgressIndicator(color: _prPrimary),
          Expanded(
            child: lines.isEmpty
                ? _prEmpty('Belum ada detail barang.')
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: lines.length,
                    itemBuilder: (context, i) {
                      final line = lines[i];
                      final canEdit = editable &&
                          !_saving &&
                          (_draft || line.status.toUpperCase() != 'CANCEL');
                      return _PrCard(
                        title: line.item,
                        status: line.status,
                        children: [
                          _prValue('Barang', line.name),
                          if (line.line.isNotEmpty)
                            _prValue('Baris', line.line),
                          _prValue('Qty', '${line.qty} ${line.unit}'.trim()),
                          if (line.brand.isNotEmpty)
                            _prValue('Merek', line.brand),
                          if (canEdit || _draft)
                            Wrap(
                              spacing: 8,
                              children: [
                                if (canEdit)
                                  _prButton(
                                      'Edit',
                                      () =>
                                          _edit(draftIndex: i, existing: line),
                                      icon: Icons.edit_outlined),
                                if (_draft)
                                  _prButton(
                                      'Hapus dari draft',
                                      () => setState(() {
                                            _lines.removeAt(i);
                                            widget.onDraftChanged!(
                                                List.of(_lines));
                                          }),
                                      color: _prAccent,
                                      icon: Icons.delete_outline),
                              ],
                            ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final hasWarehouse = widget.company != null && widget.warehouse != null;
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: _prListBar(_draft ? 'Detail List' : 'Detail Barang'),
        backgroundColor: _prBackground,
        body: SafeArea(
          child: _draft
              ? _body(
                  _lines,
                  header: _PrCard(
                    title: 'Draft PR',
                    children: [
                      if (hasWarehouse)
                        _prValue('Gudang', widget.warehouse)
                      else
                        const Text(
                            'Pilih perusahaan dan gudang pada form PR terlebih dahulu.'),
                    ],
                  ),
                  editable: hasWarehouse,
                )
              : _PrResult(
                  future: _details,
                  retry: _refresh,
                  builder: (result) {
                    final header = result['header'] as _PrRow;
                    return _body(
                      _prRows(result, 'items').map(_PrLine.fromJson).toList(),
                      header: _PrCard(
                        title: header['pbnbr'] as String,
                        status: header['status'] as String,
                        children: [
                          _prValue('Tanggal PR', header['date']),
                          _prValue('Gudang', header['warehouse']),
                          _prValue('Tipe PO', header['type']),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: _prButton(
                                'Buka di Web',
                                _saving
                                    ? null
                                    : () => _openPrWeb(context, header),
                                icon: Icons.open_in_new,
                                color: _prAccent),
                          ),
                        ],
                      ),
                      editable: result['editable'] == true,
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _PrCatalogPage extends StatefulWidget {
  final _PrRequest request;
  final Map<String, String> fields;

  const _PrCatalogPage({required this.request, required this.fields});

  @override
  State<_PrCatalogPage> createState() => _PrCatalogPageState();
}

class _PrCatalogPageState extends State<_PrCatalogPage> {
  String _query = '';
  late Future<List<_PrRow>> _items = _load('');

  Future<List<_PrRow>> _load(String query) async => _prRows(
      await widget.request('catalog-items', {
        ...widget.fields,
        'search': query.trim(),
      }),
      'items');

  void _search(String query) => setState(() {
        _query = query;
        _items = _load(query);
      });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: _prListBar('List Items Part'),
        backgroundColor: _prBackground,
        body: SafeArea(
          child: Column(
            children: [
              _PrSearch(label: 'Cari part', onSearch: _search),
              Expanded(
                child: _PrResult(
                  future: _items,
                  retry: () => _search(_query),
                  builder: (rows) => rows.isEmpty
                      ? _prEmpty('Barang tidak ditemukan.')
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemCount: rows.length,
                          itemBuilder: (context, index) {
                            final item = _PrLine.fromJson(rows[index]);
                            return _PrCard(
                              title: item.item,
                              children: [
                                _prValue('Barang', item.name),
                                _prValue('Satuan', item.unit),
                                if (item.brand.isNotEmpty)
                                  _prValue('Merek', item.brand),
                                if (item.size.isNotEmpty && item.size != '-')
                                  _prValue('Ukuran', item.size),
                                if (item.truckType.isNotEmpty &&
                                    item.truckType != '-')
                                  _prValue('Tipe truk', item.truckType),
                                if (item.genuine.isNotEmpty &&
                                    item.genuine != '-')
                                  _prValue('No. genuine', item.genuine),
                                if (item.type.isNotEmpty)
                                  _prValue('Tipe', item.type),
                                if (item.access.isNotEmpty)
                                  _prValue('Aksesori', item.access),
                                if (item.stock.isNotEmpty)
                                  _prValue('Stok', item.stock),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: _prButton('Pilih',
                                      () => Navigator.pop(context, item),
                                      icon: Icons.check_circle_outline),
                                ),
                              ],
                            );
                          },
                        ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _PrLineDialog extends StatefulWidget {
  final _PrLine? initial;
  final Future<_PrLine?> Function() chooseItem;

  const _PrLineDialog({this.initial, required this.chooseItem});

  @override
  State<_PrLineDialog> createState() => _PrLineDialogState();
}

class _PrLineDialogState extends State<_PrLineDialog> {
  final _form = GlobalKey<FormState>();
  late _PrLine? _item = widget.initial;
  late final _qty = TextEditingController(text: widget.initial?.qty ?? '');
  bool _itemRequired = false;

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  String get _quantity => _qty.text.trim().replaceAll(',', '.');

  void _save() {
    final valid = _form.currentState!.validate();
    setState(() => _itemRequired = _item == null);
    if (valid && _item != null) {
      Navigator.pop(context, _item!.withQty(_quantity));
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        backgroundColor: _prCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        scrollable: true,
        title: Text(widget.initial == null ? 'Add Item' : 'Edit Detail',
            style:
                const TextStyle(color: _prDark, fontWeight: FontWeight.w700)),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _prButton(
                'Select Part',
                () async {
                  final item = await widget.chooseItem();
                  if (mounted && item != null) {
                    setState(() {
                      _item = item;
                      _itemRequired = false;
                    });
                  }
                },
                icon: Icons.search,
              ),
              const SizedBox(height: 8),
              if (_itemRequired) const Text('Pilih part terlebih dahulu.'),
              if (_item case final item?) ...[
                _prValue('Item ID', item.item),
                _prValue('Part Name', item.name),
                _prValue('Merek', item.brand),
                _prValue('Tipe', item.type),
                _prValue('Aksesori', item.access),
                _prValue('Satuan', item.unit),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _qty,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                cursorColor: _prPrimary,
                decoration:
                    _prInput('Qty', suffix: _item?.unit, requiredField: true),
                validator: (_) =>
                    RegExp(r'^\d{1,12}(\.\d{1,3})?$').hasMatch(_quantity) &&
                            double.parse(_quantity) > 0
                        ? null
                        : 'Isi qty positif, maksimal 3 desimal.',
              ),
            ],
          ),
        ),
        actions: [
          _prButton('Batal', () => Navigator.pop(context), color: _prAccent),
          _prButton('Simpan', _save, icon: Icons.save_outlined),
        ],
      );
}
