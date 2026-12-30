// Use the SDK Material facade for cross-version Flutter compatibility.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/config.dart';
import '../domain/record.dart';
import 'workspace_cubit.dart';

class WorkspacePage extends StatefulWidget {
  const WorkspacePage({required this.demo, super.key});
  final bool demo;
  @override
  State<WorkspacePage> createState() => _WorkspacePageState();
}

class _WorkspacePageState extends State<WorkspacePage> {
  int _tab = 0;
  String _query = '';
  String? _filter;
  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WorkspaceCubit, WorkspaceState>(
        builder: (context, state) {
          final records = state.records;
          final filtered = records
              .where(
                (r) =>
                    (_filter == null || r.status == _filter) &&
                    '${r.title} ${r.id} ${r.subtitle}'.toLowerCase().contains(
                      _query.toLowerCase(),
                    ),
              )
              .toList();
          return Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: accent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(heroIcon, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    appName,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Refresh',
                  onPressed: state.busy
                      ? null
                      : () => context.read<WorkspaceCubit>().load(),
                  icon: const Icon(Icons.refresh_rounded),
                ),
              ],
            ),
            body: SafeArea(
              child: Column(
                children: [
                  if (state.busy) const LinearProgressIndicator(),
                  if (state.error != null)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        state.error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                      children: [
                        if (_tab == 0) ...[
                          Text(
                            eyebrow,
                            style: const TextStyle(
                              color: accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            tagline,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              height: 1.05,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.demo
                                ? 'Sample workspace · Free demo'
                                : 'Connected workspace',
                            style: const TextStyle(color: Colors.black54),
                          ),
                          const SizedBox(height: 24),
                          _Hero(records: records),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Recent activity',
                                  style: TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => setState(() => _tab = 1),
                                child: const Text('View all'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          for (final r in records.take(3))
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _RecordCard(
                                record: r,
                                onTap: () => _open(context, r),
                              ),
                            ),
                        ] else if (_tab == 1) ...[
                          Text(
                            pluralLabel,
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            key: const Key('search'),
                            onChanged: (v) => setState(() => _query = v),
                            decoration: InputDecoration(
                              hintText: 'Search by name or ID',
                              prefixIcon: const Icon(Icons.search),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            children: [
                              FilterChip(
                                label: const Text('All'),
                                selected: _filter == null,
                                onSelected: (_) =>
                                    setState(() => _filter = null),
                              ),
                              for (final s in statuses)
                                FilterChip(
                                  label: Text(s),
                                  selected: _filter == s,
                                  onSelected: (_) =>
                                      setState(() => _filter = s),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (filtered.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(20),
                              child: Text('No matching records.'),
                            ),
                          for (final r in filtered)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _RecordCard(
                                record: r,
                                onTap: () => _open(context, r),
                              ),
                            ),
                        ] else ...[
                          const Text(
                            'Insights',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Calculated from current workspace records',
                            style: TextStyle(color: Colors.black54),
                          ),
                          const SizedBox(height: 22),
                          _Hero(records: records),
                          const SizedBox(height: 24),
                          const Text(
                            'Status breakdown',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          for (final s in statuses)
                            _StatusBar(
                              status: s,
                              count: records.where((r) => r.status == s).length,
                              total: records.length,
                            ),
                          const SizedBox(height: 20),
                          const Text(
                            'Metrics update after a successful action. Sample data is fictional.',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _tab,
              onDestinationSelected: (v) => setState(() => _tab = v),
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'Overview',
                ),
                NavigationDestination(
                  icon: Icon(Icons.list_alt_outlined),
                  label: 'Workspace',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bar_chart_rounded),
                  label: 'Insights',
                ),
              ],
            ),
          );
        },
      );
  void _open(BuildContext context, WorkspaceRecord record) {
    final cubit = context.read<WorkspaceCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: RecordPage(id: record.id),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.records});
  final List<WorkspaceRecord> records;
  @override
  Widget build(BuildContext context) {
    final total = records.fold<int>(0, (n, r) => n + r.value);
    final average = ['match', 'evaluate', 'check'].contains(actionType);
    final metric = average && records.isNotEmpty
        ? total ~/ records.length
        : total;
    final done = records.where((r) => r.status == statusDone).length;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [heroColor, accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  metricLabel,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(heroIcon, color: Colors.white, size: 28),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$metric${['match', 'evaluate'].contains(actionType) ? '%' : ''}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 43,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 18),
          const Divider(color: Colors.white30),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _HeroMetric(
                  label: 'Total records',
                  value: '${records.length}',
                ),
              ),
              Expanded(
                child: _HeroMetric(label: statusDone, value: '$done'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.label, required this.value});
  final String label, value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(
          fontSize: 23,
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
      Text(label, style: const TextStyle(color: Colors.white70)),
    ],
  );
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record, required this.onTap});
  final WorkspaceRecord record;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: .11),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(heroIcon, color: accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    record.subtitle,
                    style: const TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                  const SizedBox(height: 7),
                  _StatusChip(status: record.status),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${record.value}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
                Text(
                  valueLabel,
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final color = status == statusDone
        ? const Color(0xFF087D53)
        : ['Incident', 'Low stock', 'Needs review', 'Due'].contains(status)
        ? const Color(0xFFB45309)
        : accent;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar({
    required this.status,
    required this.count,
    required this.total,
  });
  final String status;
  final int count, total;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(status)),
            Text(
              '$count / $total',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: total == 0 ? 0 : count / total,
          minHeight: 10,
          borderRadius: BorderRadius.circular(8),
          color: accent,
          backgroundColor: accent.withValues(alpha: .12),
        ),
      ],
    ),
  );
}

