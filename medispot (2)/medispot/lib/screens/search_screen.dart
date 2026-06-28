import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'medications_screen.dart';

class SearchScreen extends StatefulWidget {
  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _results = [];
  bool _isLoading = false;
  Timer? _debounce;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (_searchController.text.isNotEmpty) {
        _performSearch(_searchController.text.trim());
      } else {
        setState(() => _results = []);
      }
    });
  }

  Future<void> _performSearch(String query) async {
    if (query.length < 2) {
      setState(() => _results = []);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final medications = await _searchMedications(query);
      final pharmacies = await _searchPharmacies(query);
      final pharmacyChains = await _searchPharmacyChains(query);
      final branches = await _searchBranches(query);

      setState(() {
        _results = _sortResults(
            [...medications, ...pharmacies, ...pharmacyChains, ...branches],
            query);
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showError('Error: ${e.toString()}');
      debugPrint('Search error: $e');
    }
  }

  Future<List<Map<String, dynamic>>> _searchMedications(String query) async {
    final results = <Map<String, dynamic>>[];
    try {
      final meds = await _firestore
          .collection('medications')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(10)
          .get();

      for (var doc in meds.docs) {
        results.add({
          'id': doc.id,
          'name': doc['name'] ?? tr('unknown_medication'),
          'type': 'medication',
          'description': doc['description'] ?? '',
          'sideEffects': doc['sideEffects'] ?? [],
          'brands': doc['brands'] ?? '',
        });
      }
    } catch (e) {
      debugPrint('Error searching medications: $e');
    }
    return results;
  }

  Future<List<Map<String, dynamic>>> _searchPharmacies(String query) async {
    try {
      final snapshot = await _firestore
          .collection('pharmacies')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(10)
          .get();

      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          'name': doc['name'] ?? tr('unknown_pharmacy'),
          'type': 'pharmacy',
          'address': doc['address'] ?? tr('no_address'),
          'phone': doc['phone'] ?? tr('no_phone'),
        };
      }).toList();
    } catch (e) {
      debugPrint('Error searching pharmacies: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _searchPharmacyChains(String query) async {
    try {
      final snapshot = await _firestore
          .collection('pharmacy_chains')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(10)
          .get();

      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          'name': doc['name'] ?? tr('unknown_pharmacy_chain'),
          'type': 'pharmacy_chain',
        };
      }).toList();
    } catch (e) {
      debugPrint('Error searching pharmacy chains: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _searchBranches(String query) async {
    try {
      final snapshot = await _firestore
          .collection('branches')
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(10)
          .get();

      return snapshot.docs.map((doc) {
        return {
          'id': doc.id,
          'name': doc['name'] ?? tr('unknown_branch'),
          'type': 'branch',
          'address': doc['address'] ?? tr('no_address'),
          'phone': doc['phone'] ?? tr('no_phone'),
        };
      }).toList();
    } catch (e) {
      debugPrint('Error searching branches: $e');
      return [];
    }
  }

  List<Map<String, dynamic>> _sortResults(
      List<Map<String, dynamic>> results, String query) {
    results.sort((a, b) {
      final aName = a['name'].toString().toLowerCase();
      final bName = b['name'].toString().toLowerCase();
      final queryLower = query.toLowerCase();

      if (aName == queryLower) return -1;
      if (bName == queryLower) return 1;

      final aStartsWith = aName.startsWith(queryLower);
      final bStartsWith = bName.startsWith(queryLower);
      if (aStartsWith && !bStartsWith) return -1;
      if (!aStartsWith && bStartsWith) return 1;

      return aName.length.compareTo(bName.length);
    });
    return results;
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr('search_title')),
        backgroundColor: const Color(0xFF6A1B9A),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: tr('search_hint'),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF6A1B9A)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide:
                      const BorderSide(color: Color(0xFF6A1B9A), width: 1.5),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _results = []);
                        },
                      )
                    : null,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (value) {
                if (value.isEmpty) setState(() => _results = []);
              },
            ),
          ),
          Expanded(
            child: _buildResultsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsList() {
    if (_isLoading) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFF6A1B9A)));
    }

    if (_results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _searchController.text.isEmpty ? Icons.search : Icons.search_off,
              size: 60,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              _searchController.text.isEmpty
                  ? tr('search_prompt')
                  : tr('no_results'),
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final item = _results[index];
        return _buildResultItem(item);
      },
    );
  }

  Widget _buildResultItem(Map<String, dynamic> item) {
    IconData icon;
    Color iconColor;
    Color bgColor;
    String subtitle = '';

    switch (item['type']) {
      case 'medication':
        icon = Icons.medication;
        iconColor = const Color(0xFF9575CD);
        bgColor = iconColor.withOpacity(0.1);
        subtitle = item['brands'] is String ? item['brands'] : '';
        break;
      case 'pharmacy':
        icon = Icons.local_pharmacy;
        iconColor = const Color(0xFF6A1B9A);
        bgColor = iconColor.withOpacity(0.1);
        subtitle = item['address'] ?? '';
        break;
      case 'pharmacy_chain':
        icon = Icons.store;
        iconColor = const Color(0xFF4A148C);
        bgColor = iconColor.withOpacity(0.1);
        subtitle = tr('pharmacy_chain');
        break;
      case 'branch':
        icon = Icons.location_on;
        iconColor = const Color(0xFF7B1FA2);
        bgColor = iconColor.withOpacity(0.1);
        subtitle = item['address'] ?? '';
        break;
      default:
        icon = Icons.search;
        iconColor = Colors.grey;
        bgColor = Colors.grey.withOpacity(0.1);
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () => _handleItemTap(item),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'],
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleItemTap(Map<String, dynamic> item) {
    switch (item['type']) {
      case 'medication':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DrugDetailScreen(
              medicationId: item['id'],
              medicationData: item,
              categoryId: '',
            ),
          ),
        );
        break;
      case 'pharmacy':
      case 'branch':
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(item['name']),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${tr('address')}: ${item['address']}'),
                  const SizedBox(height: 8),
                  Text('${tr('phone')}: ${item['phone']}'),
                ],
              ),
            ),
            actions: [
              TextButton(
                child: Text(tr('close')),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
        break;
      case 'pharmacy_chain':
        // يمكنك إضافة التنقل إلى صفحة سلسلة الصيدليات هنا
        break;
    }
  }
}
