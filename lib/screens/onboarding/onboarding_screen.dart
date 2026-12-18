
import 'package:flutter/material.dart';
import '../main_navigation/main_navigation_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int currentPage = 0;

  static const Color pink = Color(0xFFE89AB5);
  static const Color plum = Color(0xFF70445E);
  static const Color cream = Color(0xFFFFF7F5);

  final List<Map<String, String>> pages = [
    {
      'image': 'assets/images/shopping_bags.png',
      'eyebrow': 'WELCOME TO BLOOMY',
      'title': 'Discover Your Style',
      'description': 'Explore beautiful products and find everything you love in one place.',
    },
    {
      'image': 'assets/images/favorite_heart.png',
      'eyebrow': 'YOUR FAVORITES, ALL HERE',
      'title': 'Shop Your Favorites',
      'description': 'Save lovely finds and create a collection of things you adore.',
    },
    {
      'image': 'assets/images/gift_box.png',
      'eyebrow': 'A LITTLE JOY IN EVERY ORDER',
      'title': 'Delivered With Love',
      'description': 'Enjoy a simple and delightful shopping experience with BLOOMY.',
    },
  ];

  void openHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const MainNavigationScreen(),
      ),
    );
  }

  void nextPage() {
    if (currentPage < pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      openHome();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 22, top: 8),
                child: TextButton(
                  onPressed: openHome,
                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      color: plum,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (index) {
                  setState(() => currentPage = index);
                },
                itemBuilder: (context, index) {
                  final page = pages[index];

                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 300,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(35),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFF9E5ED),
                                Color(0xFFEDE3F5),
                              ],
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                top: 25,
                                right: 35,
                                child: Icon(
                                  Icons.auto_awesome,
                                  size: 30,
                                  color: pink.withValues(alpha: 0.7),
                                ),
                              ),
                              Positioned(
                                bottom: 30,
                                left: 35,
                                child: Icon(
                                  Icons.favorite,
                                  size: 24,
                                  color: pink.withValues(alpha: 0.6),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(18),
                                child: Image.asset(
                                  page['image']!,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Center(
                                      child: Icon(
                                        Icons.image_not_supported_outlined,
                                        size: 55,
                                        color: pink,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 34),

                        Text(
                          page['eyebrow']!,
                          style: const TextStyle(
                            color: pink,
                            fontSize: 10,
                            letterSpacing: 2,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 13),

                        Text(
                          page['title']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: plum,
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 14),

                        Text(
                          page['description']!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF987C8B),
                            fontSize: 14,
                            height: 1.7,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pages.length,
                    (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 7,
                  width: currentPage == index ? 25 : 7,
                  decoration: BoxDecoration(
                    color: currentPage == index
                        ? pink
                        : const Color(0xFFDCC9DD),
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 25),

            Padding(
              padding: const EdgeInsets.fromLTRB(26, 0, 26, 25),
              child: SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: nextPage,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pink,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: pink.withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        currentPage == 2 ? 'Get Started' : 'Continue',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 19),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
