import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/hike.dart';
import '../db/hike_dao.dart';
import '../db/observation_dao.dart';
import '../models/observation.dart';
import 'hike_form_screen.dart';

class HikeDetailScreen extends StatefulWidget {
  final Hike hike;
  const HikeDetailScreen({super.key, required this.hike});

  @override
  State<HikeDetailScreen> createState() => _HikeDetailScreenState();
}

class _HikeDetailScreenState extends State<HikeDetailScreen> {
  final _obsDao = ObservationDao();
  final _hikeDao = HikeDao();

  late Hike _hike;
  List<Observation> _obs = [];

  @override
  void initState() {
    super.initState();
    _hike = widget.hike;
    _loadObs();
  }

  Future<void> _loadObs() async {
    final data = await _obsDao.getByHike(_hike.id!);
    setState(() {
      _obs = data;
    });
  }

  Future<void> _reloadHike() async {
    final fresh = await _hikeDao.getHikeById(_hike.id!);
    if (fresh != null) {
      setState(() {
        _hike = fresh;
      });
    }
  }

  // open map
  Future<void> _openMap() async {
    final query = Uri.encodeComponent(_hike.location);
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open map')),
      );
    }
  }

  Future<void> _openObsForm({Observation? obs}) async {
    final contentCtrl = TextEditingController(text: obs?.content ?? '');
    final noteCtrl = TextEditingController(text: obs?.note ?? '');
    String time = obs?.time ?? DateTime.now().toIso8601String();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(obs == null ? 'Add Observation' : 'Edit Observation'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: contentCtrl,
              decoration: const InputDecoration(labelText: 'Content *'),
            ),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            const SizedBox(height: 8),
            Text(
              'Time: $time',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (contentCtrl.text.trim().isEmpty) return;

              final model = Observation(
                id: obs?.id,
                hikeId: _hike.id!,
                content: contentCtrl.text.trim(),
                time: time,
                note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
              );

              if (obs == null) {
                await _obsDao.insertObservation(model);
              } else {
                await _obsDao.updateObservation(model);
              }
              if (mounted) Navigator.pop(context);
              _loadObs();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteObs(int id) async {
    await _obsDao.deleteObservation(id);
    _loadObs();
  }

  Future<void> _editHike() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HikeFormScreen(hike: _hike)),
    );
    await _reloadHike();
    await _loadObs();
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.green.shade700),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final h = _hike;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hike Details'),
        actions: [
          IconButton(
            onPressed: _editHike,
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Hike',
          )
        ],
      ),
      body: Column(
        children: [
          // scrollable top section
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hike Info Card
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            h.name,
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Chip(
                                label: Text(h.difficulty),
                                avatar: const Icon(Icons.flag, size: 16),
                              ),
                              if (h.weather != null && h.weather!.isNotEmpty)
                                Chip(
                                  label: Text(h.weather!),
                                  avatar: const Icon(Icons.cloud, size: 16),
                                ),
                              Chip(
                                label: Text(h.hasParking ? 'Parking available' : 'No parking'),
                                avatar: const Icon(Icons.local_parking, size: 16),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _infoRow(Icons.place, 'Location', h.location),
                          _infoRow(Icons.calendar_today, 'Date', h.date),
                          _infoRow(Icons.straighten, 'Length', '${h.lengthKm} km'),
                          if (h.groupSize != null)
                            _infoRow(Icons.groups, 'Group size', '${h.groupSize}'),
                          if (h.description != null && h.description!.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            const Text(
                              'Description',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              h.description!,
                              style: const TextStyle(color: Colors.black87),
                            ),
                          ],
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: _openMap,
                              icon: const Icon(Icons.map),
                              label: const Text('View on Map'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Observations
                  Row(
                    children: [
                      const Text(
                        'Observations',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => _openObsForm(),
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: 'Add Observation',
                      )
                    ],
                  ),

                  const SizedBox(height: 6),

                  if (_obs.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: const Text(
                        'No observations yet',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  else
                    Column(
                      children: _obs.map((o) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            title: Text(
                              o.content,
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  o.time,
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                                if (o.note != null && o.note!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(o.note!),
                                ]
                              ],
                            ),
                            trailing: PopupMenuButton(
                              itemBuilder: (_) => const [
                                PopupMenuItem(value: 'edit', child: Text('Edit')),
                                PopupMenuItem(value: 'del', child: Text('Delete')),
                              ],
                              onSelected: (val) {
                                if (val == 'edit') {
                                  _openObsForm(obs: o);
                                } else if (val == 'del') {
                                  _deleteObs(o.id!);
                                }
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
