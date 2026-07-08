import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../models/report_model.dart';
import 'reports_provider.dart';

class CopilotState {
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? response;
  final List<Map<String, String>> chatHistory;

  CopilotState({
    this.isLoading = false,
    this.error,
    this.response,
    this.chatHistory = const [],
  });

  CopilotState copyWith({
    bool? isLoading,
    String? error,
    Map<String, dynamic>? response,
    List<Map<String, String>>? chatHistory,
  }) {
    return CopilotState(
      isLoading: isLoading ?? this.isLoading,
      error: error, // overwrite with null or value
      response: response ?? this.response,
      chatHistory: chatHistory ?? this.chatHistory,
    );
  }
}

class CopilotNotifier extends Notifier<CopilotState> {
  @override
  CopilotState build() {
    return CopilotState(
      chatHistory: [{'role': 'assistant', 'text': 'Hello! I am your ClimateGuard Copilot. I can help you monitor physical climate risks, analyze extreme weather impacts, and generate mitigation reports for your assets. Which facility would you like to check today?'}]
    );
  }

  Future<void> sendQuery(String query) async {
    final updatedHistory = List<Map<String, String>>.from(state.chatHistory)
      ..add({'role': 'user', 'text': query});
    
    state = state.copyWith(isLoading: true, error: null, chatHistory: updatedHistory);

    try {
      // Pass the previous history (excluding the query we just added to UI state, or we can pass it all)
      final response = await apiService.askCopilot(query, state.chatHistory);
      
      final aiText = _formatResponse(response);
      
      final finalHistory = List<Map<String, String>>.from(state.chatHistory)
        ..add({'role': 'assistant', 'text': aiText});

      if (query.toLowerCase().contains('report')) {
        final title = query.length > 50 ? '${query.substring(0, 47)}...' : query;
        final report = Report(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: 'Report: $title',
          date: DateTime.now(),
          summary: response['overall_risk_summary'] ?? '',
          keyFindings: (response['key_findings'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
          recommendedActions: (response['recommended_actions'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
          businessImpact: response['business_impact'] ?? '',
          explanation: response['explanation'] ?? '',
        );
        ref.read(reportsProvider.notifier).addReport(report);
        finalHistory.add({'role': 'assistant', 'text': 'I have also saved a detailed report to your Reports tab.'});
      }
        
      state = state.copyWith(isLoading: false, response: response, chatHistory: finalHistory);
    } catch (e) {
      final finalHistory = List<Map<String, String>>.from(state.chatHistory)
        ..add({'role': 'assistant', 'text': 'Sorry, an error occurred: $e'});
      state = state.copyWith(isLoading: false, error: e.toString(), chatHistory: finalHistory);
    }
  }
  
  String _formatResponse(Map<String, dynamic> data) {
    if (data.containsKey('error') && data['error'] != null) {
      return data['error'].toString();
    }
    if (data.containsKey('message') && !data.containsKey('overall_risk_summary')) {
      return data['message'].toString();
    }

    final summary = data['overall_risk_summary'];
    final impact = data['business_impact'];
    final explanation = data['explanation'];
    
    // If it completely missed the schema, just dump it as string
    if (summary == null && impact == null && explanation == null) {
      return data.values.join('\\n');
    }

    final keyFindingsList = data['key_findings'] as List<dynamic>? ?? [];
    final keyFindings = keyFindingsList.isNotEmpty 
        ? keyFindingsList.map((e) => '• $e').join('\\n') 
        : 'None identified.';
        
    final actionsList = data['recommended_actions'] as List<dynamic>? ?? [];
    final actions = actionsList.isNotEmpty 
        ? actionsList.map((e) => '• $e').join('\\n') 
        : 'None suggested.';
    
    return '''**Risk Summary:**
${summary ?? 'N/A'}

**Business Impact:**
${impact ?? 'N/A'}

**Key Findings:**
$keyFindings

**Recommended Actions:**
$actions

**Explanation:**
${explanation ?? 'N/A'}
''';
  }
}

final copilotProvider = NotifierProvider<CopilotNotifier, CopilotState>(CopilotNotifier.new);
