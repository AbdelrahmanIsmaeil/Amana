import 'package:amana/features/reporting/presentation/widgets/report_list.dart';
import 'package:amana/features/reporting/presentation/widgets/reports_header.dart';
import 'package:amana/features/reporting/presentation/widgets/reports_tabs.dart';
import 'package:flutter/material.dart';

class MyReportsScreen extends StatefulWidget {
  const MyReportsScreen({super.key, this.onReportsTap});
  final void Function()? onReportsTap;

  @override
  State<MyReportsScreen> createState() => _MyReportsScreenState();
}

class _MyReportsScreenState extends State<MyReportsScreen> {
  String selectedTab = 'reports';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReportsHeader(),
                SizedBox(height: 30),
                ReportsTabs(
                  onChanged: (value) {
                    setState(() {
                      selectedTab = value;
                    });
                  },
                ),
                SizedBox(height: 25),
                ReportList(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}