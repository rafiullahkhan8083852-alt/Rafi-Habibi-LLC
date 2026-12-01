import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() {
  runApp(const RhCommerceApp());
}

class RhCommerceApp extends StatefulWidget {
  const RhCommerceApp({super.key});

  @override
  State<RhCommerceApp> createState() => _RhCommerceAppState();
}

class _RhCommerceAppState extends State<RhCommerceApp> {
  bool isEnglish = false;

  void toggleLanguage() => setState(() => isEnglish = !isEnglish);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'RH Commerce',
      locale: isEnglish ? const Locale('en') : const Locale('ps'),
      supportedLocales: const [Locale('ps'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: RhTheme.light(),
      home: DashboardPage(
        isEnglish: isEnglish,
        onToggleLanguage: toggleLanguage,
      ),
    );
  }
}

class RhTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF173B67),
      brightness: Brightness.light,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.isEnglish,
    required this.onToggleLanguage,
  });

  final bool isEnglish;
  final VoidCallback onToggleLanguage;

  String t(String ps, String en) => isEnglish ? en : ps;

  @override
  Widget build(BuildContext context) {
    final actions = [
      _ActionItem(Icons.point_of_sale_rounded, t('چټک خرڅلاو', 'Quick Sale')),
      _ActionItem(Icons.person_add_alt_1_rounded, t('نوی مشتری', 'New Customer')),
      _ActionItem(Icons.credit_card_rounded, t('نوی پور', 'New Debt')),
      _ActionItem(Icons.inventory_2_rounded, t('نوی جنس', 'New Product')),
      _ActionItem(Icons.shopping_cart_checkout_rounded, t('نوی خرید', 'New Purchase')),
      _ActionItem(Icons.directions_car_filled_rounded, t('د موټر مصرف', 'Vehicle Expense')),
    ];

    return Directionality(
      textDirection: isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _Header(
                  isEnglish: isEnglish,
                  onToggleLanguage: onToggleLanguage,
                  title: t('RH Commerce', 'RH Commerce'),
                  subtitle: t('د Rafi Habibi مسلکي تجارتي سیستم', 'Professional business system by Rafi Habibi'),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: _BrandBanner(
                    title: t('ستاسو کاروبار، یو مسلکي مرکز', 'Your business, one professional center'),
                    subtitle: t('چټک، منظم او د ورځني خرڅلاو لپاره جوړ شوی', 'Fast, organized and built for daily sales'),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    t('چټک کارونه', 'Quick Actions'),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _QuickActionCard(item: actions[index]),
                    childCount: actions.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.28,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    t('د نن ورځې وضعیت', 'Today at a glance'),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _MetricCard(metric: _metrics[index], isEnglish: isEnglish),
                    childCount: _metrics.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.55,
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: 0,
          onDestinationSelected: (_) {},
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.dashboard_rounded),
              label: t('ډشبورډ', 'Dashboard'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.receipt_long_rounded),
              label: t('خرڅلاو', 'Sales'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.inventory_2_rounded),
              label: t('سټاک', 'Stock'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.more_horiz_rounded),
              label: t('نور', 'More'),
            ),
          ],
        ),
      ),
    );
  }

  static const _metrics = [
    _Metric(Icons.trending_up_rounded, '0 AFN', 'نننۍ ګټه', 'Today Profit'),
    _Metric(Icons.point_of_sale_rounded, '0 AFN', 'نننی خرڅلاو', 'Today Sales'),
    _Metric(Icons.credit_score_rounded, '0 AFN', 'ټول پور', 'Total Debt'),
    _Metric(Icons.warning_amber_rounded, '0', 'کم سټاک', 'Low Stock'),
  ];
}

class _Header extends StatelessWidget {
  const _Header({
    required this.isEnglish,
    required this.onToggleLanguage,
    required this.title,
    required this.subtitle,
  });

  final bool isEnglish;
  final VoidCallback onToggleLanguage;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF173B67), Color(0xFF2B6CB0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF173B67).withOpacity(.22),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: const Text(
              'RH',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: isEnglish ? 'Pashto' : 'English',
            onPressed: onToggleLanguage,
            icon: const Icon(Icons.translate_rounded),
          ),
        ],
      ),
    );
  }
}

class _BrandBanner extends StatelessWidget {
  const _BrandBanner({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF173B67), Color(0xFF2B6CB0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173B67).withOpacity(.20),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
                const SizedBox(height: 7),
                Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(.82), fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 14),
          const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 38),
        ],
      ),
    );
  }
}

class _ActionItem {
  const _ActionItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({required this.item});
  final _ActionItem item;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {},
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(.10),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(item.icon, color: Theme.of(context).colorScheme.primary, size: 25),
              ),
              const SizedBox(height: 10),
              Text(
                item.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric {
  const _Metric(this.icon, this.value, this.psLabel, this.enLabel);
  final IconData icon;
  final String value;
  final String psLabel;
  final String enLabel;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric, required this.isEnglish});
  final _Metric metric;
  final bool isEnglish;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(metric.icon, color: Theme.of(context).colorScheme.primary, size: 24),
            const SizedBox(height: 9),
            Text(metric.value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text(
              isEnglish ? metric.enLabel : metric.psLabel,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
