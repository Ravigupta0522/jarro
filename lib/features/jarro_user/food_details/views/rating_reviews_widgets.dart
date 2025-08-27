import 'package:vfoods/core/helpers/exports.dart';

class RatingsReviewsPage extends StatelessWidget {
  const RatingsReviewsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Rating & Reviews"),
        leading: const BackButton(),
        actions: const [
          Padding(padding: EdgeInsets.all(8), child: Icon(Icons.more_vert))
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Divider(),
            verticalSpace10,
            _buildRatingSummary(),
            verticalSpace10,
            const Divider(),
            verticalSpace10,
            _buildFilterButtons(),
            verticalSpace10,
            const Divider(),
            verticalSpace10,
            _buildReview(
              name: 'Charolette Hanlin',
              avatar: Assets.icons.pizza.path,
              text:
                  'Excellent food. Menu is extensive and seasonal to a particularly high standard. Definitely fine dining 😍😍',
              likes: 938,
              daysAgo: '6 days ago',
            ),
            _buildReview(
              name: 'Darron Kulikowski',
              avatar: Assets.icons.pizza.path,
              text:
                  'This is my absolute favorite restaurant in. The food is always fantastic and no matter what I order I am always delighted with my meal 💕🤩',
              likes: 863,
              daysAgo: '2 weeks ago',
            ),
            _buildReview(
              name: 'Lauralee Quintero',
              avatar: Assets.icons.pizza.path,
              text:
                  'Delicious dishes, beautiful presentation, wide wine list and wonderful dessert. I recommend to everyone! 👌👏',
              likes: 629,
              daysAgo: '2 weeks ago',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingSummary() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Column(
          children: [
            Text(
              '4.8',
              style: f48BoldBlack,
            ),
            SizedBox(height: 4),
            Icon(Icons.star, color: Colors.orange, size: 28),
            SizedBox(height: 4),
            Text('(4.8k reviews)', style: f14RegularGrey),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: List.generate(5, (index) {
              int star = 5 - index;
              return Row(
                children: [
                  Text(star.toString()),
                  const SizedBox(width: 4),
                  const Icon(Icons.star, color: Colors.orange, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: [0.9, 0.7, 0.4, 0.2, 0.05][index],
                      backgroundColor: Colors.grey[300],
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(Colors.green),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildFilterButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _filterButton("Sort by", Icons.filter_list),
        _filterButton("5", Icons.star),
        _filterButton("4", Icons.star),
        _filterButton("3", Icons.star),
      ],
    );
  }

  Widget _filterButton(String text, IconData? icon) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        side: const BorderSide(color: Colors.green),
        foregroundColor: Colors.green,
      ),
      icon: icon != null ? Icon(icon, size: 16) : const SizedBox(),
      label: Text(text),
      onPressed: () {},
    );
  }

  Widget _buildReview({
    required String name,
    required String avatar,
    required String text,
    required int likes,
    required String daysAgo,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(backgroundImage: NetworkImage(avatar), radius: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(name,
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                        children: List.generate(
                            5,
                            (_) => const Icon(Icons.star,
                                size: 14, color: Colors.orange))),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: f14RegularBlack,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.favorite, size: 16, color: Colors.pink[300]),
                    const SizedBox(width: 4),
                    Text(likes.toString()),
                    const SizedBox(width: 8),
                    Text(
                      daysAgo,
                      style: f12RegularGrey,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
