
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/data/models/student_resource_model.dart';
import 'package:learnova/presentation/controllers/student_controller.dart';
import 'package:learnova/presentation/widgets/student_ui.dart';

import 'student_resource_details_screen.dart';
import 'student_my_resources_screen.dart';

class StudentMarketplaceScreen extends StatefulWidget {
 const StudentMarketplaceScreen({super.key});

 @override
 State<StudentMarketplaceScreen> createState() =>
     _StudentMarketplaceScreenState();
}

class _StudentMarketplaceScreenState
    extends State<StudentMarketplaceScreen> {
 final StudentController controller =
 Get.find<StudentController>();

 final searchController = TextEditingController();

 String selectedCategory = 'All';

 final categories = [
  'All',
  'Notes',
  'Study Guide',
  'UI Template',
  'Starter Project',
 ];

 @override
 void dispose() {
  searchController.dispose();
  super.dispose();
 }

 Future<void> refreshResources() async {
  await controller.loadResources();
 }

 void openResource(StudentResourceModel resource) {
  Navigator.push(
   context,
   MaterialPageRoute(
    builder: (_) => StudentResourceDetailsScreen(
     resource: resource,
    ),
   ),
  );
 }

 List<StudentResourceModel> filterResources(
     List<StudentResourceModel> resources,
     ) {
  final query = searchController.text.trim().toLowerCase();

  return resources.where((resource) {
   final matchesQuery = query.isEmpty ||
       resource.title.toLowerCase().contains(query) ||
       resource.description.toLowerCase().contains(query);

   final matchesCategory = selectedCategory == 'All' ||
       resource.type.toLowerCase() ==
           selectedCategory.toLowerCase();

   return matchesQuery && matchesCategory;
  }).toList();
 }

 Widget buildSearch() {
  return TextField(
   controller: searchController,
   onChanged: (_) => setState(() {}),
   decoration: InputDecoration(
    hintText: 'Search notes, templates, projects',
    filled: true,
    fillColor: AppColors.white,
    prefixIcon: const Icon(
     Icons.search,
     color: AppColors.primary,
    ),
    border: OutlineInputBorder(
     borderRadius: BorderRadius.circular(14),
     borderSide: BorderSide.none,
    ),
   ),
  );
 }

 Widget buildCategories() {
  return SingleChildScrollView(
   scrollDirection: Axis.horizontal,
   child: Row(
    children: categories.map((category) {
     final selected = selectedCategory == category;

     return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
       label: Text(category),
       selected: selected,
       onSelected: (_) {
        setState(() {
         selectedCategory = category;
        });
       },
       selectedColor: AppColors.studentLavenderLight,
      ),
     );
    }).toList(),
   ),
  );
 }

 Widget buildResourceCard(StudentResourceModel resource) {
  return InkWell(
   onTap: () => openResource(resource),
   child: Container(
    padding: const EdgeInsets.all(15),
    decoration: StudentUi.card(),
    child: Row(
     children: [
      Container(
       width: 60,
       height: 60,
       alignment: Alignment.center,
       decoration: BoxDecoration(
        color: AppColors.studentCyanSurface,
        borderRadius: BorderRadius.circular(12),
       ),
       child: const Text(
        'Resource',
        style: TextStyle(
         color: AppColors.primary,
         fontWeight: FontWeight.bold,
         fontSize: 10,
        ),
       ),
      ),

      const SizedBox(width: 12),

      Expanded(
       child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
         StudentUi.pill(
          resource.type,
          color: AppColors.studentLavenderLight,
         ),

         const SizedBox(height: 7),

         Text(
          resource.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
           fontWeight: FontWeight.bold,
           color: AppColors.dark,
           fontSize: 13,
          ),
         ),

         const SizedBox(height: 7),

         Text(
          'Listing #${resource.id}',
          style: const TextStyle(
           color: AppColors.textSecondary,
           fontSize: 11,
          ),
         ),
        ],
       ),
      ),

      const SizedBox(width: 8),

      Text(
       'PKR ${resource.price}',
       style: const TextStyle(
        color: AppColors.primary,
        fontSize: 12,
        fontWeight: FontWeight.bold,
       ),
      ),
     ],
    ),
   ),
  );
 }

 Widget buildResourceList() {
  return Obx(() {
   final loading = controller.isResourcesLoading.value;
   final error = controller.resourceError.value;
   final resources = filterResources(
    controller.resources.toList(),
   );

   if (loading && controller.resources.isEmpty) {
    return const Center(
     child: CircularProgressIndicator(
      color: AppColors.primary,
     ),
    );
   }

   if (error.isNotEmpty &&
       controller.resources.isEmpty) {
    return Column(
     children: [
      Text(
       error,
       textAlign: TextAlign.center,
      ),
      TextButton(
       onPressed: refreshResources,
       child: const Text('Retry'),
      ),
     ],
    );
   }

   if (resources.isEmpty) {
    return Container(
     padding: const EdgeInsets.all(22),
     decoration: StudentUi.card(),
     child: const Text(
      'No resources found. Try another search or category.',
      textAlign: TextAlign.center,
     ),
    );
   }

   return Column(
    children: resources.map((resource) {
     return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: buildResourceCard(resource),
     );
    }).toList(),
   );
  });
 }

 @override
 Widget build(BuildContext context) {
  return Scaffold(
   backgroundColor: AppColors.background,

   appBar: AppBar(
    backgroundColor: AppColors.background,
    title: const Text('Marketplace'),
    actions: [
     TextButton(
      onPressed: () {
       Navigator.push(
        context,
        MaterialPageRoute(
         builder: (_) =>
         const StudentMyResourcesScreen(),
        ),
       );
      },
      child: const Text('My orders'),
     ),
    ],
   ),

   body: SafeArea(
    child: RefreshIndicator(
     onRefresh: refreshResources,
     child: ListView(
      padding: const EdgeInsets.all(18),
      children: [
       buildSearch(),

       const SizedBox(height: 16),

       buildCategories(),

       const SizedBox(height: 24),

       Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
         color: AppColors.primary,
         borderRadius: BorderRadius.circular(17),
        ),
        child: const Column(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
          Text(
           'Learnova Marketplace',
           style: TextStyle(
            color: AppColors.white,
            fontSize: 19,
            fontWeight: FontWeight.bold,
           ),
          ),

          SizedBox(height: 8),

          Text(
           'Find notes, templates and learning resources '
               'shared by the community.',
           style: TextStyle(
            color: AppColors.white,
            fontSize: 12,
           ),
          ),
         ],
        ),
       ),

       const SizedBox(height: 24),

       StudentUi.title('Explore resources'),

       const SizedBox(height: 15),

       buildResourceList(),

       const SizedBox(height: 20),
      ],
     ),
    ),
   ),
  );
 }
}
