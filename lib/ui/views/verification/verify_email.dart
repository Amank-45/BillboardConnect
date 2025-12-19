import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../login/login_screen.dart';
import 'package:billboards/ui/common/helper/loading_provider.dart';

class EmailVerificationScreen extends ConsumerStatefulWidget {
  final User user;

  const EmailVerificationScreen({
    required this.user,
  });

  @override
  _EmailVerificationScreenState createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  Timer? timer;

  @override
  void initState() {
    super.initState();

    Future.delayed(Duration.zero, () {
      ref.read(loadingProvider.notifier).state = true;
    });

    checkInitialVerification();
    startVerificationCheck();
  }

  void checkInitialVerification() async {
    await widget.user.reload();
    var refreshedUser = FirebaseAuth.instance.currentUser;
    if (refreshedUser != null && refreshedUser.emailVerified) {
      handleVerifiedUser(refreshedUser);
    }
  }

  void startVerificationCheck() {
    timer = Timer.periodic(Duration(seconds: 10), (timer) async {
      try {
        await widget.user.reload();
        var refreshedUser = FirebaseAuth.instance.currentUser;

        if (refreshedUser != null && refreshedUser.emailVerified) {
          if (!mounted) return;
          handleVerifiedUser(refreshedUser);
        }
      } catch (e) {
        print('Error checking verification: $e');
      }
    });
  }

  Future<void> handleVerifiedUser(User user) async {
    timer?.cancel();

    await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
      'email_verified': true,
    });

    if (!mounted) return;

    ref.read(loadingProvider.notifier).state = false;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(loadingProvider);

    return Scaffold(
      body: Center(
        child: isLoading
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text("Waiting for email verification..."),
          ],
        )
            : Text("Email verified. Redirecting..."),
      ),
    );
  }
}


//
// import 'dart:async';
// import 'package:billboards/ui/common/helper/auth_helpers.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../login/login_screen.dart';
// import 'package:billboards/ui/common/helper/loading_provider.dart';
//
// class EmailVerificationScreen extends ConsumerStatefulWidget {
//   final User user;
//
//   const EmailVerificationScreen({
//     required this.user,
//   });
//
//   @override
//   _EmailVerificationScreenState createState() =>
//       _EmailVerificationScreenState();
// }
//
// class _EmailVerificationScreenState
//     extends ConsumerState<EmailVerificationScreen> {
//   Timer? timer;
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Pehle se hi verification link bhej dein agar zaroorat ho
//     // (Waise yeh signup ke baad foran bhej diya jata hai)
//     widget.user.sendEmailVerification();
//
//     checkInitialVerification();
//     startVerificationCheck();
//   }
//
//   void checkInitialVerification() async {
//     await widget.user.reload();
//     var refreshedUser = FirebaseAuth.instance.currentUser;
//     if (refreshedUser != null && refreshedUser.emailVerified) {
//       handleVerifiedUser(refreshedUser);
//     }
//   }
//
//   void startVerificationCheck() {
//     timer = Timer.periodic(Duration(seconds: 5), (timer) async {
//       try {
//         await widget.user.reload();
//         var refreshedUser = FirebaseAuth.instance.currentUser;
//
//         if (refreshedUser != null && refreshedUser.emailVerified) {
//           if (!mounted) return;
//           handleVerifiedUser(refreshedUser);
//         }
//       } catch (e) {
//         print('Error checking verification: $e');
//       }
//     });
//   }
//
//   Future<void> handleVerifiedUser(User user) async {
//     timer?.cancel();
//
//     await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
//       'email_verified': true,
//     });
//
//     if (!mounted) return;
//
//     ref.read(loadingProvider.notifier).state = false;
//
//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(builder: (_) => LoginScreen()),
//           (Route<dynamic> route) => false,
//     ).then((_) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Verification successful! Please log in.')),
//       );
//     });
//   }
//
//   // Resend Email ka function
//   Future<void> _resendVerificationEmail() async {
//     try {
//       // AuthHelper se function call karein
//       await AuthHelper.resendEmailVerification();
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Verification email dobara bhej di gayi hai.')),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Error: ${e.toString()}')),
//         );
//       }
//     }
//   }
//
//   @override
//   void dispose() {
//     timer?.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(20.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Text(
//                 "Verify Your Email",
//                 style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
//                 textAlign: TextAlign.center,
//               ),
//               SizedBox(height: 15),
//               Text(
//                 ,
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 16, color: Colors.grey[700]),
//               ),
//               SizedBox(height: 30),
//               CircularProgressIndicator(),
//               SizedBox(height: 20),
//               Text(
//                 "Verification ka intezar hai...",
//                 style: TextStyle(fontSize: 16),
//               ),
//               SizedBox(height: 40),
//               Text(
//                 "Email nahi mila?",
//                 style: TextStyle(fontSize: 14, color: Colors.grey),
//               ),
//
//               // --- RESEND BUTTON ---
//               TextButton(
//                 onPressed: _resendVerificationEmail,
//                 child: Text(
//                   'Resend Verification Email',
//                   style: TextStyle(
//                     color: Colors.orange, // Aapke theme ka color
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//               ),
//
//               // --- WAPIS LOGIN PAR JANE KA BUTTON ---
//               SizedBox(height: 20),
//               TextButton(
//                 onPressed: () {
//                   Navigator.of(context).pushAndRemoveUntil(
//                     MaterialPageRoute(builder: (context) => LoginScreen()),
//                         (Route<dynamic> route) => false,
//                   );
//                 },
//                 child: Text(
//                   'Back to Login',
//                   style: TextStyle(
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }