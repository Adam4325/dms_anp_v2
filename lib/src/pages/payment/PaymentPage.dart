import 'dart:async';
import 'dart:convert';

import 'package:dms_anp/features/hse_inspection/presentation/widgets/hse_theme.dart';
import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef _Row = Map<String, String>;

class PaymentPage extends StatefulWidget {
  const PaymentPage({super.key, this.client});

  final http.Client? client;

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage>
    with SingleTickerProviderStateMixin {
  late final _tabs = TabController(length: 2, vsync: this);
  late final _client = widget.client ?? http.Client();
  final _search = TextEditingController();
  final _printSelection = <String>{};
  List<String>? _pendingPrint;
  bool _awaitingPrinter = false;
  bool _syncingPrint = false;
  String? _printedKey;
  Timer? _searchTimer;
  final _formKey = GlobalKey<FormState>();
  final _fields = {
    for (final key in ['date', 'buj', 'amount', 'payTo', 'notes'])
      key: TextEditingController(),
  };
  final _money = NumberFormat.decimalPattern('id_ID');
  final _dateFormat = DateFormat('yyyy-MM-dd');
  final _selected = <String, String>{};
  final _rows = <_Row>[];
  final _options = <String, List<_Row>>{};
  _Row? _editing;
  String _status = 'OPEN';
  String _filter = '';
  String? _listError;
  String? _optionsError;
  bool _loading = false;
  bool _more = false;
  bool _saving = false;
  bool _loadingOptions = false;
  int _listRequest = 0;
  int _optionRequest = 0;

  @override
  void initState() {
    super.initState();
    _fields['date']!.text = _dateFormat.format(DateTime.now());
    _loadList();
    _restorePrinted();
    _loadOptions();
  }

  @override
  void dispose() {
    _client.close();
    _tabs.dispose();
    _searchTimer?.cancel();
    _search.dispose();
    for (final controller in _fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<http.Response> _post(String method, _Row fields) async {
    final prefs = await SharedPreferences.getInstance();
    final password = prefs.getString('password') ?? '';
    final response = await _client.post(
      Uri.parse('${GlobalData.baseUrl}api/payment/payment.jsp'),
      headers: {'Accept': method == 'print' ? 'application/pdf' : 'application/json'},
      body: {
        'method': method,
        'username': prefs.getString('username') ?? '',
        if (password.isNotEmpty) 'password': password,
        if (password.isEmpty) 'imeiid': prefs.getString('androidID') ?? '',
        ...fields,
      },
    ).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) {
      throw _PaymentError(
          'Server Payment mengembalikan HTTP ${response.statusCode}.');
    }
    return response;
  }

  Future<Map<String, dynamic>> _request(String method, _Row fields) async {
    final response = await _post(method, fields);
    final result =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    if (result['status_code'].toString() != '200') {
      throw _PaymentError(result['message']?.toString() ?? 'Permintaan gagal.');
    }
    return result['data'] as Map<String, dynamic>;
  }

  Future<void> _printPayment(List<String> numbers) async {
    final number = numbers.length == 1 ? numbers.first : 'Payment-${numbers.length}';
    if (_saving || _awaitingPrinter || _pendingPrint != null) return;
    setState(() => _saving = true);
    try {
      final response = await _post('print', {
        if (numbers.length == 1) 'number': number else 'numbers': numbers.join(','),
      });
      final bytes = response.bodyBytes;
      if (bytes.length < 5 || String.fromCharCodes(bytes.take(5)) != '%PDF-') {
        final result = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
        throw _PaymentError(result['message']?.toString() ?? 'PDF tidak tersedia.');
      }
      if (!mounted) return;
      final submitted = await Navigator.of(context).push<bool>(MaterialPageRoute<bool>(
        builder: (_) => _PaymentPdf(number: number, bytes: bytes),
      ));
      if (mounted && submitted == true) {
        setState(() => _awaitingPrinter = true);
        _watchPrintJob(numbers);
      }
    } on FormatException {
      if (mounted) _notify('Server tidak mengirim PDF Payment yang valid.');
    } catch (error) {
      if (mounted) _notify(_message(error));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _restorePrinted() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _printedKey = 'payment.printed.${prefs.getString('username') ?? ''}';
    final numbers = prefs.getStringList(_printedKey!);
    if (numbers == null || numbers.isEmpty) return;
    setState(() => _pendingPrint = numbers);
    await _confirmPrinted();
  }

  Future<void> _watchPrintJob(List<String> numbers) async {
    try {
      while (mounted) {
        await Future<void>.delayed(const Duration(seconds: 2));
        if (!mounted) return;
        final state = await _paymentPrinter.invokeMethod<String>('printStatus');
        if (!mounted) return;
        if (state == 'pending') continue;
        if (state == 'completed') {
          setState(() => _pendingPrint = numbers);
          final prefs = await SharedPreferences.getInstance();
          if (_printedKey != null) await prefs.setStringList(_printedKey!, numbers);
          if (mounted) await _confirmPrinted();
        } else if (state == 'cancelled') {
          _notify('Cetak dibatalkan.');
        } else if (state != 'saved') {
          _notify('Cetak gagal atau status printer tidak tersedia.');
        }
        return;
      }
    } catch (_) {
      if (mounted) _notify('Status printer tidak dapat diperiksa.');
    } finally {
      if (mounted) setState(() => _awaitingPrinter = false);
    }
  }

  Future<void> _confirmPrinted() async {
    final numbers = _pendingPrint;
    if (numbers == null || _syncingPrint) return;
    _syncingPrint = true;
    try {
      final result = await _request('printed', {'numbers': numbers.join(',')});
      if (!mounted) return;
      if (result['count'] != numbers.length) {
        throw const _PaymentError('Jumlah Payment yang diperbarui tidak sesuai.');
      }
      final prefs = await SharedPreferences.getInstance();
      if (_printedKey != null) await prefs.remove(_printedKey!);
      if (!mounted) return;
      setState(() {
        _pendingPrint = null;
        _printSelection.removeAll(numbers);
        _rows.removeWhere((row) => numbers.contains(row['number']));
      });
      _notify('${numbers.length} Payment berhasil dicetak.');
      await _loadList();
    } catch (_) {
      if (mounted) _notify('Cetak berhasil. Pembaruan status perlu diulang.');
    } finally {
      _syncingPrint = false;
    }
  }

  List<_Row> _decodeRows(Object? data) =>
      (data as List).map((row) => _Row.from(row as Map)).toList();

  void _searchChanged(String value) {
    _searchTimer?.cancel();
    ++_listRequest;
    setState(() {
      _rows.clear();
      _listError = null;
      _loading = true;
      _more = false;
    });
    if (value.trim().isEmpty) {
      _loadList();
    } else {
      _searchTimer = Timer(const Duration(milliseconds: 300), () => _loadList());
    }
  }

  Future<void> _loadList({bool append = false}) async {
    _searchTimer?.cancel();
    final request = ++_listRequest;
    setState(() {
      _loading = true;
      _listError = null;
      if (!append) {
        _rows.clear();
        _more = false;
        _filter = _search.text.trim();
      }
    });
    try {
      final data = await _request('list', {
        'status': _status,
        'search': _filter,
        if (append) 'before': _rows.last['number']!,
      });
      if (!mounted || request != _listRequest) return;
      final rows = _decodeRows(data['rows']);
      setState(() {
        _rows.addAll(rows);
        _more = data['more'] == true;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || request != _listRequest) return;
      setState(() {
        _loading = false;
        _listError = _message(error);
      });
    }
  }

  Future<void> _loadOptions() async {
    final request = ++_optionRequest;
    setState(() {
      _loadingOptions = true;
      _optionsError = null;
      _options.clear();
    });
    try {
      final data = await _request('options', {
        if (_editing != null) 'number': _editing!['number']!,
      });
      if (!mounted || request != _optionRequest) return;
      final choices = {
        for (final key in ['vehicle', 'driver', 'type', 'location'])
          key: _decodeRows(data['${key}s']),
      };
      setState(() {
        _options.addAll(choices);
        _loadingOptions = false;
      });
    } catch (error) {
      if (!mounted || request != _optionRequest) return;
      setState(() {
        _loadingOptions = false;
        _optionsError = _message(error);
      });
    }
  }

  String _message(Object error) {
    if (error is _PaymentError) return error.message;
    if (error is TimeoutException)
      return 'Waktu tunggu habis. Periksa daftar Payment sebelum mengulang.';
    return 'Gagal menghubungi server Payment. Periksa koneksi dan muat ulang.';
  }

  void _notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _openForm([_Row? row]) {
    FocusScope.of(context).unfocus();
    _formKey.currentState?.reset();
    setState(() {
      _editing = row;
      _selected.clear();
      for (final key in ['vehicle', 'driver', 'type', 'location']) {
        _selected[key] = row?[key] ?? '';
      }
      for (final entry in _fields.entries) {
        entry.value.text = row?[entry.key] ?? '';
      }
      final date = DateTime.tryParse(_fields['date']!.text) ?? DateTime.now();
      _fields['date']!.text = _dateFormat.format(date);
      _fields['amount']!.text =
          _fields['amount']!.text.replaceFirst(RegExp(r'[.]0+$'), '');
    });
    _loadOptions();
  }

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateFormat.parseStrict(_fields['date']!.text),
      firstDate: DateTime(1900),
      lastDate: DateTime(9999, 12, 31),
    );
    if (mounted && date != null)
      _fields['date']!.text = _dateFormat.format(date);
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final row = _editing;
    final values = {
      for (final entry in _fields.entries) entry.key: entry.value.text.trim(),
      ..._selected,
      if (row != null) 'number': row['number']!,
      if (row != null) 'version': row['version']!,
    };
    values['amount'] = values['amount']!.replaceAll(',', '.');
    await _mutate(row == null ? 'add' : 'edit', values);
  }

  Future<void> _close(_Row row) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: HseTheme.cardColor,
        title: const Text('Payment Close'),
        content: Text(
            'Tutup ${row['number']} sebesar ${_amount(row)}? Payment yang sudah ditutup tidak dapat diedit.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Batal')),
          ElevatedButton(
            style: HseTheme.btnStyle(HseTheme.lockRed),
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Payment Close'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _mutate(
        'close', {'number': row['number']!, 'version': row['version']!});
  }

