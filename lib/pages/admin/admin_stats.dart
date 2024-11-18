import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:klada/components/background.dart';
import 'package:klada/components/colors.dart';
import 'package:klada/components/custom_button.dart';
import 'package:klada/components/custom_scroll_behavior.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class AdminStatsPage extends StatefulWidget {
  const AdminStatsPage({super.key});

  @override
  State<AdminStatsPage> createState() => _AdminStatsPageState();
}

class _AdminStatsPageState extends State<AdminStatsPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late TextEditingController _weekController;
  late TextEditingController _successRateController;
  late TextEditingController _ratioController;

  @override
  void initState() {
    super.initState();
    _weekController = TextEditingController();
    _successRateController = TextEditingController();
    _ratioController = TextEditingController();
  }

  @override
  void dispose() {
    _weekController.dispose();
    _successRateController.dispose();
    _ratioController.dispose();
    super.dispose();
  }

  StreamBuilder<QuerySnapshot> _getData() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('stats').orderBy('week').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
              child: Text(
            'Error: ${snapshot.error}',
            style: const TextStyle(color: Colors.white),
          ));
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
              child: LoadingAnimationWidget.waveDots(
            color: CustomColors.primaryColorDark,
            size: 40,
          ));
        }

        if (!snapshot.hasData) {
          return const Center(
              child: Text(
            'No data available.',
            style: TextStyle(color: Colors.white),
          ));
        }

        final data = snapshot.data!.docs;

        return Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.white),
          child: DataTable(
            columns: const [
              DataColumn(
                  label: Text(
                'Week',
                style: TextStyle(color: Colors.white),
              )),
              DataColumn(
                  label: Text(
                'Success Rate',
                style: TextStyle(color: Colors.white),
              )),
              DataColumn(
                  label: Text(
                'Ratio',
                style: TextStyle(color: Colors.white),
              )),
            ],
            rows: _buildRows(data, context),
          ),
        );
      },
    );
  }

  List<DataRow> _buildRows(
      List<QueryDocumentSnapshot> data, BuildContext context) {
    final List<DataRow> rows = [];

    for (final doc in data) {
      final week = doc['week'].toString();
      final successRate = doc['success_rate'].toString();
      final ratio = doc['ratio'].toString();

      rows.add(
        DataRow(
          cells: [
            DataCell(Text(
              week,
              style: const TextStyle(color: Colors.white),
            )),
            DataCell(
              Text(
                successRate,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            DataCell(Text(
              ratio,
              style: const TextStyle(color: Colors.white),
            )),
          ],
          onLongPress: () {
            _showDeleteDialog(context, week);
          },
        ),
      );
    }

    return rows;
  }

  void _showDeleteDialog(BuildContext context, String week) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deletion'),
          content: const Text('Konfirm'),
          actions: <Widget>[
            TextButton(
              child: const Text('Nemoj brajo, nemoj'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Reshi stat'),
              onPressed: () {
                _deleteStat(week);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddDialog() {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Add Row'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _weekController,
                decoration: const InputDecoration(labelText: 'Week'),
              ),
              TextFormField(
                controller: _successRateController,
                decoration: const InputDecoration(labelText: 'Success Rate'),
              ),
              TextFormField(
                controller: _ratioController,
                decoration: const InputDecoration(labelText: 'Ratio'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                _firestore.collection('stats').add({
                  'week': _weekController.text,
                  'success_rate': _successRateController.text,
                  'ratio': _ratioController.text,
                });
                _weekController.clear();
                _successRateController.clear();
                _ratioController.clear();
                Navigator.of(context).pop();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _deleteStat(String week) async {
    final statsCollection = _firestore.collection('stats');
    final statsQuerySnapshot =
        await statsCollection.where('week', isEqualTo: week).get();

    if (statsQuerySnapshot.docs.isNotEmpty) {
      final statsDoc = statsQuerySnapshot.docs.first;
      final statsRef = statsCollection.doc(statsDoc.id);
      await statsRef.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.secondaryColor,
      body: Stack(
        children: [
          const BackgroundImage(),
          ScrollConfiguration(
            behavior: NoGlowScrollBehavior(),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(
                    height: 40,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "Statistika",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
                            color: Colors.white),
                      ),
                    ),
                  ),
                  _getData(),
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: CustomButton(
                      text: 'Add row',
                      onTap: () {
                        _showAddDialog();
                      },
                    ),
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
