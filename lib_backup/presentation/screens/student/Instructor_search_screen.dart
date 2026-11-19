
import 'package:flutter/material.dart';
import 'package:learnova/core/theme/app_colors.dart';

class InstructorSearchScreen extends StatefulWidget {
  const InstructorSearchScreen({super.key});

  @override
  State<InstructorSearchScreen> createState() =>
      _InstructorSearchScreenState();
}

class _InstructorSearchScreenState extends State<InstructorSearchScreen> {
  final TextEditingController searchController =
  TextEditingController(text: 'Development');

  final Set<int> favourites = {};

  String selectedFilter = 'All';
  bool sortByRating = false;

  final List<Map<String, dynamic>> instructors = [
    {
      'name': 'Ahmed Raza',
      'subject': 'Flutter Development',
      'rating': 4.9,
      'reviews': 128,
      'experience': 6,
      'price': 2500,
      'availability': 'Today 6 PM',
      'initials': 'AR',
      'color': const Color(0xFFE0E7FF),
      'textColor': const Color(0xFF4F46E5),
    },
    {
      'name': 'Bilal Ahmed',
      'subject': 'Web Development · React',
      'rating': 4.7,
      'reviews': 86,
      'experience': 5,
      'price': 2000,
      'availability': 'Tomorrow',
      'initials': 'BA',
      'color': const Color(0xFFD1FAE5),
      'textColor': const Color(0xFF059669),
    },
    {
      'name': 'Hamza Ali',
      'subject': 'Python and Data Science',
      'rating': 4.7,
      'reviews': 74,
      'experience': 4,
      'price': 3000,
      'availability': 'Sat 14 Nov',
      'initials': 'HA',
      'color': const Color(0xFFCFFAFE),
      'textColor': const Color(0xFF0891B2),
    },
    {
      'name': 'Zainab Siddiqui',
      'subject': 'Mobile App Development',
      'rating': 4.6,
      'reviews': 41,
      'experience': 3,
      'price': 1800,
      'availability': 'Sun 15 Nov',
      'initials': 'ZS',
      'color': const Color(0xFFFEF3C7),
      'textColor': const Color(0xFFD97706),
    },
  ];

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
          (selectedFilter == 'Under PKR 3,000' &&
              (instructor['price'] as int) < 3000) ||
          (selectedFilter == '4.5+' &&
              (instructor['rating'] as double) >= 4.5) ||
          selectedFilter == 'Online';

      return matchesSearch && matchesFilter;
    }).toList();

    if (sortByRating) {
      result.sort(
            (a, b) => (b['rating'] as double)
            .compareTo(a['rating'] as double),
      );
    }

    return result;
  }

  // FILTER CHIP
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
          color: isSelected
              ? AppColors.primary
              : AppColors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.border,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? AppColors.white
                : AppColors.dark,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // INSTRUCTOR CARD
  Widget instructorCard(Map<String, dynamic> instructor) {
    final index = instructors.indexOf(instructor);
    final isFavourite = favourites.contains(index);

    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${instructor['name']} profile screen coming next',
            ),
          ),
        );
      },
      child: Container(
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
                // AVATAR
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: instructor['color'],
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    instructor['initials'],
                    style: TextStyle(
                      color: instructor['textColor'],
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 11),

                // INSTRUCTOR INFORMATION
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              instructor['name'],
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
                        instructor['subject'],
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

                // FAVOURITE BUTTON
                InkWell(
                  onTap: () {
                    setState(() {
                      if (isFavourite) {
                        favourites.remove(index);
                      } else {
                        favourites.add(index);
                      }
                    });
                  },
                  child: Container(
                    width: 39,
                    height: 39,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.border,
                      ),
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

            Container(
              height: 1,
              color: AppColors.border,
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment:
              MainAxisAlignment.spaceBetween,
              children: [
                // PRICE
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text:
                        'PKR ${instructor['price'].toString().replaceAllMapped(
                          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
                              (match) => '${match[1]},',
                        )}',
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

                // AVAILABILITY
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    instructor['availability'],
                    style: const TextStyle(
                      color: Color(0xFF059669),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = filteredInstructors;

    return Scaffold(
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: Column(
          children: [
            // TOP SEARCH BAR
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16, 16, 16, 10,
              ),
              child: Row(
                children: [
                  // BACK BUTTON
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Container(
                      width: 39,
                      height: 43,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius:
                        BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 17,
                        color: AppColors.dark,
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // SEARCH FIELD
                  Expanded(
                    child: Container(
                      height: 45,
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius:
                        BorderRadius.circular(25),
                        border: Border.all(
                          color: AppColors.border,
                        ),
                      ),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) {
                          setState(() {});
                        },
                        decoration: InputDecoration(
                          hintText: 'Search instructors',
                          hintStyle: const TextStyle(
                            fontSize: 12,
                          ),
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
                          const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // FILTER ICON
                  InkWell(
                    onTap: () {
                      setState(() {
                        selectedFilter = 'All';
                      });
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: const Color(0xFFEEF2FF),
                        borderRadius:
                        BorderRadius.circular(13),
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

            // FILTER OPTIONS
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

            // RESULT COUNT AND SORT
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 17,
                vertical: 12,
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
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
                    onTap: () {
                      setState(() {
                        sortByRating = !sortByRating;
                      });
                    },
                    child: Row(
                      children: [
                        const Icon(
                          Icons.sort,
                          size: 17,
                          color: AppColors.dark,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          sortByRating
                              ? 'Top Rated'
                              : 'Recommended',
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

            // INSTRUCTOR LIST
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
  }
}
