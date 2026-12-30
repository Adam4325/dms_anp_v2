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
  final bool deletable;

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
    required this.deletable,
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
        deletable: row['deletable'] == '1',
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
        deletable: deletable,
      );
}

AppBar _prListBar(String title) => AppBar(
      title: Text(title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      centerTitle: true,
      backgroundColor: _prPrimary,
      foregroundColor: Colors.white,
    );

Widget _prTransactionAction(VoidCallback onPressed) => Align(
      alignment: Alignment.centerLeft,
      child: _prButton('Transaction Detail', onPressed,
          icon: Icons.receipt_long_outlined),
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
  final String Function(Object?) errorMessage;

  const _PrResult({
    required this.future,
    required this.retry,
    required this.builder,
    this.errorMessage = _prDetailError,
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
                    Text(errorMessage(snapshot.error),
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

  Future<List<_PrRow>> _load(String query) async {
    final result = await widget.request('list-pr', {'search': query.trim()});
    return _prRows(result, 'requests')
        .where(
            (row) => (row['status'] as String?)?.trim().toUpperCase() == 'OPEN')
        .toList();
  }

  void _search(String query) => setState(() {
        _query = query;
        _results = _load(query);
      });

  Future<void> _openSavedPr(String number) async {
    await _openPrModal<void>(
      context,
      _PrItemsPage(request: widget.request, number: number),
    );
    if (mounted) _search(_query);
  }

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
                      ? _prEmpty('Tidak ada PR berstatus OPEN.')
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
                                _prTransactionAction(
                                  () => _openSavedPr(number),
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
  final String number;

  const _PrItemsPage({
    required this.request,
    required this.number,
  });

  @override
  State<_PrItemsPage> createState() => _PrItemsPageState();
}

class _PrItemsPageState extends State<_PrItemsPage> {
  late Future<_PrRow> _details = _load();
  bool _saving = false;
  final _transactionScroll = ScrollController();
  _PrLine? _editingLine;
  int _formVersion = 0;

  @override
  void dispose() {
    _transactionScroll.dispose();
    super.dispose();
  }

  void _showTransactionForm([_PrLine? line]) {
    setState(() {
      _editingLine = line;
      _formVersion++;
    });
    if (_transactionScroll.hasClients) _transactionScroll.jumpTo(0);
  }

  Future<_PrRow> _load() =>
      widget.request('pr-detail', {'pbnbr': widget.number});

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
          fields: {'pbnbr': widget.number},
        ),
      );

  Future<void> _save(_PrLine item, _PrLine? existing) => _mutateDetail(
        'save-pr-detail',
        {
          'item': item.item,
          'qty': item.qty,
          if (existing != null) ...{
            'line': existing.line,
            'original_item': existing.item,
          },
        },
        resetForm: true,
      );

  Future<void> _delete(_PrLine line) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: _prCard,
        title: const Text('Hapus detail PR?'),
        content: Text(
            '${line.item} · ${line.name}\nDetail baris ${line.line} akan dihapus permanen.'),
        actions: [
          _prButton('Batal', () => Navigator.pop(dialogContext, false),
              color: _prAccent),
          _prButton('Hapus Permanen', () => Navigator.pop(dialogContext, true),
              icon: Icons.delete_outline,
              color: Theme.of(dialogContext).colorScheme.error),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _mutateDetail(
      'delete-pr-detail',
      {'line': line.line, 'item': line.item},
      resetForm:
          _editingLine?.line == line.line && _editingLine?.item == line.item,
    );
  }

  Future<void> _mutateDetail(String method, Map<String, String> fields,
      {required bool resetForm}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.request(method, {
        'pbnbr': widget.number,
        ...fields,
      });
      if (mounted && resetForm) _showTransactionForm();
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

  Widget _itemCard(_PrLine line, bool editable) {
    final canEdit =
        editable && !_saving && line.status.toUpperCase() != 'CANCEL';
    return _PrCard(
      title: line.item,
      status: line.status,
      children: [
        _prValue('Barang', line.name),
        if (line.line.isNotEmpty) _prValue('Baris', line.line),
        _prValue('Qty', '${line.qty} ${line.unit}'.trim()),
        if (line.brand.isNotEmpty) _prValue('Merek', line.brand),
        if (canEdit)
          Wrap(
            spacing: 8,
            children: [
              _prButton('Edit', () => _showTransactionForm(line),
                  icon: Icons.edit_outlined),
              if (line.deletable)
                _prButton('Delete', () => _delete(line),
                    icon: Icons.delete_outline,
                    color: Theme.of(context).colorScheme.error),
            ],
          ),
      ],
    );
  }

  Widget _transactionBody(List<_PrLine> lines, Widget header, bool editable) {
    final editingLine = _editingLine;
    return ListView(
      controller: _transactionScroll,
      padding: const EdgeInsets.all(12),
      children: [
        header,
        if (editable)
          _PrCard(
            title: editingLine == null ? 'Add Item' : 'Edit Detail',
            form: true,
            icon: editingLine == null ? Icons.add : Icons.edit_outlined,
            children: [
              _PrLineForm(
                key: ValueKey(_formVersion),
                initial: editingLine,
                chooseItem: _chooseItem,
                saving: _saving,
                onSave: (item) => _save(item, editingLine),
                onCancel: _showTransactionForm,
              ),
            ],
          )
        else
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text('Detail PR hanya bisa dilihat.'),
          ),
        if (_saving) const LinearProgressIndicator(color: _prPrimary),
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 6, 4, 10),
          child: Text('Detail Barang',
              style: TextStyle(fontWeight: FontWeight.w700, color: _prDark)),
        ),
        if (lines.isEmpty) _prEmpty('Belum ada detail barang.'),
        for (final line in lines) _itemCard(line, editable),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: _prListBar('Transaction Detail'),
        backgroundColor: _prBackground,
        body: SafeArea(
          child: _PrResult(
            future: _details,
            retry: _refresh,
            builder: (result) {
              final header = result['header'] as _PrRow;
              final lines =
                  _prRows(result, 'items').map(_PrLine.fromJson).toList();
              final editable = result['editable'] == true;
              final summary = _PrCard(
                title: header['pbnbr'] as String,
                status: header['status'] as String,
                children: [
                  _prValue('Tanggal PR', header['date']),
                  _prValue('Gudang', header['warehouse']),
                  _prValue('Tipe PO', header['type']),
                  _prValue('Catatan', header['notes']),
                ],
              );
              return _transactionBody(lines, summary, editable);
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

class _PrLineForm extends StatefulWidget {
  final _PrLine? initial;
  final Future<_PrLine?> Function() chooseItem;
  final ValueChanged<_PrLine> onSave;
  final VoidCallback onCancel;
  final bool saving;

  const _PrLineForm({
    super.key,
    this.initial,
    required this.chooseItem,
    required this.onSave,
    required this.onCancel,
    this.saving = false,
  });

  @override
  State<_PrLineForm> createState() => _PrLineFormState();
}

class _PrLineFormState extends State<_PrLineForm>
    with AutomaticKeepAliveClientMixin<_PrLineForm> {
  final _form = GlobalKey<FormState>();
  late _PrLine? _item = widget.initial;
  late final _qty = TextEditingController(text: widget.initial?.qty ?? '');
  bool _itemRequired = false;

  @override
  bool get wantKeepAlive => true;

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
      widget.onSave(_item!.withQty(_quantity));
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Form(
      key: _form,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _prButton(
            'Select Part',
            widget.saving
                ? null
                : () async {
                    FocusScope.of(context).unfocus();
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
            enabled: !widget.saving,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            cursorColor: _prPrimary,
            decoration:
                _prInput('Qty', suffix: _item?.unit, requiredField: true),
            validator: (_) =>
                RegExp(r'^\d{1,12}(\.\d{1,3})?$').hasMatch(_quantity) &&
                        double.parse(_quantity) > 0
                    ? null
                    : 'Isi qty positif, maksimal 3 desimal.',
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            children: [
              _prButton('Batal', widget.saving ? null : widget.onCancel,
                  color: _prAccent),
              _prButton('Simpan', widget.saving ? null : _save,
                  icon: Icons.save_outlined),
            ],
          ),
        ],
      ),
    );
  }
}
