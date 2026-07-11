import 'package:get_it/get_it.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:karirku/data/repositories/test/riasec_repository.dart';
import 'package:karirku/presentation/test/riasec/bloc/riasec/riasec_bloc.dart';
import 'package:karirku/data/repositories/akademik/akademik_repository.dart';
import 'package:karirku/presentation/akademik/bloc/akademik_bloc.dart';

final GetIt getIt = GetIt.instance;

void setupLocator() {
  // Firebase
  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  // Repositories
  getIt.registerLazySingleton<RiasecRepository>(
    () => RiasecRepository(firestore: getIt<FirebaseFirestore>()),
  );
  getIt.registerLazySingleton<AkademikRepository>(
    () => AkademikRepository(firestore: getIt<FirebaseFirestore>()),
  );

  // BLoCs
  getIt.registerFactory<RiasecBloc>(
    () => RiasecBloc(repository: getIt<RiasecRepository>()),
  );
  getIt.registerFactory<AkademikBloc>(
    () => AkademikBloc(repository: getIt<AkademikRepository>()),
  );
}
