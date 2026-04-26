import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/concern.dart';

final aiServiceProvider = Provider((ref) => AIService());

class AIService {
  /// Simulates AI-powered Auto-Routing / Categorization
  Future<Map<String, dynamic>> analyzeConcern(String description) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    final text = description.toLowerCase();

    // Dito natin kukunin yung professional chatbot response
    final professionalResponse = getChatbotResponse(description);

    ConcernCategory category = ConcernCategory.academic;
    String targetOffice = "DEAN'S OFFICE";
    int score = 0;

    final financialKeywords = ['tuition', 'refund', 'payment', 'balance', 'fee', 'bayad', 'pondo', 'billing', 'account'];
    final welfareKeywords = ['id', 'replacement', 'lost', 'uniform', 'scholar', 'scholarship', 'mental', 'guidance', 'osa'];
    final academicKeywords = ['grade', 'marka', 'equivalent', 'tor', 'transcript', 'shifting', 'overload', 'subject', 'professor'];

    if (welfareKeywords.any((word) => text.contains(word))) {
      category = ConcernCategory.welfare;
      targetOffice = "STUDENT AFFAIRS";
      score = 2;
    } else if (financialKeywords.any((word) => text.contains(word))) {
      category = ConcernCategory.financial;
      targetOffice = "FINANCE OFFICE";
      score = 2;
    } else if (academicKeywords.any((word) => text.contains(word))) {
      category = ConcernCategory.academic;
      targetOffice = "DEAN'S OFFICE";
      score = 2;
    }

    return {
      'category': category,
      'department': targetOffice,
      'confidence': score > 0 ? "92%" : "65%",
      'suggestedSolution': professionalResponse, // Gagamitin ito sa chat
      'ai_summary': 'Automatically routed to $targetOffice based on content analysis.'
    };
  }

  /// Professional Chatbot logic with specific answers for the students
  String getChatbotResponse(String message) {
    final text = message.toLowerCase();

    if (text.contains('tor') || text.contains('transcript')) {
      return "Para sa pag-request ng Transcript of Records (TOR):\n\n"
             "1. Pumunta sa Registrar's Office.\n"
             "2. Sagutan ang Request Form.\n"
             "3. Magbayad ng kaukulang processing fee sa Cashier.\n"
             "4. Maghintay ng 3-5 working days para sa release.\n\n"
             "Tandaan: Siguraduhing cleared ka sa lahat ng accountabilities bago mag-request.";
    } 
    
    if (text.contains('scholarship') || text.contains('tes') || text.contains('tdp')) {
      return "Ang Global Reciprocal Colleges ay nag-aalok ng iba't ibang scholarship gaya ng TES at TDP. \n\n"
             "Para mag-apply:\n"
             "• Bisitahin ang Office of Student Affairs (OSA).\n"
             "• Dalhin ang iyong latest Form 138 (Grades) at ITR ng magulang.\n"
             "• Siguraduhing pasok ang iyong GWA sa required maintaining grade.";
    }

    if (text.contains('enrollment') || text.contains('requirement')) {
      return "Ang mga pangunahing requirements para sa enrollment ay:\n"
             "• Original Report Card (Form 138)\n"
             "• PSA Birth Certificate\n"
             "• Good Moral Certificate\n"
             "• 2x2 Pictures (White Background)\n\n"
             "Maaari kayong mag-enroll direct sa ating Registrar's Office o via online portal.";
    }

    if (text.contains('id') || text.contains('replacement')) {
      return "Para sa ID concerns (Lost o Replacement):\n"
             "1. Kumuha ng 'Request for ID Replacement' sa OSA.\n"
             "2. Kung nawala, magsumite ng Affidavit of Loss.\n"
             "3. Magbayad ng replacement fee sa Cashier.\n"
             "4. Ipakita ang resibo sa ID station para sa bagong ID.";
    }

    if (text.contains('bayad') || text.contains('tuition') || text.contains('payment')) {
      return "Maaari kayong magbayad ng tuition sa pamamagitan ng:\n"
             "• Cashier (On-campus)\n"
             "• GCash (via Student Portal Reference)\n"
             "• Bank Transfer (Landbank)\n\n"
             "Para sa inyong balance, i-check ang 'Financial' tab sa inyong student account.";
    }

    if (text.contains('grade') || text.contains('marka')) {
      return "Kung may katanungan tungkol sa inyong grado, mangyaring makipag-ugnayan agad sa inyong Professor. Kung kailangan ng formal evaluation, maaari kayong pumunta sa Dean's Office ng inyong departamento.";
    }

    return "Salamat sa iyong mensahe. Ako ang iyong AI Assistant at handa akong tumulong sa mga generic na tanong tungkol sa paaralan.\n\n"
           "Kung ang iyong concern ay nangangailangan ng agarang aksyon mula sa staff, maaari kang mag-file ng formal concern sa 'Submit Concern' section.";
  }
}
