import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:reviews_app/features/review/models/post_model.dart';
import 'package:reviews_app/features/review/models/reply_model.dart';
import 'package:reviews_app/features/review/models/post_comment_model.dart';
import 'package:reviews_app/localization/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../utils/logging/logger.dart';

class PostRepository extends GetxController {
  static PostRepository get instance => Get.find();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Collection reference
  CollectionReference get _postsCollection => _firestore.collection('Posts');

  /// Create a new post
  Future<void> createPost(PostModel post) async {
    try {
      await _postsCollection.doc(post.id).set(post.toMap());
    } catch (e) {
      throw '${txt.failedToCreatePost}: $e';
    }
  }

  /// Get posts paginated
  Future<({List<PostModel> posts, DocumentSnapshot? lastDoc})> fetchPosts({
    int limit = 10,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _postsCollection
          .where('IsVisibleToUsers', isEqualTo: true)
          .orderBy('timestamp', descending: true);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.limit(limit).get();
      final posts = snapshot.docs
          .map((doc) => PostModel.fromSnapshot(doc))
          .toList();
      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      return (posts: posts, lastDoc: lastDoc);
    } catch (e) {
      throw '${txt.somethingWentWrong}: $e';
    }
  }

  /// Get comments paginated
  Future<(List<PostCommentModel>, DocumentSnapshot?)> fetchComments({
    required String postId,
    int limit = 15,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _postsCollection
          .doc(postId)
          .collection('Comments')
          .orderBy('timestamp', descending: true);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.limit(limit).get();

      if (snapshot.docs.isEmpty) {
        return (<PostCommentModel>[], null);
      }

      final comments = snapshot.docs
          .map((doc) => PostCommentModel.fromSnapshot(doc))
          .toList();

      return (comments, snapshot.docs.last);
    } catch (e) {
      throw '${txt.somethingWentWrong}: $e';
    }
  }

