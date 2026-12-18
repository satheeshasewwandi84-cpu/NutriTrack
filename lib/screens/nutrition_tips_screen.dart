import 'package:flutter/material.dart';

class NutritionTipsScreen extends StatelessWidget {
  const NutritionTipsScreen({super.key});

  final List<Map<String, dynamic>> categories = const [
    {
      'title': 'Healthy Eating Tips',
      'tips': [
        'Eat meals at regular times every day.',
        'Choose fresh food instead of processed food.',
        'Reduce the amount of sugar and salt in meals.',
        'Eat suitable portions and avoid overeating.',
      ],
    },
    {
      'title': 'Balanced Diet',
      'tips': [
        'Include vegetables and fruits in your meals.',
        'Choose whole grains such as brown rice and oats.',
        'Include healthy fats from nuts and fish.',
        'Eat different types of food for good nutrition.',
      ],
    },
    {
      'title': 'Protein Tips',
      'tips': [
        'Eat protein-rich foods such as eggs and fish.',
        'Include beans and lentils in your meals.',
        'Choose different protein sources every week.',
      ],
    },
    {
      'title': 'Fruits and Vegetables',
      'tips': [
        'Eat different coloured fruits and vegetables.',
        'Add vegetables to your daily meals.',
        'Choose fresh fruits instead of sugary snacks.',
      ],
    },
    {
      'title': 'Healthy Breakfast',
      'tips': [
        'Start your day with a healthy breakfast.',
        'Choose eggs, oats and fresh fruits.',
        'Include protein and fibre in your breakfast.',
      ],
    },
    {
      'title': 'Hydration Tips',
      'tips': [
        'Drink water regularly throughout the day.',
        'Keep a water bottle with you.',
        'Drink enough water during exercise and hot weather.',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),

      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF2E7D32),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'Nutrition Tips',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Eat Healthy, Live Healthy!',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: Color(0xFF263238),
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Simple tips to help you make better food choices '
                  'and maintain a healthy lifestyle.',
              style: TextStyle(
                fontSize: 17,
                height: 1.6,
                color: Color(0xFF455A64),
              ),
            ),

            const SizedBox(height: 22),

            // Display all nutrition tip categories.
            ...categories.map((category) {
              final tips = category['tips'] as List<String>;

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    18, 0, 18, 12,
                  ),

                  title: Text(
                    category['title'] as String,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),

                  // Display tips when a category is expanded.
                  children: [
                    ...tips.asMap().entries.map((entry) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(
                              color: Color(0xFFE0E0E0),
                            ),
                          ),
                        ),
                        child: Text(
                          '${entry.key + 1}. ${entry.value}',
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.6,
                            color: Color(0xFF37474F),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              );
            }),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
