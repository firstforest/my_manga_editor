import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:my_manga_editor_data/service/firebase/model/cloud_app_config.dart';
import 'package:my_manga_editor_data/service/firebase/model/cloud_delta.dart';
import 'package:my_manga_editor_data/service/firebase/model/cloud_manga.dart';
import 'package:my_manga_editor_data/service/firebase/model/cloud_manga_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'firebase_service.g.dart';

/// Service for Firebase Firestore CRUD operations
/// Handles all cloud storage interactions for manga data
class FirebaseService {
  FirebaseService({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  /// Get the current authenticated user's UID
  /// Throws FirebaseServiceException if user is not authenticated
  String get _userId {
    final user = _auth.currentUser;
    if (user == null) {
      throw FirebaseServiceException('User not authenticated');
    }
    return user.uid;
  }

  /// Get reference to user's mangas collection
  CollectionReference<Map<String, dynamic>> get _mangasCollection {
    return _firestore.collection('users').doc(_userId).collection('mangas');
  }

  /// アプリ全体のリモート設定 (`config/app`) を購読する。
  /// ユーザー認証に依存しないグローバル設定のため、`_userId` は使わない。
  /// ドキュメントが存在しない場合は null を流す。
  Stream<CloudAppConfig?> watchAppConfig() {
    return _firestore.collection('config').doc('app').snapshots().map(
        (snapshot) =>
            snapshot.exists ? CloudAppConfigExt.fromFirestore(snapshot) : null);
  }

  /// Get reference to deltas subcollection of a manga
  CollectionReference<Map<String, dynamic>> _deltasCollection(String mangaId) {
    return _mangasCollection.doc(mangaId).collection('deltas');
  }

  /// Upload a manga to Firestore
  /// Creates a new document if id is provided but doesn't exist
  /// Updates existing document if it exists
  Future<void> uploadManga(CloudManga manga) async {
    try {
      final docRef = _mangasCollection.doc(manga.id);
      await docRef.set(manga.toFirestore(), SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to upload manga: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Upload a manga page to Firestore
  /// Creates or updates a page in the manga's pages subcollection
  Future<void> uploadMangaPage(CloudMangaPage page) async {
    try {
      final pageRef =
          _mangasCollection.doc(page.mangaId).collection('pages').doc(page.id);
      await pageRef.set(page.toFirestore(), SetOptions(merge: true));
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to upload manga page: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Delete a manga and all its pages from Firestore
  /// Uses batch write to delete manga document and all subcollection documents
  Future<void> deleteManga(String mangaId) async {
    try {
      final batch = _firestore.batch();

      // Delete all deltas first
      final deltasSnapshot = await _deltasCollection(mangaId).get();
      for (final doc in deltasSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Delete all pages
      final pagesSnapshot =
          await _mangasCollection.doc(mangaId).collection('pages').get();
      for (final doc in pagesSnapshot.docs) {
        batch.delete(doc.reference);
      }

      // Delete manga document
      batch.delete(_mangasCollection.doc(mangaId));

      await batch.commit();
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to delete manga: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Delete a manga page from Firestore
  Future<void> deleteMangaPage(String mangaId, String pageId) async {
    try {
      await _mangasCollection
          .doc(mangaId)
          .collection('pages')
          .doc(pageId)
          .delete();
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to delete manga page: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Fetch all mangas for the current user
  /// Returns a list of CloudManga objects
  Future<List<CloudManga>> fetchUserMangas() async {
    try {
      final snapshot = await _mangasCollection.get();
      return snapshot.docs
          .map((doc) => CloudMangaExt.fromFirestore(doc))
          .toList();
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to fetch user mangas: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Fetch all pages for a specific manga
  /// Returns a list of CloudMangaPage objects ordered by pageIndex
  Future<List<CloudMangaPage>> fetchMangaPages(String mangaId) async {
    try {
      final snapshot = await _mangasCollection
          .doc(mangaId)
          .collection('pages')
          .orderBy('pageIndex')
          .get();
      return snapshot.docs
          .map((doc) => CloudMangaPageExt.fromFirestore(doc, mangaId))
          .toList();
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to fetch manga pages: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Fetch a specific manga by ID
  /// Returns null if manga doesn't exist
  Future<CloudManga?> fetchManga(String mangaId) async {
    try {
      final snapshot = await _mangasCollection.doc(mangaId).get();
      if (!snapshot.exists) {
        return null;
      }
      return CloudMangaExt.fromFirestore(snapshot);
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to fetch manga: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Fetch a specific manga page by ID
  /// Returns null if page doesn't exist
  Future<CloudMangaPage?> fetchMangaPage(String mangaId, String pageId) async {
    try {
      final snapshot = await _mangasCollection
          .doc(mangaId)
          .collection('pages')
          .doc(pageId)
          .get();
      if (!snapshot.exists) {
        return null;
      }
      return CloudMangaPageExt.fromFirestore(snapshot, mangaId);
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to fetch manga page: ${e.message}',
        code: e.code,
      );
    }
  }

  // ============================================================================
  // Create Operations (return document IDs)
  // ============================================================================

  /// Create a new manga document with auto-generated ID
  /// Returns the generated document ID
  Future<String> createManga(CloudManga manga) async {
    try {
      final docRef = _mangasCollection.doc();
      // 差し替えるのは採番された ID だけ。フィールドを手で写すと
      // モデルに項目が増えたときに書き漏らすため copyWith を使う。
      final mangaWithId = manga.copyWith(id: docRef.id);
      await docRef.set(mangaWithId.toFirestore());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to create manga: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Create a new manga page document with auto-generated ID
  /// Returns the generated document ID
  Future<String> createMangaPage(String mangaId, CloudMangaPage page) async {
    try {
      final docRef = _mangasCollection.doc(mangaId).collection('pages').doc();
      final pageWithId = CloudMangaPage(
        id: docRef.id,
        mangaId: page.mangaId,
        pageIndex: page.pageIndex,
        createdAt: page.createdAt,
        updatedAt: page.updatedAt,
      );
      await docRef.set(pageWithId.toFirestore());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to create manga page: ${e.message}',
        code: e.code,
      );
    }
  }

  // ============================================================================
  // Update Operations
  // ============================================================================

  /// Update specific fields of a manga document
  Future<void> updateManga(String mangaId, Map<String, dynamic> updates) async {
    try {
      // Add updatedAt timestamp
      final updatesWithTimestamp = {
        ...updates,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await _mangasCollection.doc(mangaId).update(updatesWithTimestamp);
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to update manga: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Add a tag to a manga document.
  ///
  /// 配列全体を read-modify-write すると、2 端末が別のタグを同時に足したときに
  /// 後勝ちで片方が消える。`FieldValue.arrayUnion` で差分だけを送ることでこれを避ける。
  /// 既に同じタグがあれば何も起きない (冪等)。
  Future<void> addMangaTag(String mangaId, String tag) async {
    try {
      await _mangasCollection.doc(mangaId).update({
        'tags': FieldValue.arrayUnion([tag]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to add manga tag: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Remove a tag from a manga document.
  ///
  /// `addMangaTag` と同じ理由で `FieldValue.arrayRemove` を使う。
  /// 存在しないタグを指定しても何も起きない (冪等)。
  Future<void> removeMangaTag(String mangaId, String tag) async {
    try {
      await _mangasCollection.doc(mangaId).update({
        'tags': FieldValue.arrayRemove([tag]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to remove manga tag: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Update specific fields of a manga page document
  Future<void> updateMangaPage(
      String mangaId, String pageId, Map<String, dynamic> updates) async {
    try {
      // Add updatedAt timestamp
      final updatesWithTimestamp = {
        ...updates,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await _mangasCollection
          .doc(mangaId)
          .collection('pages')
          .doc(pageId)
          .update(updatesWithTimestamp);
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to update manga page: ${e.message}',
        code: e.code,
      );
    }
  }

  // ============================================================================
  // Reactive Stream Operations
  // ============================================================================

  /// Watch a specific manga document (reactive)
  /// Returns a stream that emits updates whenever the manga changes
  Stream<CloudManga?> watchManga(String mangaId) {
    try {
      return _mangasCollection.doc(mangaId).snapshots().map((snapshot) {
        if (!snapshot.exists) return null;
        return CloudMangaExt.fromFirestore(snapshot);
      });
    } catch (e) {
      throw FirebaseServiceException('Failed to watch manga: $e');
    }
  }

  /// Watch all mangas for a specific user (reactive)
  /// Returns a stream that emits updates whenever any manga changes
  Stream<List<CloudManga>> watchAllMangas(String userId) {
    try {
      return _mangasCollection.snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => CloudMangaExt.fromFirestore(doc))
            .toList();
      });
    } catch (e) {
      throw FirebaseServiceException('Failed to watch all mangas: $e');
    }
  }

  /// Watch a specific manga page document (reactive)
  /// Returns a stream that emits updates whenever the page changes
  Stream<CloudMangaPage?> watchMangaPage(String pageId) {
    try {
      // Note: We need to find the page across all mangas
      // This is not efficient - better to pass mangaId
      // For now, this is a placeholder implementation
      throw UnimplementedError(
          'watchMangaPage without mangaId is not efficient. Use watchMangaPageWithMangaId instead.');
    } catch (e) {
      throw FirebaseServiceException('Failed to watch manga page: $e');
    }
  }

  /// Watch a specific manga page document (reactive) with mangaId
  /// Returns a stream that emits updates whenever the page changes
  Stream<CloudMangaPage?> watchMangaPageWithMangaId(
      String mangaId, String pageId) {
    try {
      return _mangasCollection
          .doc(mangaId)
          .collection('pages')
          .doc(pageId)
          .snapshots()
          .map((snapshot) {
        if (!snapshot.exists) return null;
        return CloudMangaPageExt.fromFirestore(snapshot, mangaId);
      });
    } catch (e) {
      throw FirebaseServiceException('Failed to watch manga page: $e');
    }
  }

  /// Watch all pages for a specific manga (reactive)
  /// Returns a stream that emits updates whenever any page changes
  Stream<List<CloudMangaPage>> watchMangaPages(String mangaId) {
    try {
      return _mangasCollection
          .doc(mangaId)
          .collection('pages')
          .orderBy('pageIndex')
          .snapshots()
          .map((snapshot) {
        return snapshot.docs
            .map((doc) => CloudMangaPageExt.fromFirestore(doc, mangaId))
            .toList();
      });
    } catch (e) {
      throw FirebaseServiceException('Failed to watch manga pages: $e');
    }
  }

  // ============================================================================
  // Delta CRUD Operations
  // ============================================================================

  /// Create a new delta document with auto-generated ID
  /// Returns the generated document ID
  Future<String> createDelta(String mangaId, CloudDelta delta) async {
    try {
      final docRef = _deltasCollection(mangaId).doc();
      final deltaWithId = CloudDelta(
        id: docRef.id,
        mangaId: mangaId,
        ops: delta.ops,
        fieldName: delta.fieldName,
        pageId: delta.pageId,
        createdAt: delta.createdAt,
        updatedAt: delta.updatedAt,
      );
      await docRef.set(deltaWithId.toFirestore());
      return docRef.id;
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to create delta: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Update a delta document
  Future<void> updateDelta(
      String mangaId, String deltaId, Map<String, dynamic> updates) async {
    try {
      final updatesWithTimestamp = {
        ...updates,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      await _deltasCollection(mangaId)
          .doc(deltaId)
          .update(updatesWithTimestamp);
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to update delta: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Delete a delta document
  Future<void> deleteDelta(String mangaId, String deltaId) async {
    try {
      await _deltasCollection(mangaId).doc(deltaId).delete();
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to delete delta: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Fetch all deltas for a manga
  Future<List<CloudDelta>> fetchDeltas(String mangaId) async {
    try {
      final snapshot = await _deltasCollection(mangaId).get();
      return snapshot.docs
          .map((doc) => CloudDeltaExt.fromFirestore(doc, mangaId))
          .toList();
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to fetch deltas: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Fetch a specific delta by ID
  Future<CloudDelta?> fetchDelta(String mangaId, String deltaId) async {
    try {
      final snapshot = await _deltasCollection(mangaId).doc(deltaId).get();
      if (!snapshot.exists) {
        return null;
      }
      return CloudDeltaExt.fromFirestore(snapshot, mangaId);
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to fetch delta: ${e.message}',
        code: e.code,
      );
    }
  }

  /// Watch a specific delta document (reactive)
  Stream<CloudDelta?> watchDelta(String mangaId, String deltaId) {
    try {
      return _deltasCollection(mangaId)
          .doc(deltaId)
          .snapshots()
          .map((snapshot) {
        if (!snapshot.exists) return null;
        return CloudDeltaExt.fromFirestore(snapshot, mangaId);
      });
    } catch (e) {
      throw FirebaseServiceException('Failed to watch delta: $e');
    }
  }

  /// Watch all deltas for a manga (reactive)
  Stream<List<CloudDelta>> watchDeltas(String mangaId) {
    try {
      return _deltasCollection(mangaId).snapshots().map((snapshot) {
        return snapshot.docs
            .map((doc) => CloudDeltaExt.fromFirestore(doc, mangaId))
            .toList();
      });
    } catch (e) {
      throw FirebaseServiceException('Failed to watch deltas: $e');
    }
  }

  // ============================================================================
  // Batch Operations
  // ============================================================================

  /// Create a new batch write operation
  /// Use this for atomic multi-document updates
  FirebaseBatchWrapper batch() {
    return FirebaseBatchWrapper(_firestore.batch(), _mangasCollection);
  }
}

/// Wrapper for WriteBatch to provide a cleaner API for manga/page updates
class FirebaseBatchWrapper {
  FirebaseBatchWrapper(this._batch, this._mangasCollection);

  final WriteBatch _batch;
  final CollectionReference<Map<String, dynamic>> _mangasCollection;

  /// Update a page in the batch
  void update(String pageId, Map<String, dynamic> updates) {
    // Note: This is simplified - in reality we'd need mangaId too
    // For now, assume pageId is globally unique or we track mangaId separately
    throw UnimplementedError(
        'Batch update needs mangaId. Use updatePage(mangaId, pageId, updates) instead.');
  }

  /// Update a page in the batch with mangaId
  void updatePage(String mangaId, String pageId, Map<String, dynamic> updates) {
    final pageRef =
        _mangasCollection.doc(mangaId).collection('pages').doc(pageId);
    _batch.update(pageRef, {
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete a page in the batch
  void deletePage(String mangaId, String pageId) {
    _batch
        .delete(_mangasCollection.doc(mangaId).collection('pages').doc(pageId));
  }

  /// Update a delta in the batch
  void updateDelta(
      String mangaId, String deltaId, Map<String, dynamic> updates) {
    _batch.update(_deltaRef(mangaId, deltaId), {
      ...updates,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete a delta in the batch
  void deleteDelta(String mangaId, String deltaId) {
    _batch.delete(_deltaRef(mangaId, deltaId));
  }

  DocumentReference<Map<String, dynamic>> _deltaRef(
      String mangaId, String deltaId) {
    return _mangasCollection.doc(mangaId).collection('deltas').doc(deltaId);
  }

  /// Commit the batch
  Future<void> commit() async {
    try {
      await _batch.commit();
    } on FirebaseException catch (e) {
      throw FirebaseServiceException(
        'Failed to commit batch: ${e.message}',
        code: e.code,
      );
    }
  }
}

/// Exception thrown when Firebase operations fail
class FirebaseServiceException implements Exception {
  FirebaseServiceException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => code != null ? '[$code] $message' : message;
}

/// Provider for FirebaseFirestore instance
@riverpod
FirebaseFirestore firebaseFirestore(Ref ref) {
  return FirebaseFirestore.instance;
}

/// Provider for FirebaseService
@riverpod
FirebaseService firebaseService(Ref ref) {
  return FirebaseService(
    firestore: ref.watch(firebaseFirestoreProvider),
    auth: FirebaseAuth.instance,
  );
}