class RecordPage extends StatefulWidget {
  const RecordPage({required this.id, super.key});
  final String id;
  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  final _input = TextEditingController();
  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<WorkspaceCubit, WorkspaceState>(
    builder: (context, state) {
      final record = state.records.firstWhere((r) => r.id == widget.id);
      final disabled =
          actionType == 'advance' && record.status == 'Delivered' ||
          actionType == 'payment' && record.value == 0;
      return Scaffold(
        appBar: AppBar(title: Text('$itemLabel detail')),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: heroColor,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(heroIcon, color: Colors.white, size: 32),
                    const SizedBox(height: 16),
                    Text(
                      record.id,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      record.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      record.subtitle,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '${record.value} · $valueLabel',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _StatusChip(status: record.status),
              const SizedBox(height: 20),
              const Text(
                'Record information',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(record.detail),
              const SizedBox(height: 24),
              Text(
                actionLabel,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(actionHelp),
              if (actionType != 'advance') ...[
                const SizedBox(height: 14),
                TextField(
                  controller: _input,
                  key: const Key('action-input'),
                  keyboardType:
                      ['stock', 'payment', 'check'].contains(actionType)
                      ? const TextInputType.numberWithOptions(signed: true)
                      : TextInputType.multiline,
                  maxLines: ['match', 'evaluate'].contains(actionType) ? 3 : 1,
                  decoration: const InputDecoration(
                    labelText: 'Enter value',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
              if (state.error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    state.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: state.busy || disabled
                    ? null
                    : () async {
                        final ok = await context.read<WorkspaceCubit>().update(
                          record,
                          _input.text,
                        );
                        if (!context.mounted) return;
                        if (ok) {
                          _input.clear();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Record updated')),
                          );
                        }
                      },
                icon: Icon(
                  state.busy ? Icons.hourglass_top : Icons.check_circle_outline,
                ),
                label: Text(disabled ? 'Action complete' : actionLabel),
              ),
              const SizedBox(height: 14),
              Text(
                'Revision ${record.revision}',
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ),
        ),
      );
    },
  );
}
