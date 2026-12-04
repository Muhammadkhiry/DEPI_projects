import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart' show DioException;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_health_app/core/constants/firestore_paths.dart';
import 'package:smart_health_app/core/errors/failures.dart';
import 'package:smart_health_app/features/auth/presentation/data/models/user_model.dart';
import 'package:smart_health_app/features/medical_records/data/services/cloudinary_upload_service.dart';

import '../../domain/repos/auth_repo.dart';

class AuthRepoImpl implements AuthRepo {
  final FirebaseAuth firebaseAuth;
  final FirebaseFirestore firestore;

  /// Profile photos are uploaded to Cloudinary (the same service the medical
  /// records use). Firebase Storage is not enabled on the project because it
  /// needs the paid Blaze plan.
  /// TODO: move this service to `core/` so Auth does not depend on a feature.
  final CloudinaryUploadService imageUploader;

  AuthRepoImpl({
    required this.firebaseAuth,
    FirebaseFirestore? firestore,
    CloudinaryUploadService? imageUploader,
  }) : firestore = firestore ?? FirebaseFirestore.instance,
       imageUploader = imageUploader ?? CloudinaryUploadService();

  @override
  Future<Either<Failure, void>> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(ServerFailure.fromFirebaseAuth(e.code));
    } catch (e) {
      return Left(ServerFailure('An error occurred during login.'));
    }
  }

  @override
  Future<Either<Failure, void>> signUpWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final credential = await firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user != null) {
        await user.updateDisplayName(name);
        await user.sendEmailVerification();

        final userModel = UserModel(
          uid: user.uid,
          email: email,
          name: name,
          isProfileCompleted: false,
          createdAt: DateTime.now(),
        );

        await firestore
            .collection(FirestorePaths.users)
            .doc(user.uid)
            .set(userModel.toFirestore(), SetOptions(merge: true));
      }

      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(ServerFailure.fromFirebaseAuth(e.code));
    } catch (e) {
      return Left(ServerFailure('An error occurred during sign up.'));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail({
    required String email,
  }) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(ServerFailure.fromFirebaseAuth(e.code));
    } catch (e) {
      return Left(ServerFailure('An error occurred.'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await firebaseAuth.signOut();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to log out.'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount({
    required String password,
  }) async {
    try {
      final user = firebaseAuth.currentUser;
      final email = user?.email;
      if (user == null || email == null) {
        return Left(ServerFailure('User is not authenticated.'));
      }

      // 1. Prove it is the owner (Firebase also requires a recent login to
      //    delete an account).
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );

      final uid = user.uid;

      // 2. Delete the user's data while still signed in: the security rules
      //    only allow the owner to delete it.
      //    Note: images uploaded to Cloudinary (profile photo, record scans)
      //    cannot be deleted from the app (it needs a secret key), only their
      //    links disappear with the Firestore data.
      //    TODO(Dev3/Dev4/Dev5): add any new collection that stores the user's
      //    data here (e.g. blood requests).
      final userDoc = firestore.collection(FirestorePaths.users).doc(uid);
      await _deleteQuery(userDoc.collection(FirestorePaths.records));
      await _deleteQuery(userDoc.collection(FirestorePaths.donations));
      await _deleteQuery(
        firestore
            .collection(FirestorePaths.appointments)
            .where('userId', isEqualTo: uid),
      );
      await _deleteQuery(
        firestore
            .collection(FirestorePaths.slots)
            .where('userId', isEqualTo: uid),
      );
      await userDoc.delete();

      // 3. Finally delete the Auth account. This signs the user out, so the
      //    router sends them back to the login screen by itself.
      await user.delete();
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(ServerFailure.fromFirebaseAuth(e.code));
    } on FirebaseException catch (e) {
      return Left(ServerFailure('Could not delete your data (${e.code}).'));
    } catch (e) {
      return Left(ServerFailure('Failed to delete the account.'));
    }
  }

  /// Deletes every document matched by [query], in batches (Firestore allows
  /// at most 500 writes per batch).
  Future<void> _deleteQuery(Query<Map<String, dynamic>> query) async {
    while (true) {
      final snapshot = await query.limit(400).get();
      if (snapshot.docs.isEmpty) return;
      final batch = firestore.batch();
      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  @override
  Future<Either<Failure, void>> completeProfile({
    required String name,
    required String phoneNumber,
    required String bloodType,
    File? imageFile,
  }) async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) {
        return Left(ServerFailure('User is not authenticated.'));
      }

      String? imageUrl;

      if (imageFile != null) {
        imageUrl = await imageUploader.uploadImage(imageFile.path);
      }

      final updateData = {
        'name': name,
        'phoneNumber': phoneNumber,
        'bloodType': bloodType,
        'isProfileCompleted': true,
        'profilePicUrl': ?imageUrl,
      };

      await firestore
          .collection(FirestorePaths.users)
          .doc(user.uid)
          .update(updateData);
      await user.updateDisplayName(name);

      return const Right(null);
    } on DioException {
      return Left(
        ServerFailure(
          'Could not upload the photo. Check your internet connection and try again.',
        ),
      );
    } catch (e) {
      return Left(ServerFailure('Failed to complete profile: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> updateUserProfile({
    String? name,
    String? phone,
    String? bloodType,
    bool? isWillingToDonate,
    File? imageFile,
    String? dateOfBirth,
    String? gender,
    String? allergies,
    String? chronicConditions,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? emergencyContactRelationship,
  }) async {
    try {
      final uid = firebaseAuth.currentUser?.uid;
      if (uid == null) return Left(ServerFailure('User not logged in'));

      Map<String, dynamic> updatedData = {};

      if (name != null) updatedData['name'] = name;
      if (phone != null) updatedData['phoneNumber'] = phone;
      if (bloodType != null) updatedData['bloodType'] = bloodType;
      if (dateOfBirth != null) updatedData['dateOfBirth'] = dateOfBirth;
      if (gender != null) updatedData['gender'] = gender;
      if (allergies != null) updatedData['allergies'] = allergies;
      if (chronicConditions != null) {
        updatedData['chronicConditions'] = chronicConditions;
      }
      if (emergencyContactName != null) {
        updatedData['emergencyContactName'] = emergencyContactName;
      }
      if (emergencyContactPhone != null) {
        updatedData['emergencyContactPhone'] = emergencyContactPhone;
      }
      if (emergencyContactRelationship != null) {
        updatedData['emergencyContactRelationship'] =
            emergencyContactRelationship;
      }
      if (isWillingToDonate != null) {
        updatedData['isWillingToDonate'] = isWillingToDonate;
      }

      // رفع الصورة الجديدة لو تم اختيارها
      if (imageFile != null) {
        updatedData['profilePicUrl'] = await imageUploader.uploadImage(
          imageFile.path,
        );
      }

      await firestore
          .collection(FirestorePaths.users)
          .doc(uid)
          .update(updatedData);
      return const Right(null);
    } on DioException {
      return Left(
        ServerFailure(
          'Could not upload the photo. Check your internet connection and try again.',
        ),
      );
    } catch (e) {
      return Left(ServerFailure('Failed to update profile: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, UserModel>> getUserData() async {
    try {
      final uid = firebaseAuth.currentUser?.uid;
      if (uid == null) {
        return Left(ServerFailure('User not logged in'));
      }

      final doc = await firestore
          .collection(FirestorePaths.users)
          .doc(uid)
          .get();
      if (!doc.exists || doc.data() == null) {
        return Left(ServerFailure('User data not found'));
      }

      final userModel = UserModel.fromFirestore(doc);
      return Right(userModel);
    } catch (e) {
      return Left(ServerFailure('Failed to fetch user data: ${e.toString()}'));
    }
  }
}
