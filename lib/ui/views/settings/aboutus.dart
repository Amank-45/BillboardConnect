import 'package:billboards/feature/service/firebase_service.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseServiceProvider = Provider<FirebaseService>((ref) => FirebaseService());

final globalConfigProvider = FutureProvider<Map<String, dynamic>>((ref) {
  return ref.watch(firebaseServiceProvider).fetchGlobalConfig();
});

class AboutUsScreen extends ConsumerWidget {
  const AboutUsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configData = ref.watch(globalConfigProvider);


    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar:CustomAppBar(title: 'ABOUT US',),

      body: Stack(
        children: [

          Column(
            children: [
              SizedBox(height: 50),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius:  BorderRadius.only(
                      topLeft: Radius.circular(20.0),
                      topRight: Radius.circular(20.0),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 15,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Image.asset(
                          'images/logo1.jpg',
                          height: 200,
                          errorBuilder: (context, error, stackTrace) =>
                              Icon(Icons.image, size: 100, color: Colors.grey),
                        ),

                        const SizedBox(height: 30),
                        configData.when(
                          loading: () => const CircularProgressIndicator(),
                          error: (err, stack) => Text(
                            'Failed to load data. Please try again later.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.red),
                          ),
                          data: (config) {
                            final aboutUsText = config['aboutUs'] ?? 'About Us information is not available.';

                            return Text(
                              aboutUsText,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 1.5,
                                color: Colors.black87,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}



