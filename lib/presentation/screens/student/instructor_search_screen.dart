import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:learnova/presentation/controllers/student_controller.dart';
import 'package:learnova/core/theme/app_colors.dart';
import 'package:learnova/presentation/screens/student/booking_screen.dart';
import 'package:learnova/data/models/instructor_model.dart';
import 'student_instructor_details_screen.dart';

class InstructorSearchScreen extends StatefulWidget {
  const InstructorSearchScreen({super.key});

  @override
  State<InstructorSearchScreen> createState() =>
      _InstructorSearchScreenState();
}

class _InstructorSearchScreenState extends State<InstructorSearchScreen> {
  final TextEditingController searchController = TextEditingController();

  final Set<String> favourites = {};

  String selectedFilter = 'All';
  bool sortByRating = false;
  String sortMode = 'Recommended';

  final StudentController studentController = Get.isRegistered<StudentController>()
      ? Get.find<StudentController>() : Get.put(StudentController());

  List<Map<String, dynamic>> get instructors => studentController.instructors.map((t) => <String,dynamic>{
    'id': t.id, 'name':t.name, 'subject':t.subject, 'rating':t.rating,
    'reviews':t.reviewCount, 'experience':t.experienceYears, 'price':t.hourlyRate,
    'availability':'Check availability', 'initials':t.initials,
    'color':AppColors.studentAvatarPurple, 'textColor':AppColors.primary,
  }).toList();

