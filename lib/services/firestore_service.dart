import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_message.dart';
import '../models/meal_entry.dart';
import '../models/user_profile.dart';
import '../models/weight_entry.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveUserProfile(UserProfile profile) {
    return _db.collection('users').doc(profile.uid).set(
          profile.toMap(),
          SetOptions(merge: true),
        );
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserProfile.fromMap(doc.data()!, doc.id);
  }

  Stream<List<MealEntry>> watchMeals(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('meals')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MealEntry.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addMeal(String uid, MealEntry meal) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('meals')
        .add(meal.toMap());
  }

  Future<void> deleteMeal(String uid, String mealId) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('meals')
        .doc(mealId)
        .delete();
  }

  Stream<List<WeightEntry>> watchWeights(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('weights')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => WeightEntry.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> addWeight(String uid, WeightEntry entry) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('weights')
        .add(entry.toMap());
  }

  Future<void> deleteWeight(String uid, String weightId) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('weights')
        .doc(weightId)
        .delete();
  }

  Stream<List<ChatMessage>> watchCommunityChat() {
    return _db
        .collection('community_chat')
        .orderBy('timestamp', descending: true)
        .limit(60)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatMessage.fromMap(doc.data(), doc.id))
            .toList());
  }

  Future<void> sendChatMessage(ChatMessage message) {
    return _db.collection('community_chat').add(message.toMap());
  }

  Future<void> markMessageSeen(String messageId, String uid) {
    return _db.collection('community_chat').doc(messageId).update({
      'seenBy': FieldValue.arrayUnion([uid]),
    });
  }
}