  /// Get real-time stream for all posts (Newest first)
  Stream<List<PostModel>> getAllPostsStream({int limit = 10}) {
    return _postsCollection
        .where('IsVisibleToUsers', isEqualTo: true)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PostModel.fromSnapshot(doc))
              .toList();
        });
  }

  /// Get top posts (Most Liked & Newest)
  Stream<List<PostModel>> getTopPostsStream({int limit = 10}) {
    try {
      return _postsCollection
          .where('IsVisibleToUsers', isEqualTo: true)
          .orderBy('likeCount', descending: true)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) => PostModel.fromSnapshot(doc))
                .toList();
          });
    } catch (e) {
      // Fallback if index missing
      return _postsCollection
          .where('IsVisibleToUsers', isEqualTo: true)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .snapshots()
          .map((snapshot) {
            return snapshot.docs
                .map((doc) => PostModel.fromSnapshot(doc))
                .toList();
          });
    }
  }

  /// Get a single post by ID
  Future<PostModel?> getPostById(String postId) async {
    try {
      final doc = await _postsCollection.doc(postId).get();
      if (doc.exists) {
        return PostModel.fromSnapshot(
          doc as DocumentSnapshot<Map<String, dynamic>>,
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Get real-time stream for a single post
  Stream<PostModel?> getPostStream(String postId) {
    return _postsCollection.doc(postId).snapshots().map((doc) {
      if (doc.exists) {
        return PostModel.fromSnapshot(
          doc as DocumentSnapshot<Map<String, dynamic>>,
        );
      }
      return null;
    });
  }

  /// Get posts by user
  Stream<List<PostModel>> getPostsByUser(String userId) {
    return _postsCollection
        .where('IsVisibleToUsers', isEqualTo: true)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PostModel.fromSnapshot(doc))
              .toList();
        });
  }

  /// Get posts saved by user
  Stream<List<PostModel>> getSavedPosts(String userId) {
    return _postsCollection
        .where('IsVisibleToUsers', isEqualTo: true)
        .where('savedBy', arrayContains: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PostModel.fromSnapshot(doc))
              .toList();
        });
  }

  /// Get featured posts
  Stream<List<PostModel>> getFeaturedPostsStream() {
    return _postsCollection
        .where('IsVisibleToUsers', isEqualTo: true)
        .where('isFeatured', isEqualTo: true)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PostModel.fromSnapshot(doc))
              .toList();
        });
  }

  /// Toggle like on post
  Future<void> toggleLike(String postId, String userId) async {
    try {
      final postRef = _postsCollection.doc(postId);

      await _firestore.runTransaction((transaction) async {
        final postDoc = await transaction.get(postRef);

        if (!postDoc.exists) return;

        final data = postDoc.data() as Map<String, dynamic>;
        final likedBy = List<String>.from(data['likedBy'] ?? []);
        final isLiked = likedBy.contains(userId);

        if (isLiked) {
          likedBy.remove(userId);
          transaction.update(postRef, {
            'likedBy': likedBy,
            'likeCount': FieldValue.increment(-1),
          });
        } else {
          likedBy.add(userId);
          transaction.update(postRef, {
            'likedBy': likedBy,
            'likeCount': FieldValue.increment(1),
          });
        }
      });
    } catch (e) {
      throw '${txt.failedToToggleLike}: $e';
    }
  }

  /// Toggle save on post
  Future<void> toggleSave(String postId, String userId) async {
    try {
      final postRef = _postsCollection.doc(postId);

      await _firestore.runTransaction((transaction) async {
        final postDoc = await transaction.get(postRef);

        if (!postDoc.exists) return;

        final data = postDoc.data() as Map<String, dynamic>;
        final savedBy = List<String>.from(data['savedBy'] ?? []);
        final isSaved = savedBy.contains(userId);

        if (isSaved) {
          savedBy.remove(userId);
        } else {
          savedBy.add(userId);
        }

        transaction.update(postRef, {'savedBy': savedBy});
      });
    } catch (e) {
      throw '${txt.failedToToggleSave}: $e';
    }
  }

  /// Add comment to post
  Future<void> addComment(
    String postId,
    String comment,
    String userId,
    String userName,
    String userAvatar,
  ) async {
    try {
      final commentId = DateTime.now().millisecondsSinceEpoch.toString();

      await _postsCollection
          .doc(postId)
          .collection('Comments')
          .doc(commentId)
          .set({
            'id': commentId,
            'postId': postId,
            'userId': userId,
            'userName': userName,
            'userAvatar': userAvatar,
            'comment': comment,
            'timestamp': FieldValue.serverTimestamp(),
          });

      // Increment comment count
      await _postsCollection.doc(postId).update({
        'commentCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw '${txt.failedToAddComment}: $e';
    }
  }

  /// Get comments for a post
  Stream<List<PostCommentModel>> getCommentsStream(String postId) {
    return _postsCollection
        .doc(postId)
        .collection('Comments')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => PostCommentModel.fromSnapshot(doc))
              .toList();
        });
  }

  /// Increment share count
  Future<void> incrementShareCount(String postId) async {
    try {
      await _postsCollection.doc(postId).update({
        'shareCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw '${txt.failedToIncrementShareCount}: $e';
    }
  }

  /// Update post
  Future<void> updatePost(String postId, Map<String, dynamic> updates) async {
    try {
      await _postsCollection.doc(postId).update(updates);
    } catch (e) {
      throw '${txt.failedToUpdatePost}: $e';
    }
  }

  /// Toggle like on comment
  Future<void> toggleCommentLike(
    String postId,
    String commentId,
    String userId,
  ) async {
    try {
      final commentRef = _postsCollection
          .doc(postId)
          .collection('Comments')
          .doc(commentId);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(commentRef);
        if (!snapshot.exists) return;

        final data = snapshot.data() as Map<String, dynamic>;
        final likes = List<String>.from(data['likes'] ?? []);
        final dislikes = List<String>.from(data['dislikes'] ?? []);

        if (dislikes.contains(userId)) {
          dislikes.remove(userId);
        }

        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }

        transaction.update(commentRef, {'likes': likes, 'dislikes': dislikes});
      });
    } catch (e) {
      throw '${txt.failedToToggleCommentLike}: $e';
    }
  }

  /// Toggle dislike on comment
  Future<void> toggleCommentDislike(
    String postId,
    String commentId,
    String userId,
  ) async {
    try {
      final commentRef = _postsCollection
          .doc(postId)
          .collection('Comments')
          .doc(commentId);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(commentRef);
        if (!snapshot.exists) return;

        final data = snapshot.data() as Map<String, dynamic>;
        final likes = List<String>.from(data['likes'] ?? []);
        final dislikes = List<String>.from(data['dislikes'] ?? []);

        if (likes.contains(userId)) {
          likes.remove(userId);
        }

        if (dislikes.contains(userId)) {
          dislikes.remove(userId);
        } else {
          dislikes.add(userId);
        }

        transaction.update(commentRef, {'likes': likes, 'dislikes': dislikes});
      });
    } catch (e) {
      throw '${txt.failedToToggleCommentDislike}: $e';
    }
  }

  /// Add reply to comment
  Future<void> addReply(
    String postId,
    String commentId,
    ReplyModel reply,
  ) async {
    try {
      final commentRef = _postsCollection
          .doc(postId)
          .collection('Comments')
          .doc(commentId);
      final replyRef = commentRef.collection('Replies').doc(reply.id);

      await _firestore.runTransaction((transaction) async {
        transaction.set(replyRef, reply.toJson());
        transaction.update(commentRef, {
          'repliesCount': FieldValue.increment(1),
        });

        // Also increment total post replies count if needed, or just rely on UI summing it up?
        // PostModel has repliesCount field now? It typically sums up total comments + replies.
        // Let's update main post stats too.
        final postRef = _postsCollection.doc(postId);
        transaction.update(postRef, {'repliesCount': FieldValue.increment(1)});
      });
    } catch (e) {
      throw '${txt.failedToAddReply}: $e';
    }
  }

  /// Get replies stream
  Stream<List<ReplyModel>> getRepliesStream(String postId, String commentId) {
    return _postsCollection
        .doc(postId)
        .collection('Comments')
        .doc(commentId)
        .collection('Replies')
        .orderBy(
          'timestamp',
          descending: false,
        ) // Oldest first for replies usually
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ReplyModel.fromSnapshot(doc))
              .toList();
        });
  }

  /// Toggle like on reply
  Future<void> toggleReplyLike(
    String postId,
    String commentId,
    String replyId,
    String userId,
  ) async {
    try {
      final replyRef = _postsCollection
          .doc(postId)
          .collection('Comments')
          .doc(commentId)
          .collection('Replies')
          .doc(replyId);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(replyRef);
        if (!snapshot.exists) return;

        final data = snapshot.data() as Map<String, dynamic>;
        final likes = List<String>.from(data['likes'] ?? []);
        final dislikes = List<String>.from(data['dislikes'] ?? []);

        if (dislikes.contains(userId)) {
          dislikes.remove(userId);
        }

        if (likes.contains(userId)) {
          likes.remove(userId);
        } else {
          likes.add(userId);
        }

        transaction.update(replyRef, {'likes': likes, 'dislikes': dislikes});
      });
    } catch (e) {
      throw 'Failed to toggle reply like: $e';
    }
  }

  /// Toggle dislike on reply
  Future<void> toggleReplyDislike(
    String postId,
    String commentId,
    String replyId,
    String userId,
  ) async {
    try {
      final replyRef = _postsCollection
          .doc(postId)
          .collection('Comments')
          .doc(commentId)
          .collection('Replies')
          .doc(replyId);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(replyRef);
        if (!snapshot.exists) return;

        final data = snapshot.data() as Map<String, dynamic>;
        final likes = List<String>.from(data['likes'] ?? []);
        final dislikes = List<String>.from(data['dislikes'] ?? []);

        if (likes.contains(userId)) {
          likes.remove(userId);
        }

        if (dislikes.contains(userId)) {
          dislikes.remove(userId);
        } else {
          dislikes.add(userId);
        }

        transaction.update(replyRef, {'likes': likes, 'dislikes': dislikes});
      });
    } catch (e) {
      throw 'Failed to toggle reply dislike: $e';
    }
  }

  /// Get posts for creator
  Future<List<PostModel>> fetchUserPosts(String userId) async {
    try {
      final snapshot = await _postsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw 'Failed to fetch user posts: $e';
    }
  }

  Future<void> updateComment(
    String postId,
    String commentId,
    String newText,
  ) async {
    try {
      await _postsCollection
          .doc(postId)
          .collection('Comments')
          .doc(commentId)
          .update({'comment': newText});
    } catch (e) {
      throw 'Failed to update comment: $e';
    }
  }

  /// Update reply
  Future<void> updateReply(
    String postId,
    String commentId,
    String replyId,
    String newText,
  ) async {
    try {
      await _postsCollection
          .doc(postId)
          .collection('Comments')
          .doc(commentId)
          .collection('Replies')
          .doc(replyId)
          .update({'replyText': newText});
    } catch (e) {
      throw 'Failed to update reply: $e';
    }
  }

  /// Delete reply
  Future<void> deleteReply(
    String postId,
    String commentId,
    String replyId,
  ) async {
    try {
      final commentRef = _postsCollection
          .doc(postId)
          .collection('Comments')
          .doc(commentId);
      final replyRef = commentRef.collection('Replies').doc(replyId);

      await _firestore.runTransaction((transaction) async {
        transaction.delete(replyRef);
        transaction.update(commentRef, {
          'repliesCount': FieldValue.increment(-1),
        });

        // Update post level count if needed (assuming post.commentCount includes replies?)
        // If post.commentCount is strictly Comments + Replies, we should decrement.
        // Usually commentCount is just top-level comments or total "responses".
        // Let's assume it tracks total like addReply does.
        final postRef = _postsCollection.doc(postId);
        transaction.update(postRef, {'repliesCount': FieldValue.increment(-1)});
      });
    } catch (e) {
      throw 'Failed to delete reply: $e';
    }
  }

  /// Delete comment
  Future<void> deleteComment(String postId, String commentId) async {
    try {
      await _postsCollection
          .doc(postId)
          .collection('Comments')
          .doc(commentId)
          .delete();

      // Decrement comment count
      await _postsCollection.doc(postId).update({
        'commentCount': FieldValue.increment(-1),
      });
    } catch (e) {
      throw 'Failed to delete comment: $e';
    }
  }

  /// Delete post
  Future<void> deletePost(String postId) async {
    try {
      final postRef = _postsCollection.doc(postId);

      // Get post data to access userId
      final postDoc = await postRef.get();
      if (!postDoc.exists) {
        throw 'Post not found';
      }

      final postData = postDoc.data() as Map<String, dynamic>;
      final userId = postData['userId'] as String?;

      // 1. Delete Comments subcollection and their Replies
      final commentsSnapshot = await postRef.collection('Comments').get();
      for (final commentDoc in commentsSnapshot.docs) {
        // Delete Replies for each comment
        final repliesSnapshot = await commentDoc.reference
            .collection('Replies')
            .get();
        for (final replyDoc in repliesSnapshot.docs) {
          await replyDoc.reference.delete();
        }
        await commentDoc.reference.delete();
      }

      // 2. Delete Views subcollection
      final viewsSnapshot = await postRef.collection('Views').get();
      for (final viewDoc in viewsSnapshot.docs) {
        await viewDoc.reference.delete();
      }

      // 3. Delete Supabase storage files (images and videos)
      if (userId != null) {
        try {
          final storage = Supabase.instance.client.storage;

          // Helper to delete folder contents
          Future<void> deleteFolder(String bucket, String prefix) async {
            try {
              final List<FileObject> objects = await storage
                  .from(bucket)
                  .list(path: prefix);
              if (objects.isNotEmpty) {
                final paths = objects.map((e) => '$prefix/${e.name}').toList();
                await storage.from(bucket).remove(paths);
              }
            } catch (e) {
              AppLoggerHelper.error('Error cleaning storage $prefix: $e');
            }
          }

          // Delete post images and videos
          await deleteFolder('Images', 'Posts/Images/$userId/$postId');
          await deleteFolder('Images', 'Posts/Videos/$userId/$postId');
        } catch (e) {
          AppLoggerHelper.error('Error deleting post storage files: $e');
          // Don't block post deletion for storage errors
        }
      }

      // 4. Delete the post document itself
      await postRef.delete();
    } catch (e) {
      throw 'Failed to delete post: $e';
    }
  }

  /// Increment post view count and record viewer
  // Future<void> incrementPostView(String postId, String userId) async {
  //   try {
  //     final postRef = _postsCollection.doc(postId);
  //     final viewRef = postRef.collection('Views').doc(userId);

  //     await _firestore.runTransaction((transaction) async {
  //       final viewDoc = await transaction.get(viewRef);
  //       if (!viewDoc.exists) {
  //         transaction.set(viewRef, {
  //           'timestamp': FieldValue.serverTimestamp(),
  //           'userId': userId,
  //         });
  //         transaction.update(postRef, {'viewCount': FieldValue.increment(1)});
  //       }
  //     });
  //   } catch (e) {
  //     // Ignore view increment errors to avoid blocking UI
  //     AppLoggerHelper.error('Silent error: $e');
  //   }
  // }
  Future<bool> incrementPostView(String postId, String userId) async {
    try {
      final postRef = _postsCollection.doc(postId);
      final viewRef = postRef.collection('Views').doc(userId);

      return await _firestore.runTransaction((transaction) async {
        final viewDoc = await transaction.get(viewRef);
        if (!viewDoc.exists) {
          transaction.set(viewRef, {
            'timestamp': FieldValue.serverTimestamp(),
            'userId': userId,
          });
          transaction.update(postRef, {'viewCount': FieldValue.increment(1)});
          return true;
        }
        return false;
      });
    } catch (e) {
      // Ignore view increment errors to avoid blocking UI
      AppLoggerHelper.error('Silent error: $e');
      return false;
    }
  }

  /// Get list of users who viewed the post (Paginated)
  Future<({List<String> userIds, DocumentSnapshot? lastDoc})>
  fetchPostViewersPaginated(
    String postId, {
    int limit = 15,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _postsCollection
          .doc(postId)
          .collection('Views')
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();
      final userIds = snapshot.docs.map((doc) => doc.id).toList();
      final lastDoc = snapshot.docs.isNotEmpty ? snapshot.docs.last : null;

      return (userIds: userIds, lastDoc: lastDoc);
    } catch (e) {
      throw 'Failed to fetch post viewers: $e';
    }
  }

  /// Get list of users who viewed the post
  Stream<List<String>> getViewersIdsStream(String postId) {
    return _postsCollection
        .doc(postId)
        .collection('Views')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toList());
  }

  /// Server-side search for posts (by Title)
  Future<List<PostModel>> searchPostsServerSide(String query) async {
    try {
      if (query.isEmpty) return [];

      final snapshot = await _postsCollection
          .where('IsVisibleToUsers', isEqualTo: true)
          .where('title', isGreaterThanOrEqualTo: query)
          .where('title', isLessThan: '$query\uf8ff')
          .limit(20)
          .get();

      return snapshot.docs.map((doc) => PostModel.fromSnapshot(doc)).toList();
    } catch (e) {
      // throw 'Failed to search posts: $e';
      return [];
    }
  }
}
