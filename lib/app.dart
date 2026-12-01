import 'package:flutter/material.dart';
import 'models.dart';

class RhApp extends StatefulWidget {
  const RhApp({super.key});
  @override State<RhApp> createState()=>_RhAppState();
}
class _RhAppState extends State<RhApp>{
  final store=RhStore(); bool english=false; int index=0;
  @override void initState(){super.initState();store.load();}
  String t(String ps,String en)=>english?en:ps;
  @override Widget build(BuildContext context)=>AnimatedBuilder(
    animation:store,builder:(_,__)=>MaterialApp(
      debugShowCheckedModeBanner:false,title:'RH Commerce',
      locale:Locale(english?'en':'ps'),supportedLocales:const[Locale('ps'),Locale('en')],
      theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF173B67)),scaffoldBackgroundColor:const Color(0xFFF5F7FB),cardTheme:CardThemeData(elevation:0,margin:EdgeInsets.zero,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20)))),
      home:!store.ready?const Scaffold(body:Center(child:CircularProgressIndicator())):Directionality(textDirection:english?TextDirection.ltr:TextDirection.rtl,child:Shell(store:store,english:english,onLanguage:()=>setState(()=>english=!english),index:index,onIndex:(v)=>setState(()=>index=v),t:t))));
}
class Shell extends StatelessWidget{
  const Shell({super.key,required this.store,required this.english,required this.onLanguage,required this.index,required this.onIndex,required this.t});
  final RhStore store;final bool english;final VoidCallback onLanguage;final int index;final ValueChanged<int> onIndex;final String Function(String,String)t;
  @override Widget build(BuildContext context){
    final pages=[Dashboard(store:store,t:t),SalesPage(store:store,t:t),ProductsPage(store:store,t:t),MorePage(store:store,t:t)];
    return Scaffold(body:SafeArea(child:pages[index]),bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:onIndex,destinations:[
      NavigationDestination(icon:const Icon(Icons.dashboard_rounded),label:t('ډشبورډ','Dashboard')),
      NavigationDestination(icon:const Icon(Icons.point_of_sale_rounded),label:t('خرڅلاو','Sales')),
      NavigationDestination(icon:const Icon(Icons.inventory_2_rounded),label:t('سټاک','Stock')),
      NavigationDestination(icon:const Icon(Icons.more_horiz_rounded),label:t('نور','More'))]));
  }
}
class Dashboard extends StatelessWidget{
  const Dashboard({super.key,required this.store,required this.t});final RhStore store;final String Function(String,String)t;
  @override Widget build(BuildContext context){
    final actions=[(Icons.point_of_sale_rounded,t('چټک خرڅلاو','Quick Sale'),1),(Icons.person_add_alt_1_rounded,t('نوی مشتری','New Customer'),0),(Icons.credit_card_rounded,t('نوی پور','New Debt'),1),(Icons.inventory_2_rounded,t('نوی جنس','New Product'),2),(Icons.shopping_cart_checkout_rounded,t('نوی خرید','New Purchase'),2),(Icons.directions_car_filled_rounded,t('د موټر مصرف','Vehicle Expense'),3)];
    return ListView(padding:const EdgeInsets.all(20),children:[
      Row(children:[Container(width:54,height:54,alignment:Alignment.center,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF173B67),Color(0xFF2B6CB0)]),borderRadius:BorderRadius.circular(16)),child:const Text('RH',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:20))),const SizedBox(width:14),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('RH Commerce',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),Text(t('Rafi Habibi مسلکي تجارتي سیستم','Professional business system by Rafi Habibi'),style:TextStyle(color:Colors.grey.shade600,fontSize:12))]))]),
      const SizedBox(height:18),Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF173B67),Color(0xFF2B6CB0)]),borderRadius:BorderRadius.circular(24)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(t('ستاسو کاروبار، یو مسلکي مرکز','Your business, one professional center'),style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900)),const SizedBox(height:6),Text(t('چټک، منظم او د ورځني خرڅلاو لپاره جوړ شوی','Fast, organized and built for daily sales'),style:TextStyle(color:Colors.white.withOpacity(.85)))])),
      const SizedBox(height:22),Text(t('چټک کارونه','Quick Actions'),style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:12),
      GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),itemCount:actions.length,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:2,crossAxisSpacing:12,mainAxisSpacing:12,childAspectRatio:1.28),itemBuilder:(_,i){final a=actions[i];return Card(child:InkWell(borderRadius:BorderRadius.circular(20),onTap:(){if(a.$3==1)Navigator.push(context,MaterialPageRoute(builder:(_)=>SalesPage(store:store,t:t)));if(a.$3==2)Navigator.push(context,MaterialPageRoute(builder:(_)=>ProductsPage(store:store,t:t)));},child:Padding(padding:const EdgeInsets.all(15),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(a.$1,size:27,color:Theme.of(context).colorScheme.primary),const SizedBox(height:9),Text(a.$2,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w800))]))));}),
      const SizedBox(height:22),Text(t('د نن ورځې وضعیت','Today at a glance'),style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:12),
      Row(children:[Expanded(child:Metric(value:store.todayProfit.toStringAsFixed(0)+' AFN',label:t('نننۍ ګټه','Today Profit'),icon:Icons.trending_up_rounded)),const SizedBox(width:12),Expanded(child:Metric(value:store.todaySales.toStringAsFixed(0)+' AFN',label:t('نننی خرڅلاو','Today Sales'),icon:Icons.point_of_sale_rounded))]),
      const SizedBox(height:12),Row(children:[Expanded(child:Metric(value:store.totalDebt.toStringAsFixed(0)+' AFN',label:t('ټول پور','Total Debt'),icon:Icons.credit_score_rounded)),const SizedBox(width:12),Expanded(child:Metric(value:store.lowStockCount.toString(),label:t('کم سټاک','Low Stock'),icon:Icons.warning_amber_rounded))])]);
  }
}
class Metric extends StatelessWidget{const Metric({super.key,required this.value,required this.label,required this.icon});final String value,label;final IconData icon;@override Widget build(BuildContext c)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:Theme.of(c).colorScheme.primary),const SizedBox(height:8),Text(value,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900)),Text(label,style:TextStyle(color:Colors.grey.shade600,fontSize:12))])));}
class SalesPage extends StatelessWidget{
  const SalesPage({super.key,required this.store,required this.t});final RhStore store;final String Function(String,String)t;
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[Text(t('خرڅلاو','Sales'),style:const TextStyle(fontSize:26,fontWeight:FontWeight.w900)),const SizedBox(height:8),Text(t('چټک خرڅلاو او د معاملاتو مدیریت','Quick sales and transaction management'),style:TextStyle(color:Colors.grey.shade600)),const SizedBox(height:20),FilledButton.icon(onPressed:()=>_addSale(context),icon:const Icon(Icons.add_rounded),label:Text(t('چټک خرڅلاو','Quick Sale'))),const SizedBox(height:16),...store.sales.asMap().entries.map((e)=>Card(child:ListTile(title:Text(e.value.product.name),subtitle:Text(e.value.quantity.toStringAsFixed(0)+' × '+e.value.unitPrice.toStringAsFixed(0)+' AFN'),trailing:Row(mainAxisSize:MainAxisSize.min,children:[Text(e.value.total.toStringAsFixed(0)+' AFN',style:const TextStyle(fontWeight:FontWeight.w800)),IconButton(icon:const Icon(Icons.delete_outline),onPressed:()=>store.deleteSale(e.key))]))))]);
  void _addSale(BuildContext context){if(store.products.isEmpty){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t('لومړی جنس اضافه کړه','Add a product first'))));return;}final p=store.products.first;if(p.quantity<1){ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(t('سټاک کافي نه دی','Insufficient stock'))));return;}store.addSale(Sale(customer:null,product:p,quantity:1,unitPrice:p.salePrice,paid:p.salePrice,date:DateTime.now()));}
}
class ProductsPage extends StatelessWidget{
  const ProductsPage({super.key,required this.store,required this.t});final RhStore store;final String Function(String,String)t;
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[Row(children:[Expanded(child:Text(t('اجناس او سټاک','Products & Stock'),style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900))),IconButton(onPressed:()=>_add(context),icon:const Icon(Icons.add_circle_rounded,size:32))]),const SizedBox(height:12),...store.products.asMap().entries.map((e)=>Card(child:ListTile(title:Text(e.value.name),subtitle:Text(t('خرید','Buy')+': '+e.value.purchasePrice.toStringAsFixed(0)+'  •  '+t('خرڅ','Sell')+': '+e.value.salePrice.toStringAsFixed(0)),trailing:Text(e.value.quantity.toStringAsFixed(0)))))]);
  void _add(BuildContext context){final c=TextEditingController();showDialog(context:context,builder:(_)=>AlertDialog(title:Text(t('نوی جنس','New Product')),content:TextField(controller:c,decoration:InputDecoration(labelText:t('د جنس نوم','Product name'))),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:(){if(c.text.trim().isNotEmpty)store.addProduct(Product(name:c.text.trim(),purchasePrice:0,salePrice:0,quantity:0,lowStockThreshold:1));Navigator.pop(context);},child:Text(t('ثبت','Save')))]));}
}
class MorePage extends StatelessWidget{
  const MorePage({super.key,required this.store,required this.t});final RhStore store;final String Function(String,String)t;
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[Text(t('نور','More'),style:const TextStyle(fontSize:26,fontWeight:FontWeight.w900)),const SizedBox(height:16),tile(context,Icons.directions_car_filled_rounded,t('د موټر مصارف','Vehicle Expenses')),tile(context,Icons.payments_rounded,t('د کاروبار مصارف','Business Expenses')),tile(context,Icons.bar_chart_rounded,t('راپورونه','Reports')),tile(context,Icons.settings_rounded,t('تنظیمات','Settings')),tile(context,Icons.lock_rounded,t('PIN / Fingerprint / Face','PIN / Fingerprint / Face')),tile(context,Icons.backup_rounded,t('Backup & Restore','Backup & Restore'))]);
  Widget tile(BuildContext c,IconData i,String s)=>Card(child:ListTile(leading:Icon(i,color:Theme.of(c).colorScheme.primary),title:Text(s,style:const TextStyle(fontWeight:FontWeight.w700)),trailing:const Icon(Icons.chevron_left_rounded)));
}
