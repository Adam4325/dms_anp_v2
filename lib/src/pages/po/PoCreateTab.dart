part of '../pb/PrCreateTab.dart';

class PoCreateTab extends StatefulWidget {
  const PoCreateTab({super.key});

  @override
  State<PoCreateTab> createState() => _PoCreateTabState();
}

class _PoCreateTabState extends State<PoCreateTab>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  final _client = http.Client();
  final _form = GlobalKey<FormState>();
  final _payment = TextEditingController();
  final _notes = TextEditingController();
  final _dateFormat = DateFormat('yyyy-MM-dd');
  late final _tabs = TabController(length: 2, vsync: this);
  late Future<_PrRow> _options = _request('options', {});
  Future<List<_PrRow>>? _results;
  DateTime _date = DateTime.now();
  String? _vendor;
  String? _warehouse;
  String _tax = '11';
  String _type = 'INVENTORY';
  String _search = '';
  String? _error;
  bool _saving = false;
  bool _uncertain = false;

  @override
  bool get wantKeepAlive => true;

  Future<_PrRow> _request(String method, Map<String, String> fields) =>
      _purchaseRequest(_client, 'po/create_po.jsp', 'PO', method, fields);

  @override
  void dispose() {
    _tabs.dispose();
    _payment.dispose();
    _notes.dispose();
    _client.close();
    super.dispose();
  }

  Future<List<_PrRow>> _list(String search) async =>
      _prRows(await _request('list', {'search': search}), 'requests');

  void _loadList(String search) {
    setState(() {
      _search = search;
      _results = _list(search);
    });
  }

  void _reset() {
    _form.currentState?.reset();
    _date = DateTime.now();
    _vendor = _warehouse = _error = null;
    _tax = '11';
    _type = 'INVENTORY';
    _payment.clear();
    _notes.clear();
    _uncertain = false;
  }

  void _showList() {
    _loadList(_search);
    _tabs.animateTo(1);
  }

  Future<void> _submit() async {
    if (_saving || _uncertain || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final data = await _request('create', {
        'vendor': _vendor!,
        'warehouse': _warehouse!,
        'date': _dateFormat.format(_date),
        'tax': _tax,
        'type': _type,
        'payment': _payment.text.trim(),
        'notes': _notes.text.trim(),
      });
      if (!mounted) return;
      setState(_reset);
      _showList();
      await _openDetail(data['ponbr'] as String);
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _uncertain = true;
          _error =
              'Respons terputus. Periksa Detail List sebelum membuat PO baru.';
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = _poError(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openDetail(String number) => _openPrModal<void>(
        context,
        _PoCreateDetail(number: number, request: _request),
      );

  Future<void> _pickVendor(List<_PrRow> vendors) async {
    final vendor = await _openPrModal<_PrRow>(
      context,
      _PoPickOption(title: 'Pilih Vendor', options: vendors),
    );
    if (mounted && vendor != null) {
      setState(() => _vendor = vendor['id'] as String);
    }
  }

  Widget _header(_PrRow options) {
    final vendors = _prRows(options, 'vendors');
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                _prButton(
                    'Batal',
                    _saving
                        ? null
                        : () {
                            setState(_reset);
                            _showList();
                          },
                    color: Colors.grey.shade600),
                _prButton(_saving ? 'Menyimpan…' : 'Submit',
                    _saving || _uncertain ? null : _submit,
                    icon: Icons.save_outlined),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (_error case final message?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(message,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)),
                  ),
                _PrCard(
                  title: 'Purchase Order',
                  form: true,
                  children: [
                    _prValue('Nomor PO', 'Otomatis setelah Submit'),
                    _prValue('Lokasi', options['location']),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: _saving
                          ? null
                          : () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _date,
                                firstDate: DateTime(2000),
                                lastDate: DateTime(2100),
                              );
                              if (mounted && date != null)
                                setState(() => _date = date);
                            },
                      child: InputDecorator(
                        decoration: _prInput('Tanggal PO',
                            icon: Icons.calendar_today_outlined),
                        child: Text(_dateFormat.format(_date)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FormField<String>(
                      validator: (_) =>
                          _vendor == null ? 'Pilih vendor.' : null,
                      builder: (field) => InkWell(
                        onTap: _saving
                            ? null
                            : () async {
                                await _pickVendor(vendors);
                                if (field.mounted) field.didChange(_vendor);
                              },
                        child: InputDecorator(
                          decoration: _prInput('Vendor', icon: Icons.search)
                              .copyWith(errorText: field.errorText),
                          child: Text(
                            vendors
                                    .where((row) => row['id'] == _vendor)
                                    .firstOrNull?['label'] as String? ??
                                'Pilih Vendor',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _poSelect(
                        'Gudang tujuan',
                        _warehouse,
                        _prRows(options, 'warehouses'),
                        _saving
                            ? null
                            : (value) => setState(() => _warehouse = value)),
                    _poSelect(
                        'PPN',
                        _tax,
                        const [
                          {'id': '11', 'label': 'PPN 11%'},
                          {'id': '10', 'label': 'PPN 10%'},
                          {'id': '0', 'label': 'Tanpa PPN'},
                        ],
                        _saving
                            ? null
                            : (value) => setState(() => _tax = value!)),
                    _poSelect(
                        'Tipe PO',
                        _type,
                        _poOptions(const [
                          'INVENTORY',
                          'OPEX',
                          'CAPEX',
                          'INVESTASI',
                          'STOCK',
                          'BK',
                          'RND',
                          'MATERIAL',
                        ]),
                        _saving
                            ? null
                            : (value) => setState(() => _type = value!)),
                    TextFormField(
                      controller: _payment,
                      enabled: !_saving,
                      maxLength: 250,
                      decoration: _prInput('Pembayaran'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _notes,
                      enabled: !_saving,
                      maxLength: 250,
                      minLines: 2,
                      maxLines: 4,
                      decoration: _prInput('Notes'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailList() => Column(
        children: [
          _PrSearch(
              label: 'Cari nomor PO, gudang, atau vendor', onSearch: _loadList),
          Expanded(
            child: _PrResult(
              future: _results ??= _list(''),
              retry: () => _loadList(_search),
              errorMessage: _poError,
              builder: (rows) => rows.isEmpty
                  ? _prEmpty('Belum ada PO.')
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      itemCount: rows.length,
                      itemBuilder: (context, index) {
                        final row = rows[index];
                        final number = row['ponbr'] as String;
                        return _PrCard(
                          title: number,
                          status: row['status'] as String,
                          children: [
                            _prValue('Tanggal PO', row['date']),
                            _prValue('Vendor', row['vendor']),
                            _prValue('Gudang', row['warehouse']),
                            _prValue('Tipe PO', row['type']),
                            _prTransactionAction(() => _openDetail(number)),
                          ],
                        );
                      },
                    ),
            ),
          ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ColoredBox(
      color: _prBackground,
      child: Column(
        children: [
          TabBar(
            controller: _tabs,
            labelColor: _prDark,
            indicatorColor: _prDark,
            tabs: const [Tab(text: 'Add'), Tab(text: 'Detail List')],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _PrResult(
                  future: _options,
                  errorMessage: _poError,
                  retry: () {
                    final options = _request('options', {});
                    setState(() {
                      _options = options;
                    });
                  },
                  builder: _header,
                ),
                _detailList(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _poError(Object? error) =>
    error is _PrError ? error.message : 'Tidak dapat terhubung ke server PO.';

List<_PrRow> _poOptions(List<String> values) => [
      for (final value in values) {'id': value, 'label': value}
    ];

Widget _poSelect(String label, String? value, List<_PrRow> options,
        ValueChanged<String?>? onChanged) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: ValueKey((label, value)),
        initialValue: value,
        isExpanded: true,
        decoration: _prInput(label),
        items: [
          for (final option in options)
            DropdownMenuItem(
              value: option['id'] as String,
              child: Text(option['label'] as String,
                  overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: onChanged,
        validator: (selected) =>
            selected == null ? 'Pilih ${label.toLowerCase()}.' : null,
      ),
    );

class _PoPickOption extends StatefulWidget {
  const _PoPickOption({required this.title, required this.options});

  final String title;
  final List<_PrRow> options;

  @override
  State<_PoPickOption> createState() => _PoPickOptionState();
}

class _PoPickOptionState extends State<_PoPickOption> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final rows = widget.options
        .where((row) => (row['label'] as String).toLowerCase().contains(_query))
        .toList();
    return Scaffold(
      appBar: _prListBar(widget.title),
      backgroundColor: _prBackground,
      body: Column(
        children: [
          _PrSearch(
              label: 'Cari vendor',
              onSearch: (value) {
                setState(() => _query = value.trim().toLowerCase());
              }),
          Expanded(
            child: rows.isEmpty
                ? _prEmpty('Vendor tidak ditemukan.')
                : ListView.builder(
                    itemCount: rows.length,
                    itemBuilder: (context, index) => ListTile(
                      title: Text(rows[index]['label'] as String),
                      onTap: () => Navigator.pop(context, rows[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
