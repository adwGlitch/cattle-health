import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/cattle_data.dart';

class FirebaseService {
  static final FirebaseDatabase _database = FirebaseDatabase.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Sign in with the node credentials
  static Future<void> signIn() async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: 'node1@CHMS.com',
        password: 'esp32-node1',
      );
    } catch (e) {
      // If sign-in fails, try anonymous
      try {
        await _auth.signInAnonymously();
      } catch (e2) {
        // Continue without auth — some Firebase projects allow public reads
      }
    }
  }

  /// Get a real-time stream of cattle data for a given node
  static Stream<CattleData> getCattleDataStream({String node = 'Node1'}) {
    final ref = _database.ref(node);
    return ref.onValue.map((event) {
      if (event.snapshot.value != null) {
        final data = Map<dynamic, dynamic>.from(
            event.snapshot.value as Map<dynamic, dynamic>);
        return CattleData.fromMap(data);
      }
      return CattleData();
    });
  }

  /// Get a one-time read of cattle data
  static Future<CattleData> getCattleData({String node = 'Node1'}) async {
    final ref = _database.ref(node);
    final snapshot = await ref.get();
    if (snapshot.value != null) {
      final data = Map<dynamic, dynamic>.from(
          snapshot.value as Map<dynamic, dynamic>);
      return CattleData.fromMap(data);
    }
    return CattleData();
  }
}
