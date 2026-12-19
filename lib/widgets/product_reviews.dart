import 'package:flutter/material.dart';

import '../models/product.dart';
import '../models/review.dart';
import '../services/auth_service.dart';
import '../services/reviews_service.dart';

const Color _deepNavy = Color(0xFF0B1F44);
const Color _energyOrange = Color(0xFFF57C00);
const Color _ecoGreen = Color(0xFF22C55E);

/// Five stars for a rating value (supports halves visually by
/// rounding to the nearest full star for simplicity in lists).
class StarsRow extends StatelessWidget {
  final double rating;
  final double size;

  const StarsRow({super.key, required this.rating, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = rating >= i + 0.75;
        final half = !filled && rating >= i + 0.25;
        return Icon(
          filled
              ? Icons.star
              : half
              ? Icons.star_half
              : Icons.star_border,
          size: size,
          color: _energyOrange,
        );
      }),
    );
  }
}

String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

/// One review card: name, stars, date, comment.
class ReviewTile extends StatelessWidget {
  final ProductReview review;
  final String? productName;

  const ReviewTile({super.key, required this.review, this.productName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: _ecoGreen,
                child: Text(
                  review.userName.isEmpty
                      ? 'C'
                      : review.userName.characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _deepNavy,
                      ),
                    ),
                    Text(
                      _formatDate(review.createdAt),
                      style: const TextStyle(
                        color: Colors.black45,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              StarsRow(rating: review.rating.toDouble(), size: 16),
            ],
          ),
          if (productName != null) ...[
            const SizedBox(height: 6),
            Text(
              productName!,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Text(review.comment, style: const TextStyle(height: 1.35)),
        ],
      ),
    );
  }
}

/// Full reviews section for Product Details: average + distribution,
/// write/edit your review, and the list (real reviews first, then
/// sample reviews so the section is never empty).
class ProductReviewsSection extends StatefulWidget {
  final Product product;

  const ProductReviewsSection({super.key, required this.product});

  @override
  State<ProductReviewsSection> createState() => _ProductReviewsSectionState();
}

class _ProductReviewsSectionState extends State<ProductReviewsSection> {
  final TextEditingController _commentController = TextEditingController();
  List<ProductReview> _real = const [];
  int _myRating = 0;
  bool _submitting = false;

  Product get product => widget.product;

  @override
  void initState() {
    super.initState();
    _real = ReviewsService.cachedReal(product.id);
    _prefillMine();
    ReviewsService.load(product.id).then((reviews) {
      if (!mounted) return;
      setState(() {
        _real = reviews;
        _prefillMine();
      });
    });
  }

  void _prefillMine() {
    final mine = ReviewsService.myReview(product.id);
    if (mine != null) {
      _myRating = mine.rating;
      if (_commentController.text.isEmpty) {
        _commentController.text = mine.comment;
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final comment = _commentController.text.trim();
    if (_myRating == 0) {
      _message('Please choose a star rating first ⭐');
      return;
    }
    if (comment.length < 3) {
      _message('Please write a short comment (at least 3 characters).');
      return;
    }
    setState(() => _submitting = true);
    final savedOnline = await ReviewsService.submit(
      product: product,
      rating: _myRating,
      comment: comment,
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _real = ReviewsService.cachedReal(product.id);
    });
    _message(
      savedOnline
          ? 'Thanks! Your review was saved ✅'
          : 'Your review was saved on this device ✅ '
              '(online saving needs the updated Firestore rules '
              'published — see Account/database notes)',
    );
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final reviews = ReviewsService.displayReviews(product, _real);
    final average = ReviewsService.averageOf(reviews);
    final distribution = ReviewsService.distributionOf(reviews);
    final mine = ReviewsService.myReview(product.id);

    return Column(
      key: const ValueKey('reviews-section'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Customer Reviews',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: _deepNavy,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8F1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Text(
                    average.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: _deepNavy,
                    ),
                  ),
                  StarsRow(rating: average),
                  const SizedBox(height: 4),
                  Text(
                    '${reviews.length} reviews',
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  children: List.generate(5, (i) {
                    final stars = 5 - i;
                    final count = distribution[i];
                    final fraction =
                        reviews.isEmpty ? 0.0 : count / reviews.length;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Text(
                            '$stars ★',
                            style: const TextStyle(fontSize: 12),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: fraction,
                                minHeight: 8,
                                backgroundColor: Colors.grey.shade200,
                                color: _energyOrange,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$count',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          mine == null ? 'Write a Review' : 'Edit Your Review',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: _deepNavy,
          ),
        ),
        const SizedBox(height: 8),
        if (!AuthService.isSignedIn)
          const Text(
            'Log in to write a review.',
            style: TextStyle(color: Colors.black54),
          )
        else ...[
          Row(
            children: List.generate(5, (i) {
              final value = i + 1;
              return IconButton(
                key: ValueKey('review-star-$value'),
                onPressed: () => setState(() => _myRating = value),
                icon: Icon(
                  value <= _myRating ? Icons.star : Icons.star_border,
                  size: 34,
                  color: _energyOrange,
                ),
              );
            }),
          ),
          TextField(
            key: const ValueKey('review-comment-field'),
            controller: _commentController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'What did you think of this product?',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              key: const ValueKey('submit-review-button'),
              onPressed: _submitting ? null : _submit,
              icon: const Icon(Icons.rate_review_outlined),
              label: Text(
                _submitting
                    ? 'Saving...'
                    : mine == null
                    ? 'Submit Review'
                    : 'Update Review',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _ecoGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        for (final review in reviews) ...[
          ReviewTile(review: review),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
