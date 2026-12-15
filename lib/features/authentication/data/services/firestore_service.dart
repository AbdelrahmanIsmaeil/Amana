import "dart:developer";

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

  log("Storage Bucket: ${storage.bucket}");
  log("Upload Path: ${ref.fullPath}");
  final result = await ref.putFile(image);
  log("Upload completed: ${result.state}");
  final url = await ref.getDownloadURL();
  log("Image URL: $url");
  return url;
}

Future<List<Map<String, dynamic>>> getItems(String type) async {
  QuerySnapshot snapshot = await firestore
      .collection("items")
      .where("type", isEqualTo: type)
      .get();

  return snapshot.docs.map((doc) {
    return {
      "id": doc.id,
      ...doc.data() as Map<String, dynamic>,
    };
  }).toList();
}

Future<List<Map<String, dynamic>>> getMyItems() async {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  QuerySnapshot snapshot = await firestore
      .collection("items")
      .where("ownerId", isEqualTo: uid)
      .get();

  return snapshot.docs.map((doc) {
    return {
      "id": doc.id,
      ...doc.data() as Map<String, dynamic>,
    };
  }).toList();
}

Future<List<Map<String, dynamic>>> getMyClaims() async {
  final uid = FirebaseAuth.instance.currentUser!.uid;

  QuerySnapshot snapshot = await firestore
      .collection("claims")
      .where("userId", isEqualTo: uid)
      .get();

  List<Map<String, dynamic>> result = [];

  for (var doc in snapshot.docs) {
    final claim = doc.data() as Map<String, dynamic>;
    final itemDoc = await firestore
        .collection("items")
        .doc(claim["itemId"])
        .get();

    result.add({
      "id": doc.id,
      ...claim,
      "title": itemDoc.data()?["title"] ?? "Unknown item",
      "imageUrl": itemDoc.data()?["imageUrl"] ?? "",
    });
  }

  return result;
}
}