import 'dart:async';
import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:fl_chart/fl_chart.dart';
import 'kelembapan.dart';
import 'repo_kelembapan.dart';
//rombak ulang ui biar fit sama nanda
enum ModePompa { auto, manual }

class Liatin extends StatefulWidget 
{
    final RepoKelembapan repository;
    const Liatin({super.key, required this.repository});

    @override
    State<Liatin> createState() => _LiatinState();
}

class _LiatinState extends State<Liatin> 
{
    final List<BacaLembap> _historynya = [];
    ModePompa _mode = ModePompa.auto;
    bool _pompaNyala = false;
    StreamSubscription<BacaLembap>? _subscription;

    @override
    void initState()
    {
        super.initState();
        _subscription = widget.repository.readings().listen((reading) 
        {
            if (!mounted) return;
            setState(() 
            {
                _historynya.add(reading);
                final cutoff = DateTime.now().subtract(const Duration(minutes: 30));
                _historynya.removeWhere((r) => r.timestamp.isBefore(cutoff));
            });
        });
    }

    @override
    void dispose() 
    {
        _subscription?.cancel();
        super.dispose();
    }

    double get _currentValue => _historynya.isEmpty ? 0 : _historynya.last.value;
    double get _ratarata => _historynya.isEmpty ? 0 : _historynya.map((r) => r.value).reduce((a, b) => a + b) / _historynya.length;


    void _setmode(ModePompa mode) 
    {
        setState(() 
        {
            _mode = mode;
            if (mode == ModePompa.auto) 
            {
                _pompaNyala = false;
            }
        });
    }

    void _setPompa(bool nyala) 
    {
        setState(() => _pompaNyala = nyala);
    }

    @override
    Widget build(BuildContext context) 
    {
        return Scaffold(
            appBar: AppBar(title: const Text('Jangan Tuwa Nan')),
            body: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                    children: [
                        SizedBox(
                            height: 220,
                            child: Row(
                                children: [
                                    Expanded(child: _KartuSaatIni(value: _currentValue)),
                                    const SizedBox(width: 12),
                                    Expanded(child: _KartuRataRata(value: _ratarata)),
                                ],
                            ),
                        ),
                        const SizedBox(height: 12),
                        Expanded(child: _GrafikLembap(history: _historynya)),
                        const SizedBox(height: 12),
                        const Text('Mode Operasional Pompa'),
                        const SizedBox(height: 4),
                        SegmentedButton<ModePompa>(
                            segments: const [
                                ButtonSegment(value: ModePompa.auto, label: Text('Auto')),
                                ButtonSegment(value: ModePompa.manual, label: Text('Manual')),
                            ],
                            selected: {_mode},
                            onSelectionChanged: (s) => _setmode(s.first),
                        ),
                        if (_mode == ModePompa.manual) ...[
                            const SizedBox(height: 12),
                            Card(
                                child: SwitchListTile(
                                    secondary: Icon(
                                        Icons.water_drop,
                                        color: _pompaNyala ? Colors.blue : Colors.grey,
                                    ),
                                    title: const Text('Kontrol Pompa Manual'),
                                    subtitle: Text(_pompaNyala ? 'Status: Nyala' : 'Status: Mati'),
                                    value: _pompaNyala,
                                    onChanged: _setPompa,
                                ),
                            ),
                        ],
                    ],
                ),
            ),
        );
    }
}

class _KartuSaatIni extends StatelessWidget 
{
    final double value;
    const _KartuSaatIni({required this.value});

    @override
    Widget build(BuildContext context) 
    {
        return Card(
            child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                    children: [
                        const Text('Kelembapan tanah saat ini:'),
                        Expanded(
                            child: SfRadialGauge(
                                axes: [
                                    RadialAxis(
                                        minimum: 0,
                                        maximum: 100,
                                        startAngle: 180,
                                        endAngle: 0,
                                        ranges: [
                                            GaugeRange(startValue: 0, endValue: 30, color: Colors.red),
                                            GaugeRange(startValue: 30, endValue: 70, color: Colors.green),
                                            GaugeRange(startValue: 70, endValue: 100, color: Colors.blue),
                                        ],
                                        pointers: [NeedlePointer(value: value)],
                                        annotations: [
                                            GaugeAnnotation(
                                                angle: 90,
                                                positionFactor: 0.4,
                                                widget: Text(
                                                    '${value.toStringAsFixed(0)}%',
                                                    style: const TextStyle(
                                                        fontSize: 18,
                                                        fontWeight: FontWeight.bold,
                                                    ),
                                                ),
                                            ),
                                        ],
                                    ),
                                ],
                            ),
                        ),
                    ],
                ),
            ),
        );
    }
}

class _KartuRataRata extends StatelessWidget 
{
    final double value;
    const _KartuRataRata({required this.value});

    @override
    Widget build(BuildContext context) 
    {
        return Card(
            child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                        const Text(
                            'Kelembapan tanah rata-rata\n(30 menit terakhir):',
                            textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                            '${value.toStringAsFixed(1)}%',
                            style: Theme.of(context).textTheme.headlineMedium,
                        ),
                    ],
                ),
            ),
        );
    }
}

class _GrafikLembap extends StatelessWidget 
{
    final List<BacaLembap> history;
    const _GrafikLembap({required this.history});

    @override
    Widget build(BuildContext context) 
    {
        return Card(
            child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                        const Text('Grafik kelembapan tanah 30 menit terakhir'),
                        Expanded(
                            child: history.length < 2
                                ? const Center(child: Text('nunggu data...'))
                                : LineChart(
                                    LineChartData(
                                        minY: 0,
                                        maxY: 100,
                                        lineBarsData: [
                                            LineChartBarData(
                                                spots: [
                                                    for (var i = 0; i < history.length; i++)
                                                        FlSpot(i.toDouble(), history[i].value),
                                                ],
                                                isCurved: true,
                                                dotData: const FlDotData(show: false),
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