  void showFilterSheet() {
    showModalBottomSheet(context: context, isScrollControlled: true,
        backgroundColor: AppColors.white, builder: (sheetContext) => SafeArea(
          child: Padding(padding: const EdgeInsets.all(22), child: Column(
            mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Filters', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 18),
              const Text('Quick filters'),
              const SizedBox(height: 10),
              ...['All','Online','Under PKR 3,000','4.5+'].map((option) =>
                  ListTile(title: Text(option),trailing: selectedFilter == option
                      ? const Text('Selected', style: TextStyle(color: AppColors.primary)) : null,
                      onTap: () {setState(() => selectedFilter = option); Navigator.pop(sheetContext);}))
            ],
          )),
        ));
  }

  void showSortSheet() {
    showModalBottomSheet(context: context, backgroundColor: AppColors.white,
        builder: (sheetContext) => SafeArea(child: Padding(
            padding: const EdgeInsets.all(22), child: Column(
          mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
          children: [const Text('Sort by', style: TextStyle(fontSize: 22,fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            ...['Recommended','Highest rated','Price: low to high',
              'Price: high to low','Most experienced'].map((mode) => ListTile(
              title: Text(mode),trailing: sortMode == mode
                ? const Text('●',style: TextStyle(color: AppColors.primary)): null,
              onTap: () {setState(() {sortMode=mode;sortByRating=mode=='Highest rated';});Navigator.pop(sheetContext);},
            )),
          ],
        ))));
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredInstructors {
    final query = searchController.text.trim().toLowerCase();

    final result = instructors.where((instructor) {
      final name = instructor['name'].toString().toLowerCase();
      final subject = instructor['subject'].toString().toLowerCase();

      final matchesSearch = query.isEmpty ||
          name.contains(query) ||
          subject.contains(query);

      final matchesFilter = selectedFilter == 'All' ||
          selectedFilter == 'Online' ||
          (selectedFilter == 'Under PKR 3,000' &&
              (instructor['price'] as int) < 3000) ||
          (selectedFilter == '4.5+' &&
              (instructor['rating'] as double) >= 4.5);

      return matchesSearch && matchesFilter;
    }).toList();

    switch (sortMode) {
      case 'Highest rated':
        result.sort((a,b) => (b['rating'] as double).compareTo(a['rating'] as double));
        break;
      case 'Price: low to high':
        result.sort((a,b) => (a['price'] as int).compareTo(b['price'] as int));
        break;
      case 'Price: high to low':
        result.sort((a,b) => (b['price'] as int).compareTo(a['price'] as int));
        break;
      case 'Most experienced':
        result.sort((a,b) => (b['experience'] as int).compareTo(a['experience'] as int));
        break;
    }

    return result;
  }

  // BOOKING NAVIGATION
  void openBooking(Map<String, dynamic> instructor) {
    // Instructor IDs come directly from the real instructors API.
    final teacherId = int.tryParse(instructor['id']?.toString() ?? '');

    if (teacherId == null || teacherId <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid instructor ID. Please try again.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingScreen(
          teacherId: teacherId,
          instructorName: instructor['name'].toString(),
          subject: instructor['subject'].toString(),
          hourlyRate: (instructor['price'] as num).toInt(),
        ),
      ),
    );
  }

  Widget filterChip(String title) {
    final isSelected = selectedFilter == title;

    return InkWell(
      onTap: () {
        setState(() {
          selectedFilter = title;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? AppColors.white : AppColors.dark,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget instructorCard(Map<String, dynamic> instructor) {
    final instructorId = instructor['id'].toString();
    final isFavourite = favourites.contains(instructorId);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: instructor['color'] as Color,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  instructor['initials'].toString(),
                  style: TextStyle(
                    color: instructor['textColor'] as Color,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            instructor['name'].toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Icon(
                          Icons.verified,
                          color: AppColors.primary,
                          size: 15,
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    Text(
                      instructor['subject'].toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.orange,
                          size: 13,
                        ),
                        const SizedBox(width: 3),
                        Flexible(
                          child: Text(
                            '${instructor['rating']} '
                                '(${instructor['reviews']}) · '
                                '${instructor['experience']} yrs · Online',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              InkWell(
                onTap: () {
                  setState(() {
                    if (isFavourite) {
                      favourites.remove(instructorId);
                    } else {
                      favourites.add(instructorId);
                    }
                  });
                },
                child: Container(
                  width: 39,
                  height: 39,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.border),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isFavourite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: isFavourite
                        ? Colors.red
                        : AppColors.dark,
                    size: 19,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Container(height: 1, color: AppColors.border),

          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'PKR ${instructor['price']}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.dark,
                      ),
                    ),
                    const TextSpan(
                      text: ' /session',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.studentGreenLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  instructor['availability'].toString(),
                  style: const TextStyle(
                    color: AppColors.studentGreenDark,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => StudentInstructorDetailsScreen(
                instructor: InstructorModel(
                  id: instructor['id'].toString(),
                  name: instructor['name'].toString(),
                  subject: instructor['subject'].toString(),
                  hourlyRate: instructor['price'] as int,
                  rating: (instructor['rating'] as num).toDouble(),
                  reviewCount: instructor['reviews'] as int,
                  experienceYears: instructor['experience'] as int,
                  skills: [instructor['subject'].toString()],
                  languages: const ['Urdu', 'English'],
                ),
              ),
            )),
            child: Container(width: double.infinity,height:36,alignment:Alignment.center,
                child: const Text('View profile',style:TextStyle(color:AppColors.primary,fontWeight:FontWeight.w600))),
          ),
          // BOOK SESSION BUTTON
          InkWell(
            onTap: () => openBooking(instructor),
            child: Container(
              width: double.infinity,
              height: 45,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.calendar_month,
                    color: AppColors.white,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Book Session',
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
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

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final results = filteredInstructors;

      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 39,
                        height: 43,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 17,
                          color: AppColors.dark,
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Container(
                        height: 45,
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: TextField(
                          controller: searchController,
                          onChanged: (value) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search instructors',
                            hintStyle: const TextStyle(fontSize: 12),
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 19,
                            ),
                            suffixIcon: InkWell(
                              onTap: () {
                                searchController.clear();
                                setState(() {});
                              },
                              child: const Icon(
                                Icons.close,
                                size: 17,
                              ),
                            ),
                            border: InputBorder.none,
                            contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 10),

                    InkWell(
                      onTap: showFilterSheet,
                      child: Container(
                        width: 42,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.studentLavenderLight,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: const Icon(
                          Icons.tune,
                          color: AppColors.primary,
                          size: 21,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                height: 55,
                padding: const EdgeInsets.only(left: 16),
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    filterChip('All'),
                    filterChip('Online'),
                    filterChip('Under PKR 3,000'),
                    filterChip('4.5+'),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 17,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${results.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.dark,
                            ),
                          ),
                          const TextSpan(
                            text: ' instructors found',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    InkWell(
                      onTap: showSortSheet,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.sort,
                            size: 17,
                            color: AppColors.dark,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            sortMode,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.dark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: results.isEmpty
                    ? const Center(
                  child: Text(
                    'No instructors found',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    return instructorCard(results[index]);
                  },
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
