import 'package:flutter/material.dart';
import '../models/hike.dart';
import '../db/hike_dao.dart';

class HikeFormScreen extends StatefulWidget {
  final Hike? hike;
  const HikeFormScreen({super.key, this.hike});

  @override
  State<HikeFormScreen> createState() => _HikeFormScreenState();
}

class _HikeFormScreenState extends State<HikeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dao = HikeDao();

  final _nameCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _lengthCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _groupCtrl = TextEditingController();

  String _date = '';
  bool _hasParking = false;
  String _difficulty = 'Easy';

  final List<String> _weatherOptions = [
    'Sunny',
    'Cloudy',
    'Rainy',
    'Storm',
    'Snow'
  ];
  String? _selectedWeather;

  @override
  void initState() {
    super.initState();
    final h = widget.hike;
    if (h != null) {
      _nameCtrl.text = h.name;
      _locationCtrl.text = h.location;
      _date = h.date;
      _hasParking = h.hasParking;
      _lengthCtrl.text = h.lengthKm.toString();
      _difficulty = h.difficulty;
      _descCtrl.text = h.description ?? '';
      _selectedWeather = h.weather;
      _groupCtrl.text = h.groupSize?.toString() ?? '';
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: now,
    );
    if (picked != null) {
      setState(() {
        _date = picked.toIso8601String().split('T').first;
      });
    }
  }

  void _save() async {
    if (_formKey.currentState!.validate()) {
      final hike = Hike(
        id: widget.hike?.id,
        name: _nameCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        date: _date,
        hasParking: _hasParking,
        lengthKm: double.parse(_lengthCtrl.text.trim()),
        difficulty: _difficulty,
        description:
        _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        weather: _selectedWeather,
        groupSize: _groupCtrl.text.trim().isEmpty
            ? null
            : int.parse(_groupCtrl.text.trim()),
      );

      if (widget.hike == null) {
        await _dao.insertHike(hike);
      } else {
        await _dao.updateHike(hike);
      }

      if (mounted) Navigator.pop(context);
    }
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.hike != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Hike' : 'Add Hike'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // card 1: basic info
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                elevation: 1.5,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle('Basic Information'),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Hike name *',
                          prefixIcon: Icon(Icons.landscape),
                        ),
                        validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _locationCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Location *',
                          prefixIcon: Icon(Icons.place_outlined),
                        ),
                        validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border:
                                Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.calendar_today, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _date.isEmpty
                                          ? 'No date selected'
                                          : _date,
                                      style: TextStyle(
                                        color: _date.isEmpty
                                            ? Colors.grey
                                            : Colors.black,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          TextButton(
                            onPressed: _pickDate,
                            child: const Text('Pick date'),
                          )
                        ],
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        title: const Text('Has parking'),
                        value: _hasParking,
                        onChanged: (val) => setState(() => _hasParking = val),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // card 2: hike metrics
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                elevation: 1.5,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle('Route'),
                      TextFormField(
                        controller: _lengthCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Length (km) *',
                          prefixIcon: Icon(Icons.straighten),
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Required';
                          }
                          if (double.tryParse(v) == null) {
                            return 'Enter a number';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField(
                        value: _difficulty,
                        items: const [
                          DropdownMenuItem(value: 'Easy', child: Text('Easy')),
                          DropdownMenuItem(
                              value: 'Medium', child: Text('Medium')),
                          DropdownMenuItem(value: 'Hard', child: Text('Hard')),
                        ],
                        onChanged: (val) =>
                            setState(() => _difficulty = val!),
                        decoration: const InputDecoration(
                          labelText: 'Difficulty *',
                          prefixIcon: Icon(Icons.flag_outlined),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedWeather,
                        decoration: const InputDecoration(
                          labelText: 'Weather',
                          prefixIcon: Icon(Icons.cloud_outlined),
                        ),
                        items: _weatherOptions
                            .map((w) =>
                            DropdownMenuItem(value: w, child: Text(w)))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedWeather = val;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _groupCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Group size (custom)',
                          prefixIcon: Icon(Icons.groups_2_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // card 3: description
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                elevation: 1.5,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _sectionTitle('Additional notes'),
                      TextFormField(
                        controller: _descCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          alignLabelWithHint: true,
                        ),
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.04),
              blurRadius: 6,
              offset: const Offset(0, -1),
            )
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () {
            if (_date.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Please pick a date')),
              );
              return;
            }
            _save();
          },
          icon: const Icon(Icons.check),
          label: Text(isEdit ? 'Update' : 'Save hike'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
    );
  }
}
