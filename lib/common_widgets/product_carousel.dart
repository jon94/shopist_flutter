import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/product_details.dart';
import '../api/shopist_api.dart';
import 'loading_widget.dart';
import 'scroll_listener.dart';

class ProductCarousel extends StatelessWidget {
  final String title;
  final List<Product> items;

  const ProductCarousel({Key? key, required this.title, required this.items})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 2,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase()),
        SizedBox(
          height: 340,
          child: ScrollListener(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              itemBuilder: (context, index) {
                final product = items[index];
                return ProductCard(product: product);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class ProductCard extends StatefulWidget {
  final Product product;
  const ProductCard({super.key, required this.product});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  Future<ProductDetails>? _loadingFuture;

  ProductDetails? _details;

  @override
  void initState() {
    super.initState();
    _loadingFuture = _fetchProductDetails();
  }

  Future<ProductDetails> _fetchProductDetails() async {
    var api = Provider.of<ShopistApi>(context, listen: false);
    _details = await api.getProductDetails(widget.product);
    return _details!;
  }

  @override
  Widget build(BuildContext context) {
    final boxWidth = MediaQuery.of(context).size.width / 2.0;
    final theme = Theme.of(context);
    const subtextStyle = TextStyle(fontSize: 9, color: Colors.grey);
    return Container(
      margin: const EdgeInsets.all(5),
      width: boxWidth,
      decoration: BoxDecoration(
        border: Border.all(width: 0.5, color: Colors.grey),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.6,
            child: Image.network(
              widget.product.cover,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.name,
                    style: theme.textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text('Product ID: #${widget.product.id}',
                      style: subtextStyle),
                  const SizedBox.square(
                    dimension: 4,
                  ),
                  LoadingWidget(
                    future: _loadingFuture!,
                    builder: (context, data) {
                      return Column(
                        spacing: 4,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _DetailItem(
                            title: 'Designer',
                            value: data.designerName,
                          ),
                          _DetailItem(
                            title: 'Materials & Finishes',
                            value: data.materials,
                          ),
                        ],
                      );
                    },
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Text(
                        widget.product.formattedPrice,
                        style: theme.textTheme.bodyLarge!
                            .copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.all(Radius.circular(12))),
                      child: Center(
                        child: Text(
                          'Add to cart',
                          style: theme.textTheme.bodyLarge!
                              .copyWith(color: Colors.white),
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String title;
  final String value;

  const _DetailItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    const headingStyle = TextStyle(fontSize: 9);
    const subtextStyle = TextStyle(fontSize: 9, color: Colors.grey);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: headingStyle,
        ),
        Text(
          value,
          style: subtextStyle,
        ),
      ],
    );
  }
}
