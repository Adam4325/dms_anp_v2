import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:dms_anp/features/hse_inspection/presentation/widgets/hse_theme.dart';
import 'package:dms_anp/helpers/database_helper.dart';
import 'package:dms_anp/src/Helper/Provider.dart';
import 'package:dms_anp/src/pages/maintenance/FrmServiceTire.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'tire_diagram.dart';
part 'tire_form.dart';

typedef _Record = Map<String, dynamic>;

String _value(Object? value) {
  final text = value?.toString().trim() ?? '';
  return text.isEmpty || text.toLowerCase() == 'null' ? '—' : text;
}

String _km(Object? value) {
  final number = int.tryParse(_value(value));
  return number == null
      ? _value(value)
      : NumberFormat.decimalPattern('id_ID').format(number);
}

class TireInspection extends StatefulWidget {
  final String type;
  const TireInspection({super.key, required this.type});

  @override
  State<TireInspection> createState() => _TireInspectionState();
}

class _TireInspectionState extends State<TireInspection> {
  final _client = http.Client();
  String _vehicle = '';
  String _currentKm = '';
  List<_Record> _history = [];
  List<_Record> _drafts = [];
  Map<String, _Record> _tires = {};
  bool _loading = true;
  bool _failed = false;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  Future<http.Response> _request(String file, String method,
      [Map<String, String> fields = const {}]) async {
    final uri = Uri.parse('${GlobalData.baseUrl}api/maintenance/sr/$file.jsp')
        .replace(
            queryParameters: {'method': method, 'vhcid': _vehicle, ...fields});
    final response = await _client.get(uri, headers: {
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw const HttpException('Tire inspection');
    }
    return response;
  }

  Future<List<_Record>> _rows(String file, String method,
      [Map<String, String> fields = const {}]) async {
    final response = await _request(file, method, fields);
    return (jsonDecode(utf8.decode(response.bodyBytes)) as List)
        .cast<_Record>();
  }

  Future<void> _reload() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      _vehicle = prefs.getString('tire_vhcid') ?? '';
      if (_vehicle.isEmpty) throw const FormatException();
      final data = await Future.wait([
        _rows('detail_ban_tire', 'get-list-sn-tire-ban-v1'),
        _rows('list_detail_log_tire', 'lookup-list-tire-logs-v1'),
        DatabaseHelper.instance.fetchItemsLogs(),
      ]);
      if (!mounted) return;
      setState(() {
        _tires = {
          for (final tire in data[0]) _value(tire['post']): tire,
        };
        _history = data[1];
        _drafts = data[2].where((row) => row['vhcid'] == _vehicle).toList();
        _currentKm = _value(_history.firstOrNull?['km_sekarang']);
        if (_currentKm == '—') {
          _currentKm = prefs.getString('tire_total_km') ?? '';
        }
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _back() {
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => FrmServiceTire()));
  }

  Future<void> _open(String position) async {
    if (_opening || _loading) return;
    setState(() => _opening = true);
    try {
      final data = await Future.wait([
        _rows('list_data_opname_sr', 'list-detail-tire-sr', {
          'tyrepost': position,
          'vhcid': _vehicle.split('/').first,
        }),
        _rows('detail_ban_tire', 'get-status-sn-tire-ban-v1'),
      ]);
      if (!mounted) return;
      final result = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: HseTheme.backgroundColor,
        builder: (_) => _TireForm(
          position: position,
          vehicle: _vehicle,
          tire: data[0].firstOrNull,
          statuses: data[1],
          drafts: _drafts,
          editPosition: () => _editPosition(position),
        ),
      );
      if (!mounted) return;
      if (result == 'finish') {
        _back();
        return;
      }
      if (result == 'changed') {
        await _reload();
      } else {
        final rows = await DatabaseHelper.instance.fetchItemsLogs();
        if (!mounted) return;
        setState(() {
          _drafts = rows.where((row) => row['vhcid'] == _vehicle).toList();
        });
        if (result == 'saved') _message('Draf posisi $position tersimpan.');
      }
    } catch (_) {
      if (mounted) _message('Gagal memuat data ban $position. Coba lagi.');
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<bool> _editPosition(String position) async {
    final options = await _rows('refference_tyre', 'list-fitpost');
    if (!mounted) return false;
    final ids = {
      for (final row in options)
        if (row['value'].toString() != '0')
          _value(row['title']): _value(row['value']),
    };
    final target = await showDialog<String>(
      context: context,
      builder: (dialog) {
        String? selected;
        return StatefulBuilder(
            builder: (context, update) => AlertDialog(
                  backgroundColor: HseTheme.cardColor,
                  title: const Text('Edit Posisi'),
                  content: DropdownButtonFormField<String>(
                    decoration: HseTheme.softDecoration(
                        label: 'Pindahkan $position ke'),
                    isExpanded: true,
                    items: [
                      for (final post in ids.keys)
                        if (post != position)
                          DropdownMenuItem(value: post, child: Text(post)),
                    ],
                    onChanged: (value) => update(() => selected = value),
                  ),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(dialog),
                        child: const Text('Batal')),
                    ElevatedButton(
                      style: HseTheme.btnStyle(HseTheme.primaryOrange),
                      onPressed: selected == null
                          ? null
                          : () => Navigator.pop(dialog, selected),
                      child: const Text('Simpan'),
                    ),
                  ],
                ));
      },
    );
    if (target == null || !mounted) return false;
    final response =
        await _request('create_opname_sr_detai_tire', 'udpdate-tyre-fitpost', {
      'id_old': ids[position] ?? '',
      'id_new': ids[target]!,
      'fit_post_old': position,
      'fit_post_new': target,
    });
    return jsonDecode(response.body)['status_code'].toString() == '200';
  }

