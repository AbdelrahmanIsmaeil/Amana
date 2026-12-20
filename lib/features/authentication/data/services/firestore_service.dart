import "dart:developer";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "dart:io";
import "package:amana/features/authentication/data/services/api_service.dart";
import "package:firebase_core/firebase_core.dart";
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

Future<List<Map<String, dynamic>>> getClaimsForItem(
  String reportId,
) async {
  final wasitUserId = await ApiService.getCurrentUserId();

  if (wasitUserId == null) {
    throw Exception("Wasit user not found.");
  }

  final snapshot = await firestore
      .collection("claims")
      .where("reportId", isEqualTo: reportId)
      .get();

  final claims = <Map<String, dynamic>>[];

  for (final doc in snapshot.docs) {
    final data = doc.data();

    if (data["reportOwnerId"]?.toString() == wasitUserId) {
      data["id"] = doc.id;
      claims.add(data);
    }
  }

  return claims;
}

  Future<void> reviewClaim({
    required String reportId,
    required String claimId,
    required String status,
  }) async {
    final wasitUserId = await ApiService.getCurrentUserId();

    if (wasitUserId == null) {
      throw Exception("Wasit user not found.");
    }

    if (status != "approved" && status != "rejected") {
      throw Exception("Invalid claim status.");
    }

    final claimRef = firestore.collection("claims").doc(claimId);

    await firestore.runTransaction((transaction) async {
      final claimDoc = await transaction.get(claimRef);

      if (!claimDoc.exists) {
        throw Exception("Claim not found.");
      }

      final data = claimDoc.data()!;

      if (data["reportId"]?.toString() != reportId ||
          data["reportOwnerId"]?.toString() != wasitUserId) {
        throw Exception("You are not authorized to review this claim.");
      }

      if (data["status"] != "pending") {
        throw Exception("This claim has already been reviewed.");
      }

      if (status == "approved") {
        final approvedClaims = await firestore
            .collection("claims")
            .where("reportId", isEqualTo: reportId)
            .where("status", isEqualTo: "approved")
            .get();

        if (approvedClaims.docs.isNotEmpty) {
          throw Exception("Another claim has already been approved.");
        }
      }

      transaction.update(claimRef, {
        "status": status,
        "reviewedAt": FieldValue.serverTimestamp(),
      });
    });
}
Future<void> createClaim({
  required Map<String, dynamic> report,
  required String details,
}) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    throw Exception("User is not logged in.");
  }

  final wasitUserId = await ApiService.getCurrentUserId();

  if (wasitUserId == null) {
    throw Exception("Wasit user not found.");
  }

  final reportId = report["id"]?.toString();
  final reportOwnerId =
    (report["createdById"] ?? report["ownerId"])?.toString();

  if (reportId == null ||
      reportId.isEmpty ||
      reportOwnerId == null ||
      reportOwnerId.isEmpty) {
    throw Exception("Report information is missing.");
  }

  if (reportOwnerId == wasitUserId) {
    throw Exception("You cannot claim your own report.");
  }

  if (report["type"]?.toString().toLowerCase() != "found") {
    throw Exception("You can only claim found items.");
  }

  final claimData = {
  "reportId": reportId,
  "reportOwnerId": reportOwnerId,
  "claimantId": wasitUserId,
  "userId": user.uid,
  "claimantName": user.displayName ?? user.email ?? "User",
  "title": report["title"] ?? "",
  "imageUrl": report["imageUrl"] ?? "",
  "details": details,
  "status": "pending",
  "createdAt": FieldValue.serverTimestamp(),
};

log("Claim Data: $claimData");
log("Firebase UID: ${user.uid}");
log("Firebase Project ID: ${Firebase.app().options.projectId}");
try {
  await firestore.collection("claims").add(claimData);
  log("Claim Created Successfully");
} catch (e) {
  log("Create Claim Error: $e");
  rethrow;
}
}

Future<void> markItemReturned({
  required String reportId,
  required String claimId,
}) async {
  final wasitUserId = await ApiService.getCurrentUserId();

  if (wasitUserId == null) {
    throw Exception("Wasit user not found.");
  }

  final claimRef = firestore.collection("claims").doc(claimId);

  await firestore.runTransaction((transaction) async {
    final claimDoc = await transaction.get(claimRef);

    if (!claimDoc.exists) {
      throw Exception("Claim not found.");
    }

    final data = claimDoc.data()!;

    if (data["reportId"]?.toString() != reportId ||
        data["reportOwnerId"]?.toString() != wasitUserId) {
      throw Exception("You are not authorized to update this claim.");
    }

    if (data["status"] != "approved") {
      throw Exception("Approve the claim before marking it returned.");
    }

    transaction.update(claimRef, {
      "status": "returned",
      "returnedAt": FieldValue.serverTimestamp(),
    });
  });
}
    Future<List<Map<String, dynamic>>> getMyClaims() async {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception("User is not logged in.");
      }

      final snapshot = await firestore
          .collection("claims")
          .where("userId", isEqualTo: user.uid)
          .get();

      final claims = <Map<String, dynamic>>[];

      for (final doc in snapshot.docs) {
        final data = doc.data();
        data["id"] = doc.id;
        claims.add(data);
      }

      return claims;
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
