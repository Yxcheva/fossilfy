import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'models/user_model.dart';
import 'models/fossil_model.dart';
import 'screens/auth/login_page.dart';
import 'screens/collection_screen.dart';
import 'screens/scan/scan_screen.dart';
import 'screens/map_screen.dart';
import 'screens/expert/unreviewed_list_screen.dart';
import 'widgets/review_panel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fossilfy',
      theme: ThemeData(
        primarySwatch: Colors.grey,
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Roboto',
      ),
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthService().authStateChanges,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData) {
          return const LoginPage();
        }

        return FutureBuilder<UserModel?>(
          future: AuthService().getUserData(snapshot.data!.uid),
          builder: (context, userSnapshot) {
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (!userSnapshot.hasData) {
              return const LoginPage();
            }

            UserModel user = userSnapshot.data!;

            return MainPageView(userRole: user.role);
          },
        );
      },
    );
  }
}

class MainPageView extends StatefulWidget {
  final String userRole;
  
  const MainPageView({super.key, required this.userRole});

  @override
  State<MainPageView> createState() => _MainPageViewState();
}

class _MainPageViewState extends State<MainPageView> {
  final PageController _pageController = PageController(initialPage: 1); // Start at Collection (middle)
  int _currentPage = 1;
  bool _showPanel = false;

  @override
  Widget build(BuildContext context) {
    String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
    
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            onPageChanged: (int page) {
              setState(() => _currentPage = page);
            },
            children: const [
              MapScreen(),        // Page 0 (left)
              CollectionScreen(), // Page 1 (middle)
              ScanScreen(),       // Page 2 (right)
            ],
          ),
          
          // Badge overlay (top left on collection page only)
          if (_currentPage == 1 && currentUserId != null)
            Positioned(
              top: 50,
              left: 20,
              child: _buildBadge(currentUserId),
            ),

          // Page indicators
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildPageIndicator(0), // Map
                const SizedBox(width: 10),
                _buildPageIndicator(1), // Collection
                const SizedBox(width: 10),
                _buildPageIndicator(2), // Scan
              ],
            ),
          ),

          // Panel overlay for regular users
          if (_showPanel)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _showPanel = false),
                child: ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                    child: Container(color: Colors.black.withOpacity(0.2)),
                  ),
                ),
              ),
            ),

          if (_showPanel && widget.userRole == 'user' && currentUserId != null)
            Align(
              alignment: Alignment.bottomCenter,
              child: StreamBuilder<List<FossilModel>>(
                stream: FirestoreService().getUserPendingFossils(currentUserId),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const SizedBox();
                  }
                  return ReviewPanel(
                    pendingItems: snapshot.data!,
                    onClose: () => setState(() => _showPanel = false),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBadge(String userId) {
    if (widget.userRole == 'expert') {
      // Experts see "Waiting for Reviews" - all pending fossils
      return StreamBuilder(
        stream: FirestoreService().getUnreviewedFossils(),
        builder: (context, snapshot) {
          int count = snapshot.data?.length ?? 0;
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UnreviewedListScreen(),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF6CC26D),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.assignment, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    'Reviews ($count)',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      // Users see their own pending count - opens panel
      return StreamBuilder(
        stream: FirestoreService().getUserPendingFossils(userId),
        builder: (context, snapshot) {
          int count = snapshot.data?.length ?? 0;
          return GestureDetector(
            onTap: () => setState(() => _showPanel = !_showPanel),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF6CC26D),
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                "$count",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          );
        },
      );
    }
  }

  Widget _buildPageIndicator(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _currentPage == index ? 20 : 10,
      height: 10,
      decoration: BoxDecoration(
        color: _currentPage == index ? const Color(0xFF6CC26D) : Colors.grey[300],
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }
}
