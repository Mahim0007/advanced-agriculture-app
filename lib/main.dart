import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/farm_repository.dart';
import 'data/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var firebaseEnabled = false;
  FarmRepository repository = DemoFarmRepository();

  final options = DefaultFirebaseOptions.currentPlatform;
  if (options != null) {
    try {
      await Firebase.initializeApp(options: options);
      await FirebaseAuth.instance.signInAnonymously();
      repository = FirestoreFarmRepository(FirebaseFirestore.instance);
      firebaseEnabled = true;
    } catch (_) {
      repository = DemoFarmRepository();
      firebaseEnabled = false;
    }
  }

  runApp(
    SmartPlantApp(repository: repository, firebaseEnabled: firebaseEnabled),
  );
}
