import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  StreamBuilder<QuerySnapshot> _getData() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('stats').orderBy('week').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
              
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: LoadingAnimationWidget.beat(
              color: Colors.black,
              size: 40,
            )
          );
        }

        if (!snapshot.hasData) {
          return const Center(child: Text('No data available.'));
        }

        final data = snapshot.data!.docs;

        return DataTable(
          columns: const [
            DataColumn(label: Text('Week')),
            DataColumn(label: Text('Success Rate')),
            DataColumn(label: Text('Ratio')),
          ],
          rows: _buildRows(data, context),
        );
      },
    );
  }

  List<DataRow> _buildRows(List<QueryDocumentSnapshot> data, BuildContext context) {
    final List<DataRow> rows = [];

    for (final doc in data) {
      final week = doc['week'].toString();
      final successRate = doc['success_rate'].toString();
      final ratio = doc['ratio'].toString();

      rows.add(
        DataRow(
          cells: [
            DataCell(Text(week)),
            DataCell(Text(successRate)),
            DataCell(Text(ratio)),
          ]
        ),
      );
    }

    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 40,),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text("Statistika", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),),
            ),
          ),
          _getData(),
        ],
      ),
    );
  }
}