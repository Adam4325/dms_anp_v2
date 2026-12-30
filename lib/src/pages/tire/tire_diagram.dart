part of 'tire_inspection.dart';

class _VehicleHeader extends StatelessWidget {
  final String plate, type, km, location;
  const _VehicleHeader(
      {required this.plate,
      required this.type,
      required this.km,
      required this.location});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: HseTheme.softCardDecoration(),
      child: Row(children: [
        const Icon(Icons.local_shipping_outlined,
            size: 30, color: HseTheme.darkOrange),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(plate,
              style:
                  const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          const SizedBox(height: 4),
          Text('$type  •  $location',
              style: const TextStyle(fontSize: 12, color: Color(0xFF65564B))),
        ])),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          const Text('KM saat ini', style: TextStyle(fontSize: 12)),
          Text(_km(km),
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
      ]),
    );
  }
}

class _TireDiagram extends StatelessWidget {
  final String type;
  final Map<String, _Record> tires;
  final List<_Record> drafts;
  final ValueChanged<String> onTap;
  const _TireDiagram(
      {required this.type,
      required this.tires,
      required this.drafts,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Axle centers are measured from the top of each truck image.
    final (image, centers) = switch (type) {
      'LT' => ('lt', [0.16, 0.725, 0.86]),
      'TRAIL' => ('triller', [0.095, 0.28, 0.378, 0.657, 0.754, 0.854, 0.943]),
      _ => ('tronton', [0.16, 0.608, 0.75, 0.88]),
    };
    final rows = [
      ['A1', 'A2'],
      ['B1', 'B2', 'B3', 'B4'],
      if (type == 'TRAIL') ['B5', 'B6', 'B7', 'B8'],
      if (type != 'LT') ['C1', 'C2', 'C3', 'C4'],
      if (type == 'TRAIL') ...[
        ['C5', 'C6', 'C7', 'C8'],
        ['C9', 'C10', 'C11', 'C12'],
      ],
      ['S1'],
    ];
    final saved = drafts
        .map((draft) => _value(draft['fitpost']).split('\n').first)
        .toSet();
    return Container(
      decoration: HseTheme.softCardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        Container(
          color: HseTheme.lightOrange,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(children: [
            const Expanded(
                child: Text('Posisi ban',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF9A481F),
                        fontSize: 15))),
            Text('${saved.length} draf',
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          ]),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(10, 10, 10, 2),
          child: Text('Pilih posisi ban untuk inspeksi',
              style: TextStyle(fontSize: 13)),
        ),
        LayoutBuilder(builder: (context, bounds) {
          final width = bounds.maxWidth;
          final gap = math.max(22.0, width * .13);
          final tileWidth = (width - gap - 36) / 4;
          final tileHeight = math.max(70.0, tileWidth * .91);
          final height = math.max(width * (type == 'TRAIL' ? 2.25 : 1.56),
              (tileHeight + 7) / (type == 'TRAIL' ? .089 : .13));
          return SizedBox(
            height: height,
            child: Stack(children: [
              Positioned.fill(
                  child: Image.asset('assets/img/$image.jpg',
                      fit: BoxFit.fill,
                      color: HseTheme.cardColor,
                      colorBlendMode: BlendMode.multiply)),
              for (int row = 0; row < rows.length; row++)
                for (int i = 0; i < rows[row].length; i++)
                  Positioned(
                    top: centers[row] * height - tileHeight / 2,
                    left: switch (rows[row].length) {
                      1 => (width - tileWidth) / 2,
                      2 => i == 0 ? 12 : width - tileWidth - 12,
                      _ => 10 + i * (tileWidth + 6) + (i >= 2 ? gap - 2 : 0),
                    },
                    width: tileWidth,
                    height: tileHeight,
                    child: _PositionTile(
                      position: rows[row][i],
                      tire: tires[rows[row][i]],
                      saved: saved.contains(rows[row][i]),
                      onTap: onTap,
                    ),
                  ),
            ]),
          );
        }),
        const Padding(
          padding: EdgeInsets.fromLTRB(8, 0, 8, 14),
          child: Wrap(spacing: 16, runSpacing: 6, children: [
            _Legend(color: HseTheme.darkOrange, text: 'Terpasang'),
            _Legend(color: HseTheme.unlockGreen, text: 'Draf'),
            _Legend(color: Color(0xFF77736E), text: 'Kosong'),
          ]),
        ),
      ]),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String text;
  const _Legend({required this.color, required this.text});

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.circle, color: color, size: 10),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 12)),
      ]);
}

