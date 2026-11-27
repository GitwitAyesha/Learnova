
import 'package:flutter/material.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/models/student_resource_model.dart';
import 'package:learnova/data/repositories/student_repository_impl.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';

import 'student_my_resources_screen.dart';

class StudentResourceCheckoutScreen extends StatefulWidget {
 final StudentResourceModel resource;

 const StudentResourceCheckoutScreen({
  super.key,
  required this.resource,
 });

 @override
 State<StudentResourceCheckoutScreen> createState() =>
     _StudentResourceCheckoutScreenState();
}

class _StudentResourceCheckoutScreenState
    extends State<StudentResourceCheckoutScreen> {
 final StudentRepositoryImpl repository =
 StudentRepositoryImpl();

 bool isSubmitting = false;

 Future<void> placeOrder() async {
  if (isSubmitting) return;

  final listingId = widget.resource.listingId;

  if (listingId == null) {
   StudentUi.message(
    context,
    'Invalid listing ID.',
   );
   return;
  }

  setState(() {
   isSubmitting = true;
  });

  try {
   final order = await repository.createOrder(listingId);

   if (!mounted) return;

   await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
     title: const Text('Order created'),
     content: Text(
      'Order #${order['id']} was saved.\n\n'
          'Status: ${order['status']}\n\n'
          'No payment has been processed. '
          'This resource is not yet purchased.',
     ),
     actions: [
      TextButton(
       onPressed: () {
        Navigator.pop(dialogContext);
       },
       child: const Text('OK'),
      ),
     ],
    ),
   );

   if (!mounted) return;

   Navigator.pushReplacement(
    context,
    MaterialPageRoute(
     builder: (_) => const StudentMyResourcesScreen(),
    ),
   );
  } catch (error) {
   if (!mounted) return;

   StudentUi.message(
    context,
    error.toString().replaceFirst('Exception: ', ''),
   );
  } finally {
   if (mounted) {
    setState(() {
     isSubmitting = false;
    });
   }
  }
 }

 @override
 Widget build(BuildContext context) {
  final resource = widget.resource;

  return Scaffold(
   backgroundColor: AppColors.background,

   appBar: AppBar(
    backgroundColor: AppColors.background,
    title: const Text('Place order'),
   ),

   body: SafeArea(
    child: Column(
     children: [
      Expanded(
       child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
         StudentUi.title('Order summary'),

         const SizedBox(height: 16),

         Container(
          padding: const EdgeInsets.all(18),
          decoration: StudentUi.card(),
          child: Column(
           crossAxisAlignment:
           CrossAxisAlignment.start,
           children: [
            Text(
             resource.title,
             style: const TextStyle(
              color: AppColors.dark,
              fontWeight: FontWeight.bold,
              fontSize: 16,
             ),
            ),

            const SizedBox(height: 10),

            StudentUi.subtitle(resource.type),

            const SizedBox(height: 18),

            StudentUi.detail(
             'Listing ID',
             resource.id,
            ),

            StudentUi.detail(
             'Resource price',
             'PKR ${resource.price}',
            ),

            StudentUi.detail(
             'Payment',
             'Not configured',
            ),

            const Divider(),

            StudentUi.detail(
             'Listed price',
             'PKR ${resource.price}',
            ),
           ],
          ),
         ),

         const SizedBox(height: 18),

         Container(
          padding: const EdgeInsets.all(16),
          decoration: StudentUi.card(),
          child: const Text(
           'This action creates an unpaid order '
               'in your Learnova account. '
               'No money will be charged and '
               'no resource download will be unlocked.',
           style: TextStyle(
            color: AppColors.textSecondary,
            height: 1.5,
           ),
          ),
         ),
        ],
       ),
      ),

      Container(
       padding: const EdgeInsets.all(16),
       color: AppColors.white,
       child: SizedBox(
        height: 48,
        width: double.infinity,
        child: ElevatedButton(
         onPressed:
         isSubmitting ? null : placeOrder,
         style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
         ),
         child: isSubmitting
             ? const CircularProgressIndicator(
          color: AppColors.white,
         )
             : const Text('Create unpaid order'),
        ),
       ),
      ),
     ],
    ),
   ),
  );
 }
}
