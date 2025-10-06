import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // <-- potrzebne dla Timestamp
import '../../services/database.dart';
import '../../models/work_log.dart';

class MyLogsPage extends StatefulWidget {
  final String uid;
  const MyLogsPage({super.key, required this.uid});

  @override
  State<MyLogsPage> createState() => _MyLogsPageState();
}

class _MyLogsPageState extends State<MyLogsPage> {
  final _db = DatabaseService();
  final _noteCtrl = TextEditingController();
  String _workType = 'office';

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    await _db.startWork(
      uid: widget.uid,
      workType: _workType,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Start pracy')));
    }
  }

  Future<void> _stop() async {
    await _db.stopWork(uid: widget.uid);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stop pracy – wpis zapisany')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final dfDate = DateFormat.yMMMd();
    final dfTime = DateFormat.Hm();

    return Scaffold(
      appBar: AppBar(title: const Text('Moja ewidencja')),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _db.watchProfileData(widget.uid),
        builder: (context, profSnap) {
          final prof = profSnap.data;
          final active = (prof?['active'] == true);
          final startTs = prof?['activeStart'];
          final start = startTs is Timestamp ? startTs.toDate() : null;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(active ? 'Status: W TRAKCIE PRACY' : 'Status: POZA PRACĄ',
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 8),
                        if (active && start != null)
                          Text('Od: ${dfDate.format(start)} ${dfTime.format(start)}'),
                        if (!active) ...[
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _workType,
                            items: const [
                              DropdownMenuItem(value: 'office', child: Text('Biuro')),
                              DropdownMenuItem(value: 'remote', child: Text('Zdalnie')),
                              DropdownMenuItem(value: 'field',  child: Text('W terenie')),
                            ],
                            onChanged: (v) => setState(() => _workType = v ?? 'office'),
                            decoration: const InputDecoration(
                              labelText: 'Typ pracy', border: OutlineInputBorder(), isDense: true),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _noteCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Komentarz (opcjonalnie)', border: OutlineInputBorder(), isDense: true),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: active ? null : _start,
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Start'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: active ? _stop : null,
                                icon: const Icon(Icons.stop),
                                label: const Text('Stop'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: StreamBuilder<List<WorkLog>>(
                  stream: _db.watchUserLogs(widget.uid),
                  builder: (context, snap) {
                    if (snap.hasError) return Center(child: Text('Błąd: ${snap.error}'));
                    if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                    final logs = snap.data!;
                    if (logs.isEmpty) return const Center(child: Text('Brak wpisów'));
                    return ListView.separated(
                      itemCount: logs.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final l = logs[i];
                        return ListTile(
                          leading: const Icon(Icons.access_time),
                          title: Text('${dfDate.format(l.start)}  ${dfTime.format(l.start)}–${dfTime.format(l.end)}'),
                          subtitle: Text('${l.workType} • ${l.minutes} min${l.note != null ? ' • ${l.note}' : ''}'),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