class _PositionTile extends StatelessWidget {
  final String position;
  final _Record? tire;
  final bool saved;
  final ValueChanged<String> onTap;
  const _PositionTile(
      {required this.position,
      required this.tire,
      required this.saved,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final serial = _value(tire?['serial_no']);
    final installed = serial != '—';
    final color = saved
        ? HseTheme.unlockGreen
        : installed
            ? const Color(0xFFAA4F1D)
            : const Color(0xFF69645F);
    final label = installed
        ? '$position, SN $serial, KM ${_value(tire?['km_rit'])}, Rit ${_value(tire?['rit_trip'])}'
        : '$position, kosong';
    return Semantics(
      button: true,
      label: saved ? '$label, draf' : label,
      child: Material(
        color: saved
            ? HseTheme.unlockGreenBg
            : installed
                ? Colors.white
                : const Color(0xFFF2F1EF),
        borderRadius: BorderRadius.circular(10),
        elevation: 2,
        shadowColor: const Color(0x33000000),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => onTap(position),
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: saved
                      ? HseTheme.unlockGreen
                      : installed
                          ? HseTheme.accentOrange
                          : const Color(0xFFD5D0CA)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(position,
                          style: TextStyle(
                              color: color,
                              fontSize: 16,
                              fontWeight: FontWeight.w800)),
                      if (saved)
                        const Icon(Icons.check_circle,
                            size: 14, color: HseTheme.unlockGreen),
                    ]),
                    if (installed) ...[
                      Text(serial,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                      Text('${_km(tire?['km_rit'])} km',
                          style: const TextStyle(fontSize: 11)),
                      Text('${_km(tire?['rit_trip'])} rit',
                          style: const TextStyle(fontSize: 11)),
                    ] else
                      const Text('Kosong', style: TextStyle(fontSize: 12)),
                  ],
                )),
          ),
        ),
      ),
    );
  }
}

class _HistorySheet extends StatefulWidget {
  final String vehicle, type, km;
  final List<_Record> rows;
  const _HistorySheet(
      {required this.vehicle,
      required this.type,
      required this.km,
      required this.rows});

  @override
  State<_HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends State<_HistorySheet> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows
        .where((row) => '${row['tyrepost']} ${row['tyresn']} ${row['merk']}'
            .toLowerCase()
            .contains(_search))
        .toList();
    return FractionallySizedBox(
      heightFactor: .94,
      child: Column(children: [
        _SheetTitle(
            title: 'Detail Ban',
            subtitle: '${widget.vehicle}  •  ${widget.type}'),
        Expanded(
            child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
          itemCount: rows.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Column(children: [
                _VehicleHeader(
                    plate: widget.vehicle.split('/').first,
                    type: widget.type,
                    km: widget.km,
                    location: _value(widget.rows.firstOrNull?['locid'])),
                const SizedBox(height: 14),
                TextField(
                  decoration: HseTheme.softDecoration(
                      hint: 'Cari posisi, nomor seri, atau merek',
                      prefixIcon: const Icon(Icons.search)),
                  onChanged: (value) =>
                      setState(() => _search = value.toLowerCase().trim()),
                ),
                const SizedBox(height: 14),
                if (rows.isEmpty) const Text('Data ban tidak ditemukan.'),
              ]);
            }
            final row = rows[index - 1];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: HseTheme.softCardDecoration(radius: 12),
              clipBehavior: Clip.antiAlias,
              child: ExpansionTile(
                key: PageStorageKey(row),
                tilePadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                backgroundColor: HseTheme.lightOrange,
                initiallyExpanded: index == 1,
                title: Row(children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(
                        color: HseTheme.lightOrange,
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(_value(row['tyrepost']),
                        style: const TextStyle(
                            color: Color(0xFF9A481F),
                            fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text('SN ${_value(row['tyresn'])}',
                          style: const TextStyle(fontWeight: FontWeight.w700))),
                ]),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                      '${_value(row['merk'])}  •  ${_km(row['km_rit'])} km',
                      style: const TextStyle(fontSize: 13)),
                ),
                children: [
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(14),
                    child: Column(children: [
                      _DetailRow('Pola tapak', row['pattern']),
                      _DetailRow('Ukuran', row['itemsize']),
                      _DetailRow('Tipe', row['idtype']),
                      _DetailRow('Target KM', _km(row['kmtarget'])),
                      _DetailRow('CPK', row['cpk']),
                      const Divider(height: 20),
                      _DetailRow('Tanggal pasang',
                          row['date_fitted'] ?? row['dat_fitted']),
                      _DetailRow('KM pasang', _km(row['km_fit'])),
                      _DetailRow('Umur KM/Rit', _km(row['km_rit'])),
                      _DetailRow('Umur KM/Trip', _km(row['rit_trip'])),
                      _DetailRow('Hari', _km(row['days'])),
                    ]),
                  ),
                ],
              ),
            );
          },
        )),
      ]),
    );
  }
}

class _SheetTitle extends StatelessWidget {
  final String title, subtitle;
  const _SheetTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        decoration: const BoxDecoration(
          color: HseTheme.primaryOrange,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                Text(subtitle,
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
              ])),
          IconButton(
              tooltip: 'Tutup',
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, color: Colors.white)),
        ]),
      );
}

class _DetailRow extends StatelessWidget {
  final String label;
  final Object? value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              flex: 2,
              child: Text(label,
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFF675F57)))),
          Expanded(
              flex: 3,
              child: Text(_value(value),
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600))),
        ]),
      );
}
