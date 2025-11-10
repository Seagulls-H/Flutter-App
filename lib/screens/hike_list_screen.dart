import 'package:flutter/material.dart';
import '../db/hike_dao.dart';
import '../models/hike.dart';
import 'hike_form_screen.dart';
import 'hike_detail_screen.dart';

class HikeListScreen extends StatefulWidget {
  const HikeListScreen({super.key});

  @override
  State<HikeListScreen> createState() => _HikeListScreenState();
}

class _HikeListScreenState extends State<HikeListScreen> {
  final HikeDao _dao = HikeDao();
  List<Hike> _hikes = [];
  String _keyword = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadHikes();
  }

  Future<void> _loadHikes() async {
    setState(() {
      _isLoading = true;
    });
    final data = await _dao.getAllHikes(keyword: _keyword);
    setState(() {
      _hikes = data;
      _isLoading = false;
    });
  }

  void _openForm({Hike? hike}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HikeFormScreen(hike: hike)),
    );
    _loadHikes();
  }

  void _openDetail(Hike hike) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => HikeDetailScreen(hike: hike)),
    );
    _loadHikes();
  }

  void _deleteHike(int id) async {
    await _dao.deleteHike(id);
    _loadHikes();
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        decoration: const InputDecoration(
          hintText: 'Search hikes...',
          prefixIcon: Icon(Icons.search),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        ),
        onChanged: (val) {
          _keyword = val;
          _loadHikes();
        },
      ),
    );
  }

  Widget _buildHikeItem(Hike h) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 1,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        onTap: () => _openDetail(h),
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: Colors.green.withOpacity(.12),
          child: const Icon(Icons.terrain, color: Colors.green),
        ),
        title: Text(
          h.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 3),
            Row(
              children: [
                const Icon(Icons.place, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    h.location,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                const Icon(Icons.calendar_month, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  h.date,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'del', child: Text('Delete')),
          ],
          onSelected: (val) {
            if (val == 'edit') {
              _openForm(hike: h);
            } else if (val == 'del') {
              _deleteHike(h.id!);
            }
          },
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.landscape_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            const Text(
              'No hikes yet',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap the + button to add your first hike.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F5F7),
      appBar: AppBar(
        title: const Text('M-Hike'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            tooltip: 'Delete all',
            onPressed: () async {
              await _dao.deleteAllHikes();
              _loadHikes();
            },
          )
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadHikes,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _hikes.isEmpty
                  ? _buildEmpty()
                  : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: _hikes.length,
                itemBuilder: (context, index) {
                  final h = _hikes[index];
                  return _buildHikeItem(h);
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}
