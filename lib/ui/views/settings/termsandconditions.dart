import 'package:billboards/ui/views/settings/aboutus.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TermsAndConditions extends ConsumerWidget {
  const TermsAndConditions({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configData = ref.watch(globalConfigProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar:CustomAppBar(title: 'TERMS AND CONDITIONS',),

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
                        Center(
                          child: configData.when(
                            loading: () => const CircularProgressIndicator(),
                            error: (err, stack) => Text(
                              'Failed to load data. Please try again later.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.red),
                            ),
                            data: (config) {

                              final termsText = config['termsAndConditions'] ?? 'Terms & Conditions are not available.';

                              return Text(
                                termsText,
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.5,
                                  color: Colors.black87,
                                ),
                              );
                            },
                          ),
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