  Future<void> _mutate(String method, _Row fields) async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final result = await _request(method, fields);
      if (!mounted) return;
      final closed = method == 'close';
      if (!closed || _editing?['number'] == fields['number']) _openForm();
      _tabs.animateTo(0);
      _search.clear();
      _status = 'OPEN';
      _loadList();
      _notify(
          "Payment ${result['number']} berhasil ${closed ? 'ditutup' : 'disimpan'}.");
    } catch (error) {
      if (!mounted) return;
      _notify(_message(error));
      if (method == 'close') _loadList();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String _amount(_Row row) {
    final amount = num.tryParse(row['amount'] ?? '');
    return 'Rp ${amount == null ? row['amount'] : _money.format(amount)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HseTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: HseTheme.primaryOrange,
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text('Payment',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(
                icon: Icon(Icons.format_list_bulleted, size: 20),
                text: 'List Payment'),
            Tab(
                icon: Icon(Icons.assignment_add, size: 20),
                text: 'Form Payment'),
          ],
        ),
      ),
      body: AbsorbPointer(
        absorbing: _saving,
        child: Column(children: [
          if (_saving)
            const LinearProgressIndicator(color: HseTheme.darkOrange),
          Expanded(
              child:
                  TabBarView(controller: _tabs, children: [_list(), _form()])),
        ]),
      ),
    );
  }

  Widget _list() {
    return RefreshIndicator(
      onRefresh: _loadList,
      color: HseTheme.darkOrange,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(14),
        children: [
          TextField(
            controller: _search,
            maxLength: 100,
            textInputAction: TextInputAction.search,
            onChanged: _searchChanged,
            onSubmitted: (_) => _loadList(),
            decoration: HseTheme.softDecoration(
              hint: 'Nomor, BUJ, penerima, kendaraan atau driver',
              suffixIcon: IconButton(
                tooltip: _search.text.isEmpty ? 'Cari' : 'Hapus pencarian',
                onPressed: () {
                  _search.clear();
                  _loadList();
                },
                icon: Icon(_search.text.isEmpty ? Icons.search : Icons.clear),
              ),
            ).copyWith(counterText: ''),
          ),
          const SizedBox(height: 10),
          Row(children: [
            for (final status in ['OPEN', 'CLOSE']) ...[
              ChoiceChip(
                label: Text(status),
                selected: _status == status,
                selectedColor: HseTheme.lightOrange,
                onSelected: (selected) {
                  if (!selected || _status == status) return;
                  _status = status;
                  _loadList();
                },
              ),
              const SizedBox(width: 6),
            ],
            const Spacer(),
            ElevatedButton.icon(
              style: HseTheme.btnStyle(HseTheme.primaryOrange),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
              onPressed: () {
                _openForm();
                _tabs.animateTo(1);
              },
            ),
          ]),
          const SizedBox(height: 12),
          if (_awaitingPrinter)
            const LinearProgressIndicator()
          else if (_pendingPrint != null)
            _retry('Cetak berhasil. Status Payment belum tersimpan.', _confirmPrinted),
          if (_printSelection.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: HseTheme.btnStyle(HseTheme.primaryOrange),
                    icon: const Icon(Icons.print_outlined),
                    label: Text('Print terpilih (${_printSelection.length})'),
                    onPressed: _awaitingPrinter || _pendingPrint != null
                        ? null
                        : () => _printPayment(_printSelection.toList()),
                  ),
                ),
                TextButton(
                  onPressed: () => setState(_printSelection.clear),
                  child: const Text('Hapus pilihan'),
                ),
              ]),
            ),
          for (final row in _rows) _paymentCard(row),
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (_listError != null) _retry(_listError!, _loadList),
          if (!_loading && _listError == null && _rows.isEmpty)
            const Center(child: Text('Belum ada Payment untuk filter ini.')),
          if (_more && !_loading && _listError == null)
            TextButton(
                onPressed: () => _loadList(append: true),
                child: const Text('Muat berikutnya')),
        ],
      ),
    );
  }

  Widget _retry(String message, VoidCallback retry) => Column(children: [
        Text(message, textAlign: TextAlign.center),
        TextButton(onPressed: retry, child: const Text('Coba lagi')),
      ]);

  Widget _paymentCard(_Row row) {
    final open = row['status'] == 'OPEN';
    final number = row['number']!;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      decoration: HseTheme.softCardDecoration(radius: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: HseTheme.lightOrange,
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Checkbox(
              value: _printSelection.contains(number),
              activeColor: HseTheme.darkOrange,
              onChanged: (checked) {
                if (checked == true && _printSelection.length >= 50) {
                  _notify('Maksimal 50 Payment per cetak.');
                  return;
                }
                setState(() {
                  if (checked == true) {
                    _printSelection.add(number);
                  } else {
                    _printSelection.remove(number);
                  }
                });
              },
            ),
            Expanded(
                child: Text(number,
                    style: const TextStyle(
                      color: HseTheme.darkOrange,
                      fontWeight: FontWeight.bold,
                    ))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: open ? HseTheme.unlockGreenBg : HseTheme.lockRedBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(row['status']!,
                  style: TextStyle(
                    color: open ? HseTheme.unlockGreen : HseTheme.lockRed,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  )),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(_amount(row),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _value('Payment Date', row['date']),
            _value('Vehicle', row['vehicle']),
            _value('Driver',
                row['driverName']!.isEmpty ? row['driver'] : row['driverName']),
            _value('Payment Type',
                row['typeName']!.isEmpty ? row['type'] : row['typeName']),
            _value('BUJ Number', row['buj']),
            _value('Payment To', row['payTo']),
            _value('Payment Notes', row['notes']),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 6, children: [
              ElevatedButton.icon(
                style: HseTheme.btnStyle(HseTheme.primaryOrange),
                icon: const Icon(Icons.print_outlined, size: 17),
                label: const Text('Print'),
                onPressed: _awaitingPrinter || _pendingPrint != null
                    ? null
                    : () => _printPayment([number]),
              ),
              if (open) ...[
                ElevatedButton.icon(
                  style: HseTheme.btnStyle(HseTheme.primaryOrange),
                  icon: const Icon(Icons.edit_outlined, size: 17),
                  label: const Text('Edit'),
                  onPressed: () {
                    _openForm(row);
                    _tabs.animateTo(1);
                  },
                ),
                ElevatedButton.icon(
                  style: HseTheme.btnStyle(HseTheme.lockRed),
                  icon: const Icon(Icons.lock_outline, size: 17),
                  label: const Text('Payment Close'),
                  onPressed: () => _close(row),
                ),
              ],
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _value(String label, String? value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              flex: 2,
              child: Text(label, style: const TextStyle(fontSize: 12))),
          Expanded(
              flex: 3,
              child: Text(value == null || value.isEmpty ? '-' : value,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w500))),
        ]),
      );

  Widget _form() {
    final editing = _editing != null;
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: HseTheme.softCardDecoration(),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    color: HseTheme.lightOrange,
                    padding: const EdgeInsets.all(14),
                    child: Text(editing ? 'Edit Payment' : 'Add Payment',
                        style: const TextStyle(
                            color: HseTheme.darkOrange,
                            fontWeight: FontWeight.bold)),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _value('Payment Number',
                              _editing?['number'] ?? 'Otomatis saat disimpan'),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _fields['date'],
                            readOnly: true,
                            onTap: _chooseDate,
                            decoration: HseTheme.softDecoration(
                              label: 'Payment Date',
                              suffixIcon: const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 20),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (_loadingOptions) const LinearProgressIndicator(),
                          if (_optionsError != null)
                            _retry(_optionsError!, _loadOptions),
                          _picker('vehicle', 'Vehicle'),
                          if (!_loadingOptions &&
                              _optionsError == null &&
                              _options['vehicle']?.isEmpty == true)
                            _retry('Daftar Vehicle kosong.', _loadOptions),
                          _picker('driver', 'Driver'),
                          _picker('type', 'Payment Type', requiredField: true),
                          _picker('location', 'Lokasi / Cabang', requiredField: true),
                          _input('buj', 'BUJ Number', 20),
                          _input('amount', 'Payment Amount', 18),
                          _input('payTo', 'Payment To', 30),
                          _input('notes', 'Payment Notes', 1000),
                          ElevatedButton.icon(
                            style: HseTheme.btnStyle(HseTheme.primaryOrange),
                            icon: const Icon(Icons.save_outlined, size: 18),
                            label:
                                Text(editing ? 'Simpan Edit' : 'Add Payment'),
                            onPressed: _loadingOptions ||
                                    _optionsError != null ||
                                    _saving
                                ? null
                                : _save,
                          ),
                          if (editing)
                            TextButton(
                              onPressed: () => _openForm(),
                              child: const Text('Batal Edit'),
                            ),
                        ]),
                  ),
                ]),
          ),
        ],
      ),
    );
  }

  Widget _input(String key, String label, int limit) {
    final amount = key == 'amount';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: _fields[key],
        maxLength: limit,
        maxLines: key == 'notes' ? 3 : 1,
        keyboardType: amount
            ? const TextInputType.numberWithOptions(decimal: true)
            : null,
        inputFormatters: amount
            ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9,.]'))]
            : null,
        decoration: HseTheme.softDecoration(label: label).copyWith(
          counterText: '',
          prefixText: amount ? 'Rp ' : null,
        ),
        validator: amount
            ? (text) {
                final value = text?.trim().replaceAll(',', '.') ?? '';
                if (!RegExp(r'^[0-9]{1,15}([.][0-9]{1,2})?$').hasMatch(value) ||
                    (num.tryParse(value) ?? 0) <= 0) {
                  return 'Masukkan nominal positif tanpa pemisah ribuan.';
                }
                return null;
              }
            : null,
      ),
    );
  }

  Widget _picker(String key, String label, {bool requiredField = false}) {
    final items = _options[key] ?? const <_Row>[];
    final id = _selected[key] ?? '';
    final name =
        items.where((item) => item['id'] == id).firstOrNull?['label'] ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FormField<String>(
        key: ValueKey('${_editing?['number']}/$key'),
        initialValue: id,
        validator: (value) =>
            requiredField && (value ?? '').isEmpty ? 'Pilih $label' : null,
        builder: (field) => InkWell(
          onTap: _loadingOptions || _optionsError != null
              ? null
              : () async {
                  final selected = await showDialog<String>(
                    context: context,
                    builder: (_) => _PaymentPicker(label, items, requiredField),
                  );
                  if (!mounted || !field.mounted || selected == null) return;
                  field.didChange(selected);
                  setState(() => _selected[key] = selected);
                },
          child: InputDecorator(
            isEmpty: id.isEmpty,
            decoration: HseTheme.softDecoration(
              label: label,
              suffixIcon: const Icon(Icons.arrow_drop_down),
            ).copyWith(errorText: field.errorText),
            child: Text(name.isEmpty ? id : '$id - $name',
                overflow: TextOverflow.ellipsis),
          ),
        ),
      ),
    );
  }
}

