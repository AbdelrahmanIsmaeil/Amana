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

  Future<Map<String, dynamic>?> getItemById(String itemId) async {
    final snapshot = await firestore.collection("items").doc(itemId).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    return {"id": snapshot.id, ...data};
  }

  Future<void> updateItem({
    required String itemId,
    required String title,
    required String type,
    required String category,
    required String description,
    required String imageUrl,
    required String location,
    required DateTime date,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: "not-authenticated",
        message: "Please sign in before editing a report.",
      );
    }

    final itemRef = firestore.collection("items").doc(itemId);
    await firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(itemRef);
      if (!snapshot.exists || snapshot.data()?["ownerId"] != user.uid) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "permission-denied",
          message: "You can only edit your own reports.",
        );
      }

      transaction.update(itemRef, {
        "title": title,
        "type": type,
        "category": category,
        "description": description,
        "imageUrl": imageUrl,
        "location": location,
        "date": Timestamp.fromDate(date),
        "updatedAt": FieldValue.serverTimestamp(),
      });
    });
  }

  Future<void> deleteItem(String itemId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: "not-authenticated",
        message: "Please sign in before deleting a report.",
      );
    }

    final itemRef = firestore.collection("items").doc(itemId);
    final item = await itemRef.get();
    if (!item.exists || item.data()?["ownerId"] != user.uid) {
      throw FirebaseException(
        plugin: "cloud_firestore",
        code: "permission-denied",
        message: "You can only delete your own reports.",
      );
    }

    final relatedClaims = await firestore
        .collection("claims")
        .where("itemId", isEqualTo: itemId)
        .get();
    for (var start = 0; start < relatedClaims.docs.length; start += 450) {
      final batch = firestore.batch();
      final end = (start + 450).clamp(0, relatedClaims.docs.length);
      for (final claim in relatedClaims.docs.sublist(start, end)) {
        batch.delete(claim.reference);
      }
      await batch.commit();
    }
    await itemRef.delete();
  }

  Future<List<Map<String, dynamic>>> getClaimsForItem(String itemId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: "not-authenticated",
        message: "Please sign in to review claims.",
      );
    }

    final item = await firestore.collection("items").doc(itemId).get();
    if (item.data()?["ownerId"] != user.uid) {
      throw FirebaseException(
        plugin: "cloud_firestore",
        code: "permission-denied",
        message: "Only the report owner can review claims.",
      );
    }

    final snapshots = await firestore
        .collection("claims")
        .where("itemId", isEqualTo: itemId)
        .get();
    final claims = <Map<String, dynamic>>[];
    for (final snapshot in snapshots.docs) {
      final data = snapshot.data();
      claims.add({
        "id": snapshot.id,
        ...data,
        "claimantName": data["claimantName"]?.toString() ?? "Amana member",
      });
    }
    return claims;
  }

  Future<void> reviewClaim({
    required String itemId,
    required String claimId,
    required String status,
  }) async {
    if (status != "approved" && status != "rejected") {
      throw ArgumentError.value(
        status,
        "status",
        "Expected approved or rejected",
      );
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: "not-authenticated",
        message: "Please sign in to review claims.",
      );
    }

    final itemRef = firestore.collection("items").doc(itemId);
    final claimRef = firestore.collection("claims").doc(claimId);
    await firestore.runTransaction((transaction) async {
      final item = await transaction.get(itemRef);
      final claim = await transaction.get(claimRef);
      final claimData = claim.data();
      if (item.data()?["ownerId"] != user.uid ||
          !claim.exists ||
          claimData?["itemId"] != itemId ||
          claimData?["status"] != "pending" ||
          (status == "approved" && item.data()?["status"] != "active")) {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "failed-precondition",
          message: "This claim is no longer available for review.",
        );
      }

      transaction.update(claimRef, {
        "status": status,
        "reviewedAt": FieldValue.serverTimestamp(),
      });
      if (status == "approved") {
        transaction.update(itemRef, {
          "status": "pending_handover",
          "updatedAt": FieldValue.serverTimestamp(),
        });
      }
    });
  }

  Future<void> markItemReturned({
    required String itemId,
    required String claimId,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: "not-authenticated",
        message: "Please sign in to update this report.",
      );
    }

    final itemRef = firestore.collection("items").doc(itemId);
    final claimRef = firestore.collection("claims").doc(claimId);
    await firestore.runTransaction((transaction) async {
      final item = await transaction.get(itemRef);
      final claim = await transaction.get(claimRef);
      final claimData = claim.data();
      if (item.data()?["ownerId"] != user.uid ||
          item.data()?["status"] != "pending_handover" ||
          !claim.exists ||
          claimData?["itemId"] != itemId ||
          claimData?["status"] != "approved") {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "failed-precondition",
          message: 
          
          "Approve the claim before marking the item returned.",
        );
      }

      transaction.update(itemRef, {
        "status": "returned",
        "updatedAt": FieldValue.serverTimestamp(),
      });
      transaction.update(claimRef, {
        "status": "returned",
        "returnedAt": FieldValue.serverTimestamp(),
      });
    });
  }

  Future<String> uploadItemImage(File image) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final ref = storage.ref().child(
      "items/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg",
    );

    log("Storage Bucket: ${storage.bucket}");
    log("Upload Path: ${ref.fullPath}");
    final result = await ref.putFile(image);
    log("Upload completed: ${result.state}");
    final url = await ref.getDownloadURL();
    log("Image URL: $url");
    return url;
  }

  Future<List<Map<String, dynamic>>> getItems(String type) async {
    final snapshot = await firestore
        .collection("items")
        .where("type", isEqualTo: type)
        .get();

    return snapshot.docs
        .map((doc) {
          return {"id": doc.id, ...doc.data()};
        })
        .where((item) {
          final status = item["status"]?.toString();
          return status == null || status == "active";
        })
        .toList();
  }

  Future<List<Map<String, dynamic>>> getMyItems() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    QuerySnapshot snapshot = await firestore
        .collection("items")
        .where("ownerId", isEqualTo: uid)
        .get();

    return snapshot.docs.map((doc) {
      return {"id": doc.id, ...doc.data() as Map<String, dynamic>};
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
      final itemData = itemDoc.data();

      result.add({
        "id": doc.id,
        ...claim,
        "title": itemData?["title"] ?? "Unknown item",
        "imageUrl": itemData?["imageUrl"] ?? "",
        "itemData": itemData == null
            ? null
            : {"id": claim["itemId"], ...itemData},
      });
    }

    return result;
  }

  Future<void> createClaim({
    required String itemId,
    required String details,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: "not-authenticated",
        message: "Please sign in before sending a claim.",
      );
    }

    final item = await firestore.collection("items").doc(itemId).get();
    final itemData = item.data();
    if (!item.exists ||
        itemData?["ownerId"] == user.uid ||
        (itemData?["status"] != null && itemData?["status"] != "active")) {
      throw FirebaseException(
        plugin: "cloud_firestore",
        code: "failed-precondition",
        message: "This item is no longer available to claim.",
      );
    }

    var claimantName = user.displayName?.trim() ?? "";
    if (claimantName.isEmpty) {
      final profile = await firestore.collection("users").doc(user.uid).get();
      final profileData = profile.data();
      claimantName = [
        profileData?["firstName"]?.toString() ?? "",
        profileData?["lastName"]?.toString() ?? "",
      ].where((part) => part.trim().isNotEmpty).join(" ").trim();
    }

    await firestore.collection("claims").add({
      "itemId": itemId,
      "userId": user.uid,
      "claimantName": claimantName.isEmpty ? "Amana member" : claimantName,
      "details": details,
      "status": "pending",
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  Future<void> cancelClaim(String claimId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: "not-authenticated",
        message: "Please sign in before cancelling a claim.",
      );
    }

    final claimRef = firestore.collection("claims").doc(claimId);
    await firestore.runTransaction((transaction) async {
      final claim = await transaction.get(claimRef);
      if (!claim.exists ||
          claim.data()?["userId"] != user.uid ||
          claim.data()?["status"] != "pending") {
        throw FirebaseException(
          plugin: "cloud_firestore",
          code: "failed-precondition",
          message: "This claim can no longer be cancelled.",
        );
      }

      transaction.update(claimRef, {
        "status": "cancelled",
        "updatedAt": FieldValue.serverTimestamp(),
      });
    });
  }
}
