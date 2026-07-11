import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:karirku/presentation/auth/forgot_password/forgot_password_screen.dart';
import '../presentation/splash/splash_screen.dart';
import '../presentation/onboarding/onboarding_screen.dart';
import '../presentation/auth/login/login_screen.dart';
import '../presentation/dashboard/dashboard_1_screen.dart';
import '../presentation/dashboard/dashboard_2_screen.dart';
import '../presentation/dashboard/dashboard_3_screen.dart';
import '../presentation/dashboard/dashboard_4_screen.dart';
import 'package:karirku/presentation/auth/register/register_screen.dart';
import 'package:karirku/presentation/home/home_screen.dart';
import 'package:karirku/presentation/test/test_list_screen.dart';
import 'package:karirku/presentation/test/riasec/riasec_screen.dart';
import 'package:karirku/presentation/akademik/akademik_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_bloc.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_event.dart';
import 'package:karirku/data/repositories/test/riasec_repository.dart';
import 'package:karirku/presentation/test/tes_flow_screen.dart';
import 'package:karirku/presentation/test/sternberg/sternberg_screen.dart';
import 'package:karirku/presentation/test/disc/disc_screen.dart';
import 'package:karirku/presentation/mapping/mapping_home_screen.dart';
import 'package:karirku/presentation/roadmap/roadmap_screen.dart';
import 'package:karirku/presentation/profile/profile_screen.dart';
import 'package:karirku/presentation/rekomendasi/hasil_rekomendasi_screen.dart';

class AppRoutes {
  // 🔥 route name (hindari typo)
  static const splash = '/';
  static const dashboard1 = '/dashboard1';
  static const dashboard2 = '/dashboard2';
  static const dashboard3 = '/dashboard3';
  static const dashboard4 = '/dashboard4';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const register = '/register';
  static const forgotpassword = '/forgotpassword';
  static const home = '/home';
  static const test = '/test';
  static const riasec = '/riasec';
  static const akademik = '/akademik';
  static const tesflow = '/tesflow';
  static const sternberg = '/sternberg';
  static const disc = '/disc';
  static const mapping = '/mapping';
  static const roadmap = '/roadmap';
  static const profile = '/profile';

  // 🔥 mapping
  static Map<String, WidgetBuilder> routes = {
    splash: (_) => const SplashScreen(),
    dashboard1: (_) => const Dashboard1Screen(),
    dashboard2: (_) => const Dashboard2Screen(),
    dashboard3: (_) => const Dashboard3Screen(),
    dashboard4: (_) => const Dashboard4Screen(),
    onboarding: (_) => const OnboardingScreen(),
    login: (_) => const LoginScreen(),
    register: (_) => const RegisterScreen(),
    forgotpassword: (_) => const ForgotPasswordScreen(),
    home: (_) => const HomeScreen(),
    test: (_) => const TestListScreen(),
    tesflow: (_) => const TesFlowScreen(),
    sternberg: (_) => const SternbergScreen(),
    disc: (_) => DiscScreen(
          onSelesai: () {
            Navigator.pushReplacement(
              _,
              MaterialPageRoute(
                builder: (_) => const HasilRekomendasiScreen(
                  jenjangUser: 'S1',
                ),
              ),
            );
          },
        ),
    mapping: (_) => const MappingHomeScreen(),
    roadmap: (_) => const RoadmapMobileScreen(),
    profile: (_) => const ProfileScreen(),
    riasec: (_) => BlocProvider(
          create: (_) => RiasecBloc(
            repository: RiasecRepository(),
          )..add(LoadSoalRiasecEvent()),
          child: const TesRiasecPage(),
        ),
    akademik: (_) => AkademikScreen(
          mahasiswaId: FirebaseAuth.instance.currentUser!.uid,
        ),
  };
}
