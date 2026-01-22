import 'package:flutter/material.dart';
import '../../../models/place_model.dart';
import '../../place_reviews/place_comments.dart';

class CommentBottomSheet extends StatelessWidget {
  final PlaceModel place;
  final String? highlightId;

  const CommentBottomSheet({super.key, required this.place, this.highlightId});

  static void show(
    BuildContext context,
    PlaceModel place, {
    String? highlightId,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) =>
          CommentBottomSheet(place: place, highlightId: highlightId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.9,
        child: PlaceCommentsScreen(
          place: place,
          isBottomSheet: true,
          highlightId: highlightId,
        ),
      ),
    );
  }
}
