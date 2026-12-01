import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {

  final PageController _controller = PageController();

  bool onLastPage = false;

  final List<Map<String, dynamic>> pages = [
    {
      'icon': Icons.calendar_month,
      'title': 'Plan Your Day',
      'description':
      'Organize your daily activities and make every day productive.',
      'color': const Color(0xFF6C4AB6),
    },
    {
      'icon': Icons.check_circle_outline,
      'title': 'Stay Organized',
      'description':
      'Keep track of your tasks and never forget what needs to be done.',
      'color': const Color(0xFF8B6FC0),
    },
    {
      'icon': Icons.emoji_events_outlined,
      'title': 'Achieve Your Goals',
      'description':
      'Complete your tasks one step at a time and celebrate your progress.',
      'color': const Color(0xFF554080),
    },
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7FC),

      body: Stack(
        children: [

          PageView.builder(
            controller: _controller,
            itemCount: pages.length,

            onPageChanged: (index) {
              setState(() {
                onLastPage = index == pages.length - 1;
              });
            },

            itemBuilder: (context, index) {

              final page = pages[index];

              return Padding(
                padding: const EdgeInsets.all(25),

                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [

                    Container(
                      height: 230,
                      width: 230,

                      decoration: BoxDecoration(
                        color: page['color'],
                        shape: BoxShape.circle,
                      ),

                      child: Icon(
                        page['icon'],
                        size: 110,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 50),

                    Text(
                      page['title'],

                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF30234D),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Text(
                      page['description'],

                      textAlign: TextAlign.center,

                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.grey,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          Container(
            alignment: const Alignment(0, 0.85),

            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,

              children: [

                GestureDetector(
                  onTap: () {
                    Navigator.pushReplacementNamed(context, 'tasks');
                  },

                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ),

                SmoothPageIndicator(
                  controller: _controller,
                  count: 3,

                  effect: const SwapEffect(
                    dotColor: Colors.grey,
                    activeDotColor: Color(0xFF6C4AB6),
                  ),
                ),

                onLastPage

                    ? GestureDetector(
                  onTap: () {
                    Navigator.pushReplacementNamed(
                      context,
                      'tasks',
                    );
                  },

                  child: const Text(
                    'Done',
                    style: TextStyle(
                      color: Color(0xFF6C4AB6),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )

                    : GestureDetector(
                  onTap: () {
                    _controller.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeIn,
                    );
                  },

                  child: const Icon(
                    Icons.arrow_forward,
                    color: Color(0xFF6C4AB6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}