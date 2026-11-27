
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/models/student_resource_model.dart';
import 'package:learnova/data/repositories/student_repository_impl.dart';
import 'package:learnova/presentation/controllers/student_controller.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';

import 'student_marketplace_screen.dart';

class StudentMyResourcesScreen extends StatefulWidget {
 const StudentMyResourcesScreen({super.key});

 @override
 State<StudentMyResourcesScreen> createState() =>
     _StudentMyResourcesScreenState();
}

class _StudentMyResourcesScreenState
    extends State<StudentMyResourcesScreen> {
 final StudentRepositoryImpl repository =
 StudentRepositoryImpl();

 final StudentController studentController =
 Get.find<StudentController>();

 List<Map<String, dynamic>> orders = [];

 bool isLoading = true;
 String errorMessage = '';

 @override
 void initState() {
  super.initState();
  loadOrders();
 }

 Future<void> loadOrders() async {
  setState(() {
   isLoading = true;
   errorMessage = '';
  });

  try {
   final response = await repository.getOrders();

   if (!mounted) return;

   setState(() {
    orders = response;
   });
  } catch (error) {
   if (!mounted) return;

   setState(() {
    errorMessage = error
        .toString()
        .replaceFirst('Exception: ', '');
   });
  } finally {
   if (mounted) {
    setState(() {
     isLoading = false;
    });
   }
  }
 }

 StudentResourceModel? findResource(int listingId) {
  for (final resource in studentController.resources) {
   if (resource.listingId == listingId) {
    return resource;
   }
  }

  return null;
 }

 Widget buildOrderCard(Map<String, dynamic> order) {
  final id = order['id'].toString();
  final listingId =
      int.tryParse(order['listing_id'].toString()) ?? 0;
  final status = order['status']?.toString() ?? 'unknown';

  final resource = findResource(listingId);

  return Container(
   margin: const EdgeInsets.only(bottom: 12),
   padding: const EdgeInsets.all(16),
   decoration: StudentUi.card(),
   child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
     Row(
      children: [
       Expanded(
        child: Text(
         resource?.title ?? 'Listing #$listingId',
         style: const TextStyle(
          color: AppColors.dark,
          fontSize: 14,
          fontWeight: FontWeight.bold,
         ),
        ),
       ),

       StudentUi.pill(
        status.toUpperCase(),
        color: AppColors.studentYellowLight,
       ),
      ],
     ),

     const SizedBox(height: 14),

     StudentUi.detail('Order ID', id),

     StudentUi.detail(
      'Listing ID',
      listingId.toString(),
     ),

     if (resource != null)
      StudentUi.detail(
       'Listed price',
       'PKR ${resource.price}',
      ),

     const SizedBox(height: 8),

     StudentUi.subtitle(
      status.toLowerCase() == 'unpaid'
          ? 'Payment pending. No files are unlocked.'
          : 'Order status returned by the server: $status',
     ),
    ],
   ),
  );
 }

 @override
 Widget build(BuildContext context) {
  return Scaffold(
   backgroundColor: AppColors.background,

   appBar: AppBar(
    backgroundColor: AppColors.background,
    title: const Text('My resources'),
   ),

   body: SafeArea(
    child: RefreshIndicator(
     onRefresh: loadOrders,
     child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(18),
      children: [
       StudentUi.title('My marketplace orders'),

       const SizedBox(height: 8),

       StudentUi.subtitle(
        'Orders placed using your Learnova account.',
       ),

       const SizedBox(height: 20),

       if (isLoading)
        const Center(
         child: CircularProgressIndicator(
          color: AppColors.primary,
         ),
        )
       else if (errorMessage.isNotEmpty)
        Column(
         children: [
          Text(errorMessage),
          TextButton(
           onPressed: loadOrders,
           child: const Text('Retry'),
          ),
         ],
        )
       else if (orders.isEmpty)
         Container(
          padding: const EdgeInsets.all(20),
          decoration: StudentUi.card(),
          child: Column(
           children: [
            StudentUi.subtitle(
             'You have not placed any orders yet.',
            ),

            const SizedBox(height: 15),

            Row(
             children: [
              StudentUi.button(
               'Browse marketplace',
                   () {
                Navigator.push(
                 context,
                 MaterialPageRoute(
                  builder: (_) =>
                  const StudentMarketplaceScreen(),
                 ),
                );
               },
              ),
             ],
            ),
           ],
          ),
         )
        else
         ...orders.map(buildOrderCard),

       const SizedBox(height: 20),

       StudentUi.subtitle(
        'Verified purchases and downloadable files '
            'will appear here after payment and file '
            'delivery are implemented.',
       ),
      ],
     ),
    ),
   ),
  );
 }
}