  @override
  Widget build(BuildContext context) {
    final plate = _vehicle.split('/').first;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: Scaffold(
        backgroundColor: HseTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: HseTheme.primaryOrange,
          foregroundColor: Colors.white,
          title: const Text('Inspeksi Ban',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          leading: BackButton(onPressed: _back),
          actions: [
            IconButton(
                tooltip: 'Muat ulang',
                onPressed: _loading || _opening ? null : _reload,
                icon: const Icon(Icons.refresh)),
          ],
        ),
        body: SafeArea(
          child: Column(children: [
            if (_opening)
              const LinearProgressIndicator(color: HseTheme.darkOrange),
            Expanded(
                child: _loading
                    ? const Center(
                        child: CircularProgressIndicator(
                            color: HseTheme.darkOrange))
                    : _failed
                        ? Center(
                            child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                const Text('Data inspeksi ban gagal dimuat.'),
                                TextButton(
                                    onPressed: _reload,
                                    child: const Text('Coba lagi')),
                              ]))
                        : SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
                            child: Column(children: [
                              _VehicleHeader(
                                  plate: plate,
                                  type: widget.type,
                                  km: _currentKm,
                                  location:
                                      _value(_history.firstOrNull?['locid'])),
                              const SizedBox(height: 12),
                              _TireDiagram(
                                  type: widget.type,
                                  tires: _tires,
                                  drafts: _drafts,
                                  onTap: _open),
                            ]),
                          )),
          ]),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Row(children: [
              Expanded(
                  child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF9A481F),
                  side: const BorderSide(color: HseTheme.borderOrangeMid),
                  minimumSize: const Size(0, 48),
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: _back,
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text('Opname'),
              )),
              const SizedBox(width: 10),
              Expanded(
                  child: ElevatedButton.icon(
                style: HseTheme.btnStyle(HseTheme.primaryOrange).copyWith(
                  minimumSize: const WidgetStatePropertyAll(Size(0, 48)),
                ),
                onPressed: _loading || _failed || _opening
                    ? null
                    : () => showModalBottomSheet<void>(
                          context: context,
                          useSafeArea: true,
                          isScrollControlled: true,
                          backgroundColor: HseTheme.backgroundColor,
                          builder: (_) => _HistorySheet(
                              vehicle: _vehicle,
                              type: widget.type,
                              km: _currentKm,
                              rows: _history),
                        ),
                icon: const Icon(Icons.list_alt, size: 18),
                label: const Text('List Detail'),
              )),
            ]),
          ),
        ),
      ),
    );
  }
}
