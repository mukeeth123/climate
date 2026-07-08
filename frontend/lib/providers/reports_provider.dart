import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/report_model.dart';

class ReportsNotifier extends Notifier<List<Report>> {
  @override
  List<Report> build() {
    return [];
  }

  void addReport(Report report) {
    state = [report, ...state];
  }
}

final reportsProvider = NotifierProvider<ReportsNotifier, List<Report>>(ReportsNotifier.new);