class _PaymentError implements Exception {
  final String message;
  const _PaymentError(this.message);
}

class _PaymentPicker extends StatefulWidget {
  final String title;
  final List<_Row> items;
  final bool requiredField;

  const _PaymentPicker(this.title, this.items, this.requiredField);

  @override
  State<_PaymentPicker> createState() => _PaymentPickerState();
}

class _PaymentPickerState extends State<_PaymentPicker> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final matches = widget.items
        .where((item) =>
            '${item['id']} ${item['label']}'.toLowerCase().contains(_search))
        .toList();
    return AlertDialog(
      backgroundColor: HseTheme.cardColor,
      title: Text(widget.title),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.sizeOf(context).height * .42,
        child: Column(children: [
          TextField(
            decoration: HseTheme.softDecoration(hint: 'Cari ${widget.title}'),
            onChanged: (value) =>
                setState(() => _search = value.trim().toLowerCase()),
          ),
          Expanded(
            child: matches.isEmpty
                ? const Center(child: Text('Data tidak ditemukan.'))
                : ListView.builder(
                    itemCount: matches.length,
                    itemBuilder: (_, index) {
                      final row = matches[index];
                      return ListTile(
                        title: Text("${row['id']} - ${row['label']}"),
                        onTap: () => Navigator.pop(context, row['id']),
                      );
                    },
                  ),
          ),
        ]),
      ),
      actions: [
        if (!widget.requiredField)
          TextButton(
            onPressed: () => Navigator.pop(context, ''),
            child: const Text('Hapus pilihan'),
          ),
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal')),
      ],
    );
  }
}

