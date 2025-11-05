import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restogo/provider/detail/restaurant_detail_provider.dart';
import 'package:restogo/provider/review/restaurant_add_review_provider.dart';
import 'package:restogo/static/restaurant_detail_result_state.dart';

class FormAddReviewWidget extends StatefulWidget {
  final String restaurantId;
  const FormAddReviewWidget({super.key, required this.restaurantId});

  @override
  State<FormAddReviewWidget> createState() => _FormAddReviewWidgetState();
}

class _FormAddReviewWidgetState extends State<FormAddReviewWidget> {
  final _nameController = TextEditingController();
  final _reviewController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantAddReviewProvider>(
      builder: (context, addReviewProvider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "Your Name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _reviewController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Write Your Review...",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            addReviewProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                    onPressed: () async {
                      final name = _nameController.text.trim();
                      final review = _reviewController.text.trim();

                      if (name.isEmpty || review.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("name and review cannot be empty"),
                          ),
                        );
                        return;
                      }

                      final detailProvider = context
                          .read<RestaurantDetailProvider>();
                      final messenger = ScaffoldMessenger.of(context);
                      FocusScope.of(context).unfocus();

                      if (detailProvider.resultState
                          is RestaurantDetailLoadingState) {
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text("Loading restaurant details..."),
                          ),
                        );
                        return;
                      }

                      try {
                        await addReviewProvider.addRestaurantReview(
                          widget.restaurantId,
                          name,
                          review,
                        );

                        await Future.delayed(const Duration(milliseconds: 400));

                        await detailProvider.fetchRestaurantDetail(
                          widget.restaurantId,
                        );
                        if (!mounted) return;

                        _nameController.clear();
                        _reviewController.clear();

                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text("Your review has been sent!"),
                          ),
                        );
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(content: Text("Unable to send review: $e")),
                        );
                      }
                    },
                    icon: const Icon(Icons.send),
                    label: const Text("Send Review"),
                  ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _reviewController.dispose();
    super.dispose();
  }
}
