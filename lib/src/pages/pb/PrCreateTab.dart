import 'dart:async';
import 'dart:convert';

import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

part 'PrDetailList.dart';
part 'PrStyle.dart';

class PrCreateTab extends StatefulWidget {
  const PrCreateTab({super.key});

  @override
  State<PrCreateTab> createState() => _PrCreateTabState();
}

class _PrCreateTabState extends State<PrCreateTab>
    with AutomaticKeepAliveClientMixin<PrCreateTab> {
  static const fixedWarehouse = 'RR-05 KRG';
  final _form = GlobalKey<FormState>();
  final _notes = TextEditingController();
  final _notes2 = TextEditingController();
  final _client = http.Client();
  final _dateFormat = DateFormat('yyyy-MM-dd');
  List<_PrLine> _draftLines = [];

  Map<String, dynamic> _options = {};
  String? _company;
  String? _location;
  String? _type;
  String? _account;
  String? _division;
  String? _warehouse;
  _PrOption? _vehicle;
  DateTime? _date;
  String? _savedNumber;
  String? _error;
  bool _editing = false;
  bool _loading = false;
  bool _companyLoading = false;
  bool _saving = false;

  bool get _forcedWarehouse =>
      const {'OPEX', 'CAPEX', 'INVENTASI', 'INVENTORY HR&GA'}.contains(_type);

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _notes.dispose();
    _notes2.dispose();
    _client.close();
    super.dispose();
  }

  Future<Map<String, dynamic>> _request(
      String method, Map<String, String> fields) async {
    final prefs = await SharedPreferences.getInstance();
    final password = prefs.getString('password') ?? '';
    final response = await _client.post(
      Uri.parse('${GlobalData.baseUrl}api/pb/create_pr.jsp'),
      headers: {'Accept': 'application/json'},
      body: {
        'method': method,
        'username': prefs.getString('username') ?? '',
        if (password.isNotEmpty) 'password': password,
        if (password.isEmpty) 'imeiid': prefs.getString('androidID') ?? '',
        ...fields,
      },
    ).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) {
      throw _PrError('Server PR mengembalikan HTTP ${response.statusCode}.');
    }
    final result = jsonDecode(response.body) as Map<String, dynamic>;
    if (result['status_code'] != 200) {
      throw _PrError(result['message']?.toString() ?? 'Permintaan PR gagal.');
    }
    return result['data'] as Map<String, dynamic>;
  }

  List<_PrOption> _list(String key, {String? type}) {
    final rows = (_options[key] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .where((row) => type == null || row['type'] == type)
        .map(_PrOption.fromJson);
    return {for (final option in rows) option.id: option}.values.toList();
  }

  Future<void> _add() async {
    setState(() {
      _editing = true;
      _savedNumber = null;
      _options = {};
      _company = _location = _type = _account = _division = _warehouse = null;
      _date = null;
      _vehicle = null;
      _notes.clear();
      _notes2.clear();
      _draftLines = [];
    });
    await _loadOptions();
  }

  Future<void> _loadOptions() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final options = await _request('options', {});
      if (mounted) setState(() => _options = options);
    } catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _selectCompany(String? company) async {
    if (company == null) return;
    setState(() {
      _company = company;
      _location = _warehouse = null;
      _vehicle = null;
      _companyLoading = true;
      _error = null;
      _options.remove('locations');
      _options.remove('warehouses');
    });
    try {
      final options = await _request('company-options', {'company': company});
      if (mounted && _company == company) {
        setState(() => _options.addAll(options));
      }
    } catch (error) {
      if (mounted && _company == company) {
        setState(() => _error = _message(error));
      }
    } finally {
      if (mounted && _company == company) {
        setState(() => _companyLoading = false);
      }
    }
  }

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: _prDark),
        ),
        child: child!,
      ),
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  Future<void> _chooseVehicle() async {
    final company = _company;
    if (company == null) return;
    final vehicle = await showDialog<_PrOption>(
      context: context,
      builder: (_) => _PrVehicleDialog(
        search: (query) async {
          final data = await _request('vehicles', {
            'company': company,
            'search': query,
          });
          return (data['vehicles'] as List)
              .whereType<Map<String, dynamic>>()
              .map(_PrOption.fromJson)
              .toList();
        },
      ),
    );
    if (mounted && _company == company && vehicle != null) {
      setState(() => _vehicle = vehicle);
    }
  }

  String _message(Object error) =>
      error is _PrError ? error.message : 'Tidak dapat terhubung ke server PR.';

  void _openDetailList() {
    final company = _company;
    final warehouse = _forcedWarehouse ? fixedWarehouse : _warehouse;
    _openPrModal<void>(
      context,
      _editing
          ? _PrItemsPage(
              request: _request,
              warehouse: warehouse,
              company: company,
              draft: _draftLines,
              onDraftChanged: (lines) {
                if (mounted) setState(() => _draftLines = lines);
              },
            )
          : _PrRequestsPage(request: _request),
    );
  }

  void _openTransaction(String number) => _openPrModal<void>(
        context,
        _PrItemsPage(request: _request, number: number),
      );

  Future<void> _submit() async {
    if (_saving || !_form.currentState!.validate()) return;
    if (_date == null) {
      setState(() => _error = 'Pilih tanggal PR.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final data = await _request('create', {
        'company': _company!,
        'location': _location!,
        'date': _dateFormat.format(_date!),
        'type': _type!,
        'account': _account ?? '',
        'division': _division!,
        'warehouse': _forcedWarehouse ? fixedWarehouse : _warehouse!,
        'vehicle': _vehicle?.id ?? '',
        'notes': _notes.text.trim(),
        'notes2': _notes2.text.trim(),
        if (_draftLines.isNotEmpty)
          'details': jsonEncode([
            for (final line in _draftLines)
              {'item': line.item, 'qty': line.qty},
          ]),
      });
      if (!mounted) return;
      setState(() {
        _savedNumber = data['pbnbr'] as String;
        _editing = false;
      });
    } on TimeoutException {
      if (mounted) {
        setState(() {
          _error = 'Respons simpan terputus. Periksa apakah PR sudah dibuat '
              'sebelum menekan Submit lagi.';
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = _message(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _select(
    String label,
    String? value,
    List<_PrOption> options,
    ValueChanged<String?>? onChanged, {
    bool requiredField = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        key: ValueKey((label, value)),
        initialValue: value,
        isExpanded: true,
        decoration: _prInput(label, requiredField: requiredField),
        items: [
          for (final option in options)
            DropdownMenuItem(
              value: option.id,
              child: Text(option.label, overflow: TextOverflow.ellipsis),
            ),
        ],
        onChanged: _saving || options.isEmpty ? null : onChanged,
        validator: requiredField
            ? (selected) =>
                selected == null ? 'Pilih ${label.toLowerCase()}.' : null
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (!_editing) {
      return ColoredBox(
        color: _prBackground,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_savedNumber case final number?) ...[
              _PrCard(
                title: number,
                children: [
                  _prTransactionActions(
                    context,
                    {
                      'pbnbr': number,
                      'date': _dateFormat.format(_date!),
                      'warehouse':
                          _forcedWarehouse ? fixedWarehouse : _warehouse!,
                      'type': _type!,
                    },
                    () => _openTransaction(number),
                  ),
                ],
              ),
            ],
            _prButton('Add', _add, icon: Icons.add),
            const SizedBox(height: 8),
            _prButton('Detail List', _openDetailList,
                icon: Icons.list_alt, color: _prAccent),
          ],
        ),
      );
    }
    if (_loading) {
      return const ColoredBox(
        color: _prBackground,
        child: Center(child: CircularProgressIndicator(color: _prPrimary)),
      );
    }
    if (_options.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error ?? 'Data form PR belum tersedia.'),
            _prButton('Coba lagi', _loadOptions),
            _prButton('Batal', () => setState(() => _editing = false),
                color: _prAccent),
          ],
        ),
      );
    }

    final accountType =
        const {'OPEX', 'CAPEX', 'INVESTASI', 'INVENTORY'}.contains(_type)
            ? _type
            : 'INVENTORY HR&GA';
    return ColoredBox(
      color: _prBackground,
      child: Form(
        key: _form,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _PrCard(
                      title: 'Informasi PR',
                      form: true,
                      icon: Icons.receipt_long_outlined,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: _saving ? null : _chooseDate,
                            borderRadius: BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: _prInput('Tanggal PR',
                                  icon: Icons.calendar_today_outlined,
                                  requiredField: true),
                              child: Text(_date == null
                                  ? 'Pilih tanggal'
                                  : _dateFormat.format(_date!)),
                            ),
                          ),
                        ),
                        _select('Perusahaan', _company, _list('companies'),
                            _selectCompany),
                        _select('Lokasi', _location, _list('locations'),
                            (value) => setState(() => _location = value)),
                        if (_companyLoading) const LinearProgressIndicator(),
                        _select('Tipe PO', _type, _list('types'), (value) {
                          setState(() {
                            _type = value;
                            _account = null;
                            _warehouse = null;
                          });
                        }),
                        _select(
                            'Akun',
                            _account,
                            _type == null
                                ? []
                                : _list('accounts', type: accountType),
                            (value) => setState(() => _account = value),
                            requiredField: false),
                        _select('Divisi', _division, _list('divisions'),
                            (value) => setState(() => _division = value)),
                        if (_forcedWarehouse)
                          InputDecorator(
                            decoration: _prInput('Gudang tujuan',
                                icon: Icons.warehouse_outlined),
                            child: const Text(fixedWarehouse),
                          )
                        else
                          _select(
                              'Gudang tujuan',
                              _warehouse,
                              _list('warehouses'),
                              (value) => setState(() => _warehouse = value)),
                      ],
                    ),
                    _PrCard(
                      title: 'Kendaraan dan catatan',
                      icon: Icons.notes_outlined,
                      form: true,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: _saving || _company == null
                                    ? null
                                    : _chooseVehicle,
                                borderRadius: BorderRadius.circular(12),
                                child: InputDecorator(
                                  decoration:
                                      _prInput('Kendaraan', icon: Icons.search),
                                  child: Text(_vehicle?.label ?? 'Opsional'),
                                ),
                              ),
                            ),
                            if (_vehicle != null)
                              IconButton(
                                tooltip: 'Hapus kendaraan',
                                onPressed: _saving
                                    ? null
                                    : () => setState(() => _vehicle = null),
                                icon: const Icon(Icons.clear, color: _prDark),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _notes,
                          enabled: !_saving,
                          maxLength: 250,
                          maxLines: 2,
                          cursorColor: _prPrimary,
                          decoration: _prInput('Catatan 1', icon: Icons.notes),
                        ),
                        TextFormField(
                          controller: _notes2,
                          enabled: !_saving,
                          maxLength: 320,
                          maxLines: 2,
                          cursorColor: _prPrimary,
                          decoration: _prInput('Catatan 2', icon: Icons.notes),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                decoration: const BoxDecoration(
                  color: _prCard,
                  border: Border(top: BorderSide(color: _prBorder)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_error case final message?)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(message,
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.error)),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: _prButton(
                            _saving ? 'Menyimpan…' : 'Submit',
                            _saving || _companyLoading ? null : _submit,
                            icon: Icons.save_outlined,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _prButton(
                            _draftLines.isEmpty
                                ? 'Detail List'
                                : 'Detail List (${_draftLines.length})',
                            _saving ? null : _openDetailList,
                            color: _prAccent,
                          ),
                        ),
                      ],
                    ),
                    _prButton(
                      'Batal',
                      _saving || _companyLoading
                          ? null
                          : () => setState(() => _editing = false),
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrOption {
  final String id;
  final String label;

  const _PrOption(this.id, this.label);

  factory _PrOption.fromJson(Map<String, dynamic> json) =>
      _PrOption(json['id'] as String, json['label'] as String);
}

class _PrError implements Exception {
  final String message;

  const _PrError(this.message);
}

class _PrVehicleDialog extends StatefulWidget {
  final Future<List<_PrOption>> Function(String query) search;

  const _PrVehicleDialog({required this.search});

  @override
  State<_PrVehicleDialog> createState() => _PrVehicleDialogState();
}

class _PrVehicleDialogState extends State<_PrVehicleDialog> {
  late Future<List<_PrOption>> _results;

  @override
  void initState() {
    super.initState();
    _results = widget.search('');
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
      backgroundColor: _prCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Pilih Kendaraan',
          style: TextStyle(color: _prDark, fontWeight: FontWeight.w700)),
      content: SizedBox(
        width: 420,
        height: 300,
        child: Column(
          children: [
            _PrSearch(
              label: 'Nopol atau ID kendaraan',
              onSearch: (query) {
                setState(() {
                  _results = widget.search(query.trim());
                });
              },
            ),
            Expanded(
              child: FutureBuilder<List<_PrOption>>(
                future: _results,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                        child: CircularProgressIndicator(color: _prPrimary));
                  }
                  if (snapshot.hasError)
                    return const Center(child: Text('Gagal memuat kendaraan.'));
                  final vehicles = snapshot.data ?? const [];
                  if (vehicles.isEmpty)
                    return _prEmpty('Kendaraan tidak ditemukan.');
                  return ListView.builder(
                    itemCount: vehicles.length,
                    itemBuilder: (context, index) {
                      final vehicle = vehicles[index];
                      return _PrCard(
                        title: vehicle.label,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: _prButton(
                                'Pilih', () => Navigator.pop(context, vehicle),
                                icon: Icons.check_circle_outline),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        _prButton('Tutup', () => Navigator.pop(context),
            color: _prAccent, icon: Icons.close),
      ],
    );
  }
}
