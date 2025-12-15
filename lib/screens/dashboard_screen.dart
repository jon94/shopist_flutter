import 'package:collection/collection.dart';
import 'package:datadog_flutter_plugin/datadog_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../api/shopist_api.dart';
import '../common_widgets/category_carousel.dart';
import '../common_widgets/loading_widget.dart';
import '../common_widgets/product_carousel.dart';
import '../common_widgets/scroll_listener.dart';
import '../feature_operations.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with RouteAware, DatadogRouteAwareMixin {
  Future<void>? _loadingFuture;

  List<Category>? _categories;
  List<Product>? _newProducts;
  List<Product>? _featuredProducts;

  @override
  void initState() {
    super.initState();

    _loadingFuture = _performLoad();
  }

  Future<void> _performLoad() async {
    var api = Provider.of<ShopistApi>(context, listen: false);

    final rum = DatadogSdk.instance.rum;
    try {
      rum?.startFeatureOperation(FeatureOperationNames.loadDashboardCategories);
      final categories = await api.getCategories();
      _categories = categories;
      rum?.succeedFeatureOperation(
          FeatureOperationNames.loadDashboardCategories);
    } catch (e) {
      rum?.failFeatureOperation(FeatureOperationNames.loadDashboardCategories,
          RumFeatureOperationFailureReason.error,
          attributes: {'error': e.toString()});
    }

    if (_categories case final categories?) {
      try {
        rum?.startFeatureOperation(FeatureOperationNames.loadDashboardItems,
            operationKey: FeatureOperationNames.firstCategory);
        _newProducts = await api.getProducts(categories.first);
        _newProducts = _newProducts?.slice(0, 6);
        rum?.succeedFeatureOperation(FeatureOperationNames.loadDashboardItems,
            operationKey: FeatureOperationNames.firstCategory);
      } catch (e) {
        rum?.failFeatureOperation(
          FeatureOperationNames.loadDashboardItems,
          RumFeatureOperationFailureReason.error,
          operationKey: FeatureOperationNames.firstCategory,
          attributes: {
            'error': e.toString(),
          },
        );
      }

      try {
        rum?.startFeatureOperation(FeatureOperationNames.loadDashboardItems,
            operationKey: FeatureOperationNames.lastCategory);
        _featuredProducts = await api.getProducts(categories.last);
        _featuredProducts = _featuredProducts?.slice(0, 6);
        rum?.succeedFeatureOperation(FeatureOperationNames.loadDashboardItems,
            operationKey: FeatureOperationNames.lastCategory);
      } catch (e) {
        rum?.failFeatureOperation(
          FeatureOperationNames.loadDashboardItems,
          RumFeatureOperationFailureReason.error,
          operationKey: FeatureOperationNames.lastCategory,
          attributes: {
            'error': e.toString(),
          },
        );
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ScrollListener(
        child: SingleChildScrollView(
      child: Column(
        spacing: 20,
        children: [
          const _PromoHeader(),
          LoadingWidget(
            future: _loadingFuture!,
            builder: (_, __) {
              return Column(
                spacing: 20,
                children: [
                  if (_newProducts case final newProducts?)
                    ProductCarousel(title: 'New Arrivals', items: newProducts),
                  if (_categories case final categories?)
                    CategoryCarousel(title: 'Categories', items: categories),
                  if (_featuredProducts case final featuredProducts?)
                    ProductCarousel(
                        title: 'Featured Products', items: featuredProducts),
                ],
              );
            },
          )
        ],
      ),
    ));
  }
}

class _PromoHeader extends StatelessWidget {
  const _PromoHeader({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      spacing: 5,
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          color: Colors.black,
          child: Center(
            child: Text(
              '25% Off! Code: DATADOG',
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        Image.asset('assets/shop-now-bg.png'),
        Center(
          child: Text(
            'Your Guestroom Furniture on a Budget',
            style: theme.textTheme.bodyLarge,
          ),
        )
      ],
    );
  }
}
