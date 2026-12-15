import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "dart:io";
import "package:firebase_storage/firebase_storage.dart";
class FirestoreService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseStorage storage = FirebaseStorage.instance;
  Future<void> createUser({
  required String uid,
  required String firstName,
  required String lastName,
  required String email,
}) async {
  await firestore.collection("users").doc(uid).set({
    "firstName": firstName,
    "lastName": lastName,
    "email": email,
    "photoUrl": "",
    "createdAt": FieldValue.serverTimestamp(),
  });
}

Future<void> saveUserIfNotExists(User user) async {
  final doc = firestore.collection("users").doc(user.uid);
  final snapshot = await doc.get();

  if (!snapshot.exists) {
    await doc.set({
      "firstName": "",
      "lastName": "",
      "email": user.email ?? "",
      "photoUrl": user.photoURL ?? "",
      "createdAt": FieldValue.serverTimestamp(),
    });
  }
}
Future<void> createItem({
    required String title,
    required String type,
    required String category,
    required String description,
    required String imageUrl,
    required String location,
    required DateTime date,
  }) async {
    final user = FirebaseAuth.instance.currentUser!;

    await firestore.collection("items").add({
      "title": title,
      "type": type,
      "category": category,
      "description": description,
      "imageUrl": imageUrl,
      "location": location,
      "date": Timestamp.fromDate(date),
      "ownerId": user.uid,
      "status": "active",
      "createdAt": FieldValue.serverTimestamp(),
      "updatedAt": FieldValue.serverTimestamp(),
    });
  }

Future<String> uploadItemImage(File image) async {
  final uid = FirebaseAuth.instance.currentUser!.uid;
  final ref = storage.ref().child("items/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg");

  await ref.putFile(image);
  return await ref.getDownloadURL();
}
}