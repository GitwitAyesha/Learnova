
import 'package:flutter/material.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/repositories/student_repository_impl.dart';

class StudentAiScreen extends StatefulWidget {
 const StudentAiScreen({super.key});

 @override
 State<StudentAiScreen> createState() =>
     _StudentAiScreenState();
}

class _StudentAiScreenState extends State<StudentAiScreen> {
 final StudentRepositoryImpl repository =
 StudentRepositoryImpl();

 final TextEditingController messageController =
 TextEditingController();

 final ScrollController scrollController =
 ScrollController();

 final List<Map<String, String>> messages = [];

 bool isSending = false;

 // SEND REAL MESSAGE TO FASTAPI
 Future<void> sendMessage([String? suggestedMessage]) async {
  final message =
  (suggestedMessage ?? messageController.text).trim();

  if (message.isEmpty || isSending) return;

  if (message.length > 2000) {
   ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
     content: Text(
      'Message cannot exceed 2000 characters',
     ),
    ),
   );
   return;
  }

  setState(() {
   messages.add({
    'role': 'user',
    'content': message,
   });
   isSending = true;
  });

  messageController.clear();
  scrollToBottom();

  try {
   // Existing repository sends JWT-authenticated request.
   final dynamic response =
   await repository.sendAiMessage(message);

   String reply = '';

   if (response is String) {
    reply = response;
   } else if (response is Map) {
    reply = response['reply']?.toString() ?? '';
   } else {
    reply = response?.toString() ?? '';
   }

   if (!mounted) return;

   setState(() {
    messages.add({
     'role': 'assistant',
     'content': reply.trim().isEmpty
         ? 'The assistant returned an empty response.'
         : reply,
    });
   });
  } catch (error) {
   if (!mounted) return;

   final errorText =
   error.toString().replaceFirst('Exception: ', '');

   setState(() {
    messages.add({
     'role': 'error',
     'content': errorText,
    });
   });
  } finally {
   if (mounted) {
    setState(() {
     isSending = false;
    });
    scrollToBottom();
   }
  }
 }

 void scrollToBottom() {
  WidgetsBinding.instance.addPostFrameCallback((_) {
   if (!mounted || !scrollController.hasClients) return;

   scrollController.animateTo(
    scrollController.position.maxScrollExtent,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
   );
  });
 }

 // SUGGESTED PROMPT CARD
 Widget suggestionCard(String title, IconData icon) {
  return InkWell(
   onTap: () => sendMessage(title),
   borderRadius: BorderRadius.circular(14),
   child: Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
     color: AppColors.white,
     borderRadius: BorderRadius.circular(14),
     border: Border.all(
      color: AppColors.border,
     ),
    ),
    child: Row(
     children: [
      Icon(
       icon,
       color: AppColors.primary,
       size: 21,
      ),
      const SizedBox(width: 12),
      Expanded(
       child: Text(
        title,
        style: const TextStyle(
         color: AppColors.dark,
         fontSize: 13,
         fontWeight: FontWeight.w600,
        ),
       ),
      ),
      const Icon(
       Icons.arrow_forward_ios,
       size: 13,
       color: AppColors.textSecondary,
      ),
     ],
    ),
   ),
  );
 }

 // CHAT MESSAGE BUBBLE
 Widget messageBubble(Map<String, String> message) {
  final role = message['role'] ?? '';
  final content = message['content'] ?? '';

  final isUser = role == 'user';
  final isError = role == 'error';

  return Padding(
   padding: const EdgeInsets.only(bottom: 14),
   child: Row(
    mainAxisAlignment: isUser
        ? MainAxisAlignment.end
        : MainAxisAlignment.start,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
     if (!isUser) ...[
      CircleAvatar(
       radius: 17,
       backgroundColor:
       AppColors.primary.withValues(alpha: 0.12),
       child: const Icon(
        Icons.auto_awesome,
        size: 17,
        color: AppColors.primary,
       ),
      ),
      const SizedBox(width: 9),
     ],
     Flexible(
      child: Container(
       padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 12,
       ),
       decoration: BoxDecoration(
        color: isUser
            ? AppColors.primary
            : isError
            ? const Color(0xFFFFE8E8)
            : AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: isUser
            ? null
            : Border.all(
         color: AppColors.border,
        ),
       ),
       child: Text(
        content,
        style: TextStyle(
         fontSize: 13,
         height: 1.5,
         color: isUser
             ? AppColors.white
             : isError
             ? Colors.red.shade700
             : AppColors.dark,
        ),
       ),
      ),
     ),
    ],
   ),
  );
 }

 // INITIAL WELCOME SCREEN
 Widget welcomeSection() {
  return Padding(
   padding: const EdgeInsets.all(18),
   child: Column(
    children: [
     const SizedBox(height: 45),

     Container(
      height: 70,
      width: 70,
      decoration: BoxDecoration(
       color:
       AppColors.primary.withValues(alpha: 0.10),
       borderRadius: BorderRadius.circular(22),
      ),
      child: const Icon(
       Icons.auto_awesome,
       size: 35,
       color: AppColors.primary,
      ),
     ),

     const SizedBox(height: 20),

     const Text(
      'How can I help you learn?',
      textAlign: TextAlign.center,
      style: TextStyle(
       color: AppColors.dark,
       fontSize: 21,
       fontWeight: FontWeight.bold,
      ),
     ),

     const SizedBox(height: 10),

     const Text(
      'Ask questions, understand concepts, '
          'or create your study plan.',
      textAlign: TextAlign.center,
      style: TextStyle(
       color: AppColors.textSecondary,
       fontSize: 13,
       height: 1.5,
      ),
     ),

     const SizedBox(height: 30),

     suggestionCard(
      'Create a Flutter learning roadmap',
      Icons.menu_book_outlined,
     ),

     const SizedBox(height: 10),

     suggestionCard(
      'Explain GetX state management',
      Icons.code,
     ),

     const SizedBox(height: 10),

     suggestionCard(
      'Help me prepare for my exams',
      Icons.school_outlined,
     ),
    ],
   ),
  );
 }

 // MESSAGE TEXT FIELD
 Widget inputSection() {
  return Container(
   padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
   decoration: const BoxDecoration(
    color: AppColors.white,
    border: Border(
     top: BorderSide(color: AppColors.border),
    ),
   ),
   child: SafeArea(
    top: false,
    child: Row(
     children: [
      Expanded(
       child: TextField(
        controller: messageController,
        minLines: 1,
        maxLines: 4,
        maxLength: 2000,
        textCapitalization:
        TextCapitalization.sentences,
        decoration: InputDecoration(
         hintText: 'Ask Learnova AI...',
         counterText: '',
         filled: true,
         fillColor: AppColors.background,
         contentPadding:
         const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 12,
         ),
         border: OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(15),
          borderSide: BorderSide.none,
         ),
        ),
       ),
      ),

      const SizedBox(width: 10),

      InkWell(
       onTap: isSending ? null : sendMessage,
       borderRadius: BorderRadius.circular(14),
       child: Container(
        height: 46,
        width: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
         color: isSending
             ? AppColors.textSecondary
             : AppColors.primary,
         borderRadius:
         BorderRadius.circular(14),
        ),
        child: isSending
            ? const SizedBox(
         height: 20,
         width: 20,
         child: CircularProgressIndicator(
          color: Colors.white,
          strokeWidth: 2,
         ),
        )
            : const Icon(
         Icons.send_rounded,
         color: Colors.white,
         size: 21,
        ),
       ),
      ),
     ],
    ),
   ),
  );
 }

 @override
 void dispose() {
  messageController.dispose();
  scrollController.dispose();
  super.dispose();
 }

 @override
 Widget build(BuildContext context) {
  return Container(
   color: AppColors.background,
   child: SafeArea(
    child: Column(
     children: [
      // HEADER
      Container(
       padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 15,
       ),
       decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(
         bottom:
         BorderSide(color: AppColors.border),
        ),
       ),
       child: const Row(
        children: [
         Icon(
          Icons.auto_awesome,
          color: AppColors.primary,
          size: 25,
         ),
         SizedBox(width: 10),
         Text(
          'Learnova AI',
          style: TextStyle(
           fontSize: 19,
           fontWeight: FontWeight.bold,
           color: AppColors.dark,
          ),
         ),
        ],
       ),
      ),

      // CHAT BODY
      Expanded(
       child: messages.isEmpty
           ? SingleChildScrollView(
        child: welcomeSection(),
       )
           : ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: messages.length,
        itemBuilder: (context, index) {
         return messageBubble(
          messages[index],
         );
        },
       ),
      ),

      // INPUT
      inputSection(),
     ],
    ),
   ),
  );
 }
}
