import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restogo/provider/detail/restaurant_detail_provider.dart';

class ReadMoreText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final int trimLines;

  const ReadMoreText({
    super.key,
    required this.text,
    this.style,
    this.trimLines = 4,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<RestaurantDetailProvider>(
      builder: (context, provider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: style,
              maxLines: provider.isExpanded ? null : trimLines,
              overflow: provider.isExpanded
                  ? TextOverflow.visible
                  : TextOverflow.ellipsis,
            ),
            TextButton(
              onPressed: () => provider.toggleReadmore(),
              child: Text(provider.isExpanded ? 'Read Less' : 'Read More'),
            ),
          ],
        );
      },
    );
  }
}
