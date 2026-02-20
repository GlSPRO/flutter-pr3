import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../shared/widgets/error_view.dart';
import 'jokes_service.dart';

class JokesScreen extends StatefulWidget {
  const JokesScreen({super.key});

  @override
  State<JokesScreen> createState() => _JokesScreenState();
}

class _JokesScreenState extends State<JokesScreen> {
  final _service = GetIt.instance<JokesService>();

  int _limit = 1;
  Future<List<String>>? _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _future = _service.fetchDadJokes(limit: _limit);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(
            children: [
              const Text('Count:'),
              const SizedBox(width: 12),
              DropdownButton<int>(
                value: _limit,
                items: const [1, 2, 3, 5, 10]
                    .map((v) => DropdownMenuItem(value: v, child: Text('$v')))
                    .toList(),
                onChanged: (v) {
                  if (v == null) return;
                  setState(() {
                    _limit = v;
                  });
                  _load();
                },
              ),
              const Spacer(),
              IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<String>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return ErrorView(
                  message: 'Network error: ${snap.error}',
                  onRetry: _load,
                );
              }
              final jokes = snap.data ?? const [];
              return RefreshIndicator(
                onRefresh: () async => _load(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: jokes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(jokes[i]),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