const _paymentPrinter = MethodChannel('dms_anp/payment_print');

class _PaymentPdf extends StatefulWidget {
  const _PaymentPdf({required this.number, required this.bytes});

  final String number;
  final Uint8List bytes;

  @override
  State<_PaymentPdf> createState() => _PaymentPdfState();
}

class _PaymentPdfState extends State<_PaymentPdf> {
  bool _choosingWifi = false;
  bool _rendered = false;

  Future<void> _chooseWifi() async {
    if (_choosingWifi) return;
    _choosingWifi = true;
    try {
      final wifi = await _paymentPrinter.invokeMethod<bool>('chooseWifi');
      if (!mounted || !_rendered || _failed) return;
      if (wifi != true) {
        _showMessage('Hubungkan HP ke Wi-Fi printer untuk mencetak.');
        return;
      }
      final connected = await _paymentPrinter.invokeMethod<bool>('print', {
        'name': '${widget.number}.pdf',
        'bytes': widget.bytes,
      });
      if (!mounted) return;
      if (connected == true) {
        Navigator.of(context).pop(true);
      } else {
        _showMessage('Hubungkan HP ke Wi-Fi printer untuk mencetak.');
      }
    } catch (_) {
      _showMessage('Pengaturan Wi-Fi atau layanan cetak Android tidak tersedia.');
    } finally {
      _choosingWifi = false;
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  bool _saving = false;
  bool _failed = false;

  Future<void> _savePdf() async {
    setState(() => _saving = true);
    try {
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Simpan PDF',
        fileName: '${widget.number}.pdf',
        bytes: widget.bytes,
      );
      if (mounted && path != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF tersimpan.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan PDF.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.number),
      actions: [
        IconButton(
          tooltip: 'Pilih Wi-Fi dan cetak',
          icon: const Icon(Icons.wifi),
          onPressed: _rendered && !_failed ? _chooseWifi : null,
        ),
        IconButton(
          tooltip: 'Simpan PDF',
          icon: const Icon(Icons.download_outlined),
          onPressed: _saving ? null : _savePdf,
        ),
      ],
    ),
    body: _failed
        ? const Center(child: Text('PDF gagal ditampilkan.'))
        : PDFView(
            pdfData: widget.bytes,
            onRender: (pages) {
              if (!mounted || (pages ?? 0) < 1) return;
              setState(() => _rendered = true);
            },
            onError: (_) {
              if (mounted) setState(() => _failed = true);
            },
          ),
  );
}
