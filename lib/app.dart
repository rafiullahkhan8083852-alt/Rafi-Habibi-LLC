import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'dart:convert';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'package:local_auth/local_auth.dart';
import 'models.dart';

class RhApp extends StatefulWidget {
  const RhApp({super.key});
  @override State<RhApp> createState()=>_RhAppState();
}
class _RhAppState extends State<RhApp>{
  final store=RhStore(); bool english=false; int index=0; bool locked=true; bool loadingPrefs=true;
  @override void initState(){super.initState(); _loadPrefs(); store.load();}
  Future<void> _loadPrefs() async {
    final p=await SharedPreferences.getInstance();
    if(!mounted)return;
    setState(()=>english=p.getBool('rh_english')??false);
    final enabled=p.getBool('rh_lock_enabled')??false;
    setState(()=>locked=enabled);
    setState(()=>loadingPrefs=false);
  }
  Future<void> setLanguage(bool en) async {
    final p=await SharedPreferences.getInstance(); await p.setBool('rh_english',en);
    if(mounted)setState(()=>english=en);
  }
  Future<void> setLockEnabled(bool enabled) async {
    final p=await SharedPreferences.getInstance(); await p.setBool('rh_lock_enabled',enabled);
    if(mounted)setState(()=>locked=enabled);
  }
  String t(String p,String e)=>english?e:p;
  @override Widget build(BuildContext c)=>AnimatedBuilder(
    animation:store,builder:(_,__)=>MaterialApp(
      debugShowCheckedModeBanner:false,title:'RH Commerce',
      locale:Locale(english?'en':'ps'),supportedLocales:const[Locale('ps'),Locale('en')],
      theme:ThemeData(useMaterial3:true,colorScheme:ColorScheme.fromSeed(seedColor:const Color(0xFF173B67)),scaffoldBackgroundColor:const Color(0xFFF5F7FB)),
      home:loadingPrefs||!store.ready?const Scaffold(body:Center(child:CircularProgressIndicator())):
      locked?LockScreen(t:t,onUnlocked:()=>setState(()=>locked=false)):
      Directionality(textDirection:english?TextDirection.ltr:TextDirection.rtl,
        child:Shell(store:store,t:t,index:index,onIndex:(v)=>setState(()=>index=v),onLanguage:()=>setLanguage(!english))))
  );
}
\nclass LockScreen extends StatefulWidget{
  const LockScreen({super.key,required this.t,required this.onUnlocked});
  final String Function(String,String)t; final VoidCallback onUnlocked;
  @override State<LockScreen> createState()=>_LockScreenState();
}
class _LockScreenState extends State<LockScreen>{
  final pin=TextEditingController(); bool busy=false; String error='';
  Future<void> unlock() async {
    if(busy)return; setState(()=>busy=true);
    final p=await SharedPreferences.getInstance();
    final saved=p.getString('rh_pin_hash');
    bool ok=false;
    if(saved!=null && pin.text.isNotEmpty){
      ok=sha256.convert(utf8.encode(pin.text)).toString()==saved;
    }
    if(!ok && (p.getBool('rh_biometric_enabled')??false)){
      try{ok=await LocalAuthentication().authenticate(localizedReason:'Unlock RH Commerce',options:const AuthenticationOptions(biometricOnly:false,stickyAuth:true));}catch(_){}
    }
    if(!mounted)return;
    if(ok){widget.onUnlocked();}else{setState(()=>error=widget.t('PIN ناسم دی','Incorrect PIN'));}setState(()=>busy=false);
  }
  @override Widget build(BuildContext c)=>Scaffold(body:Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisSize:MainAxisSize.min,children:[
    Container(width:72,height:72,alignment:Alignment.center,decoration:BoxDecoration(color:Theme.of(c).colorScheme.primary,borderRadius:BorderRadius.circular(22)),child:const Text('RH',style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w900))),
    const SizedBox(height:18),Text(widget.t('RH Commerce','RH Commerce'),style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900)),
    const SizedBox(height:8),Text(widget.t('د اپلیکیشن د خلاصولو لپاره PIN داخل کړئ','Enter your PIN to unlock')),
    const SizedBox(height:18),TextField(controller:pin,obscureText:true,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:widget.t('PIN','PIN'),errorText:error.isEmpty?null:error)),
    const SizedBox(height:14),SizedBox(width:double.infinity,child:FilledButton(onPressed:busy?null:unlock,child:Text(widget.t('خلاصول','Unlock'))))
  ]))));
}
\nclass Shell extends StatelessWidget{
  const Shell({super.key,required this.store,required this.t,required this.index,required this.onIndex,required this.onLanguage});
  final RhStore store; final String Function(String,String)t; final int index; final ValueChanged<int> onIndex; final VoidCallback onLanguage;
  @override Widget build(BuildContext c){
    final pages=[Dashboard(store:store,t:t,onLanguage:onLanguage),SalesPage(store:store,t:t),ProductsPage(store:store,t:t),MorePage(store:store,t:t,onLanguage:onLanguage)];
    return Scaffold(body:SafeArea(child:pages[index]),bottomNavigationBar:NavigationBar(selectedIndex:index,onDestinationSelected:onIndex,destinations:[
      NavigationDestination(icon:const Icon(Icons.dashboard_rounded),label:t('ډشبورډ','Dashboard')),
      NavigationDestination(icon:const Icon(Icons.point_of_sale_rounded),label:t('خرڅلاو','Sales')),
      NavigationDestination(icon:const Icon(Icons.inventory_2_rounded),label:t('سټاک','Stock')),
      NavigationDestination(icon:const Icon(Icons.more_horiz_rounded),label:t('نور','More'))]));
  }
}
class Dashboard extends StatelessWidget{
  const Dashboard({super.key,required this.store,required this.t,required this.onLanguage}); final RhStore store; final String Function(String,String)t; final VoidCallback onLanguage;
  @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(20),children:[
    Row(children:[Container(width:54,height:54,alignment:Alignment.center,decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF173B67),Color(0xFF2B6CB0)]),borderRadius:BorderRadius.circular(16)),child:const Text('RH',style:TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:20))),const SizedBox(width:14),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('RH Commerce',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900)),Text('Rafi Habibi • Offline Commerce',style:TextStyle(color:Colors.grey,fontSize:12))])),IconButton(tooltip:t('ژبه بدلول','Change language'),onPressed:onLanguage,icon:const Icon(Icons.language_rounded))]),
    const SizedBox(height:18),Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(gradient:const LinearGradient(colors:[Color(0xFF173B67),Color(0xFF2B6CB0)]),borderRadius:BorderRadius.circular(24)),child:Text(t('ستاسو کاروبار، یو مسلکي مرکز','Your business, one professional center'),style:const TextStyle(color:Colors.white,fontSize:19,fontWeight:FontWeight.w900))),
    const SizedBox(height:22),Text(t('چټک کارونه','Quick Actions'),style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:12),
    GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,crossAxisSpacing:12,mainAxisSpacing:12,childAspectRatio:1.18,children:[
      ActionCard(icon:Icons.point_of_sale_rounded,text:t('چټک خرڅلاو','Quick Sale'),onTap:()=>showSaleDialog(c,store,t)),
      ActionCard(icon:Icons.people_alt_rounded,text:t('مشتریان او پورونه','Customers & Debts'),onTap:()=>showCustomers(c,store,t)),
      ActionCard(icon:Icons.inventory_2_rounded,text:t('اجناس او سټاک','Products & Stock'),onTap:()=>Navigator.push(c,MaterialPageRoute(builder:(_)=>ProductsPage(store:store,t:t)))),
      ActionCard(icon:Icons.shopping_cart_checkout_rounded,text:t('خریدونه','Purchases'),onTap:()=>showPurchases(c,store,t)),
      ActionCard(icon:Icons.credit_card_rounded,text:t('پور خرڅلاو','Credit Sale'),onTap:()=>showSaleDialog(c,store,t,creditOnly:true)),
      ActionCard(icon:Icons.directions_car_filled_rounded,text:t('د موټر مصرف','Vehicle Expense'),onTap:()=>showExpenses(c,store,t,vehicle:true))
    ]),
    const SizedBox(height:22),Text(t('د نن ورځې وضعیت','Today at a glance'),style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),const SizedBox(height:12),
    Row(children:[Expanded(child:Metric(value:money(store.todaySales),label:t('نننی خرڅلاو','Today Sales'),icon:Icons.point_of_sale_rounded)),const SizedBox(width:12),Expanded(child:Metric(value:money(store.todayProfit),label:t('خالصه ګټه','Net Profit'),icon:Icons.trending_up_rounded))]),
    const SizedBox(height:12),Row(children:[Expanded(child:Metric(value:money(store.totalDebt),label:t('ټول پور','Total Debt'),icon:Icons.credit_score_rounded)),const SizedBox(width:12),Expanded(child:Metric(value:store.lowStockCount.toString(),label:t('کم سټاک','Low Stock'),icon:Icons.warning_amber_rounded))])
  ]);
}
String money(double x)=>x.toStringAsFixed(0)+' AFN';
class ActionCard extends StatelessWidget{
  const ActionCard({super.key,required this.icon,required this.text,required this.onTap});final IconData icon;final String text;final VoidCallback onTap;
  @override Widget build(BuildContext c)=>Card(child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(20),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,size:29,color:Theme.of(c).colorScheme.primary),const SizedBox(height:10),Text(text,textAlign:TextAlign.center,style:const TextStyle(fontWeight:FontWeight.w800))])));
}
class Metric extends StatelessWidget{
  const Metric({super.key,required this.value,required this.label,required this.icon});final String value,label;final IconData icon;
  @override Widget build(BuildContext c)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:Theme.of(c).colorScheme.primary),const SizedBox(height:8),Text(value,style:const TextStyle(fontSize:18,fontWeight:FontWeight.w900)),Text(label,style:TextStyle(color:Colors.grey.shade600,fontSize:12))])));
}
class ProductsPage extends StatelessWidget{
  const ProductsPage({super.key,required this.store,required this.t});final RhStore store;final String Function(String,String)t;
  @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(20),children:[
    Row(children:[Expanded(child:Text(t('اجناس او سټاک','Products & Stock'),style:const TextStyle(fontSize:25,fontWeight:FontWeight.w900))),IconButton(onPressed:()=>showProductDialog(c,store,t),icon:const Icon(Icons.add_circle_rounded,size:32))]),
    const SizedBox(height:12),if(store.products.isEmpty)Empty(text:t('تر اوسه جنس نشته','No products yet')),
    ...store.products.map((p)=>Card(child:ListTile(title:Text(p.name,style:const TextStyle(fontWeight:FontWeight.w800)),subtitle:Text(t('خرید','Buy')+': '+money(p.purchasePrice)+' • '+t('خرڅ','Sell')+': '+money(p.salePrice)),leading:CircleAvatar(child:Text(p.quantity.toStringAsFixed(0))),trailing:PopupMenuButton<String>(onSelected:(v){if(v=='edit')showProductDialog(c,store,t,p:p);if(v=='delete')deleteWithConfirm(c,store,()=>store.deleteProduct(p.id),t('دا جنس حذف شي؟','Delete this product?'));},itemBuilder:(_)=>[PopupMenuItem(value:'edit',child:Text(t('سمول','Edit'))),PopupMenuItem(value:'delete',child:Text(t('حذف','Delete')))]))))
  ]);
}
class SalesPage extends StatelessWidget{
  const SalesPage({super.key,required this.store,required this.t});final RhStore store;final String Function(String,String)t;
  @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(20),children:[
    Row(children:[Expanded(child:Text(t('خرڅلاو','Sales'),style:const TextStyle(fontSize:26,fontWeight:FontWeight.w900))),IconButton(onPressed:()=>showSaleDialog(c,store,t),icon:const Icon(Icons.add_circle_rounded,size:32))]),
    const SizedBox(height:10),if(store.sales.isEmpty)Empty(text:t('تر اوسه خرڅلاو نشته','No sales yet')),
    ...store.sales.reversed.map((s){final p=store.product(s.productId),cu=store.customer(s.customerId);return Card(child:ListTile(title:Text(p?.name??t('حذف شوی جنس','Deleted product')),subtitle:Text(s.quantity.toStringAsFixed(0)+' × '+money(s.unitPrice)+' • '+(cu?.name??t('نقدي','Cash'))),trailing:PopupMenuButton<String>(onSelected:(v){if(v=='return')showSaleReturnDialog(c,store,t,s);if(v=='delete')deleteWithConfirm(c,store,()=>store.deleteSale(s.id),t('دا خرڅلاو حذف شي؟','Delete this sale?'));},itemBuilder:(_)=>[PopupMenuItem(value:'return',child:Text(t('د جنس واپس اخیستل','Process return'))),PopupMenuItem(value:'delete',child:Text(t('حذف','Delete')))])));})
  ]);
}
class MorePage extends StatelessWidget{
  const MorePage({super.key,required this.store,required this.t,required this.onLanguage});final RhStore store;final String Function(String,String)t;final VoidCallback onLanguage;
  @override Widget build(BuildContext c)=>ListView(padding:const EdgeInsets.all(20),children:[
    Text(t('نور','More'),style:const TextStyle(fontSize:26,fontWeight:FontWeight.w900)),const SizedBox(height:16),
    tile(c,Icons.people_alt_rounded,t('مشتریان او پورونه','Customers & Debts'),()=>showCustomers(c,store,t)),
    tile(c,Icons.shopping_cart_rounded,t('خریدونه','Purchases'),()=>showPurchases(c,store,t)),
    tile(c,Icons.payments_rounded,t('د کاروبار مصارف','Business Expenses'),()=>showExpenses(c,store,t)),
    tile(c,Icons.directions_car_filled_rounded,t('د موټر مصارف','Vehicle Expenses'),()=>showExpenses(c,store,t,vehicle:true)),
    tile(c,Icons.bar_chart_rounded,t('راپورونه','Reports'),()=>showReports(c,store,t)),
    tile(c,Icons.menu_book_rounded,t('ورځنۍ روزنامچه','Daily Journal'),()=>showJournal(c,store,t)),
    tile(c,Icons.tune_rounded,t('د سټاک تعدیل','Stock Adjustment'),()=>showStockAdjustment(c,store,t)),
    tile(c,Icons.settings_rounded,t('تنظیمات','Settings'),()=>showSettings(c,store,t,onLanguage:onLanguage)),
    tile(c,Icons.account_balance_wallet_rounded,t('د نغدو پیسو تصفیه','Cash Reconciliation'),()=>showCashReconciliation(c,store,t)),
    tile(c,Icons.history_rounded,t('د فعالیتونو تاریخچه','Audit History'),()=>showAuditHistory(c,store,t)),
    tile(c,Icons.receipt_long_rounded,t('رسید PDF / شریکول','PDF Receipt / Share'),()=>showReceiptPicker(c,store,t)),
    tile(c,Icons.email_rounded,t('Gmail / Email','Gmail / Email'),()=>openGmail(c,t)),
    tile(c,Icons.backup_rounded,t('فایلي Backup / Restore','File Backup / Restore'),()=>showFileBackup(c,store,t)),
    tile(c,Icons.fingerprint_rounded,t('امنیت: PIN / بایومیټریک','Security: PIN / Biometrics'),()=>showSecurity(c,t)),
    tile(c,Icons.backup_rounded,t('Backup / Restore','Backup / Restore'),()=>showBackup(c,store,t)),

  ]);
  Widget tile(BuildContext c,IconData i,String s,VoidCallback onTap)=>Card(child:ListTile(onTap:onTap,leading:Icon(i,color:Theme.of(c).colorScheme.primary),title:Text(s,style:const TextStyle(fontWeight:FontWeight.w700)),trailing:const Icon(Icons.chevron_left_rounded)));
}
class Empty extends StatelessWidget{const Empty({super.key,required this.text});final String text;@override Widget build(BuildContext c)=>Padding(padding:const EdgeInsets.all(30),child:Center(child:Text(text,style:TextStyle(color:Colors.grey.shade600))));}

TextField field(TextEditingController x,String label,{bool num=false})=>TextField(controller:x,keyboardType:num?const TextInputType.numberWithOptions(decimal:true):TextInputType.text,decoration:InputDecoration(labelText:label));

Future<void> deleteWithConfirm(BuildContext c,RhStore s,Future<void> Function() action,String msg)async{final ok=await showDialog<bool>(context:c,builder:(_)=>AlertDialog(title:Text(msg),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Cancel')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('OK'))]));if(ok==true)await action();}

Future<void> showProductDialog(BuildContext c,RhStore s,String Function(String,String)t,{Product? p})async{
 final n=TextEditingController(text:p?.name??''),b=TextEditingController(text:p==null?'':p.purchasePrice.toString()),se=TextEditingController(text:p==null?'':p.salePrice.toString()),q=TextEditingController(text:p==null?'':p.quantity.toString()),l=TextEditingController(text:p==null?'1':p.lowStockThreshold.toString());
 await showDialog(context:c,builder:(_)=>AlertDialog(title:Text(p==null?t('نوی جنس','New Product'):t('جنس سمول','Edit Product')),content:SingleChildScrollView(child:Column(children:[field(n,t('د جنس نوم','Product name')),field(b,t('خرید قیمت','Purchase price'),num:true),field(se,t('خرڅلاو قیمت','Sale price'),num:true),field(q,t('موجوده مقدار','Current quantity'),num:true),field(l,t('د کم سټاک حد','Low-stock threshold'),num:true)])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:()async{if(n.text.trim().isEmpty)return;final x=Product(id:p?.id,name:n.text.trim(),purchasePrice:double.tryParse(b.text)??0,salePrice:double.tryParse(se.text)??0,quantity:double.tryParse(q.text)??0,lowStockThreshold:double.tryParse(l.text)??1);if(p==null)await s.addProduct(x);else await s.updateProduct(x);if(c.mounted)Navigator.pop(c);},child:Text(t('ثبت','Save')))]));
}
Future<void> showCustomerDialog(BuildContext c,RhStore s,String Function(String,String)t,{Customer? old})async{
 final n=TextEditingController(text:old?.name??''),ph=TextEditingController(text:old?.phone??'');await showDialog(context:c,builder:(_)=>AlertDialog(title:Text(t('نوی مشتری','New Customer')),content:Column(mainAxisSize:MainAxisSize.min,children:[field(n,t('نوم','Name')),field(ph,t('موبایل','Phone'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:()async{if(n.text.trim().isEmpty)return;final x=Customer(id:old?.id,name:n.text.trim(),phone:ph.text.trim());if(old==null)await s.addCustomer(x);else await s.updateCustomer(x);if(c.mounted)Navigator.pop(c);},child:Text(t('ثبت','Save')))]));
}
Future<void> showSaleDialog(BuildContext c,RhStore s,String Function(String,String)t,{bool creditOnly=false})async{
 if(s.products.isEmpty){ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('لومړی جنس اضافه کړه','Add a product first'))));return;}
 String pid=s.products.first.id,cid='';final q=TextEditingController(text:'1'),pr=TextEditingController(text:s.products.first.salePrice.toString()),paid=TextEditingController(text:creditOnly?'0':s.products.first.salePrice.toString());
 await showDialog(context:c,builder:(_)=>StatefulBuilder(builder:(ctx,set){
  final p=s.product(pid)!;return AlertDialog(title:Text(t('خرڅلاو ثبتول','Record Sale')),content:SingleChildScrollView(child:Column(children:[
    DropdownButtonFormField<String>(value:pid,items:s.products.map((x)=>DropdownMenuItem(value:x.id,child:Text(x.name))).toList(),onChanged:(v){if(v!=null){set(()=>pid=v);pr.text=s.product(v)!.salePrice.toString();}},decoration:InputDecoration(labelText:t('جنس','Product'))),
    field(q,t('مقدار','Quantity'),num:true),field(pr,t('د خرڅلاو قیمت','Sale price'),num:true),
    DropdownButtonFormField<String>(value:cid,items:[DropdownMenuItem(value:'',child:Text(t('نقدي مشتری','Cash customer'))),...s.customers.map((x)=>DropdownMenuItem(value:x.id,child:Text(x.name)))],onChanged:(v)=>set(()=>cid=v??''),decoration:InputDecoration(labelText:t('مشتری','Customer'))),
    field(paid,t('ورکړل شوې پیسې','Paid amount'),num:true)
  ])),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:()async{
   final qty=double.tryParse(q.text)??0,price=double.tryParse(pr.text)??0,pay=double.tryParse(paid.text)??0;
   if(qty<=0||price<=0||pay<0||pay>qty*price||qty>p.quantity||(pay+0.000001<qty*price&&cid.isEmpty)){ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content:Text(t('معلومات ناسم دي؛ د پور خرڅلاو لپاره مشتری وټاکه','Invalid sale; select a customer for credit sales'))));return;}
   try{await s.addSale(Sale(productId:pid,customerId:cid.isEmpty?null:cid,quantity:qty,unitPrice:price,costPrice:p.purchasePrice,paid:pay,date:DateTime.now()));if(ctx.mounted)Navigator.pop(ctx);}catch(_){if(ctx.mounted)ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content:Text(t('خرڅلاو ثبت نه شو؛ معلومات بیا وګوره','Sale could not be saved; check the details'))));}
  },child:Text(t('ثبت','Save')))]);}));
}
Future<void> showSaleReturnDialog(BuildContext c,RhStore s,String Function(String,String)t,Sale sale)async{
 final already=s.saleReturnedQty(sale.id),maxQty=sale.quantity-already,maxRefund=sale.paid-s.saleRefunded(sale.id);
 final qty=TextEditingController(text:maxQty.toStringAsFixed(0)),refund=TextEditingController(text:'0'),note=TextEditingController();
 await showDialog(context:c,builder:(_)=>AlertDialog(title:Text(t('د خرڅلاو واپس اخیستل','Sales return')),content:Column(mainAxisSize:MainAxisSize.min,children:[
   Text(t('اعظمي واپس مقدار: ','Maximum return quantity: ')+maxQty.toStringAsFixed(2)),
   field(qty,t('واپس مقدار','Return quantity'),num:true),
   Text(t('اعظمي بېرته ورکړه: ','Maximum refund: ')+money(maxRefund)),
   field(refund,t('بېرته ورکړل شوې پیسې','Refund paid'),num:true),
   field(note,t('یادښت','Note')),
 ]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:()async{
   final q=double.tryParse(qty.text)??0,r=double.tryParse(refund.text)??0;
   if(q<=0||q>maxQty+0.000001||r<0||r>maxRefund+0.000001){ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('د واپس معلومات ناسم دي','Invalid return details'))));return;}
   try{await s.addSaleReturn(SaleReturn(saleId:sale.id,quantity:q,refund:r,date:DateTime.now(),note:note.text.trim()));if(c.mounted)Navigator.pop(c);}catch(_){if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('واپس ثبت نه شو','Return could not be saved'))));}}
 ,child:Text(t('واپس ثبتول','Save return')))]));
}
Future<void> showPurchaseDialog(BuildContext c,RhStore s,String Function(String,String)t)async{
 if(s.products.isEmpty){ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('لومړی جنس اضافه کړه','Add a product first'))));return;}
 String pid=s.products.first.id,paymentType='cash';bool invoice=false;
 final q=TextEditingController(text:'1'),cost=TextEditingController(text:s.products.first.purchasePrice.toString());
 await showDialog(context:c,builder:(_)=>StatefulBuilder(builder:(ctx,set)=>AlertDialog(title:Text(t('نوی خرید','New Purchase')),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
  DropdownButtonFormField<String>(value:pid,items:s.products.map((x)=>DropdownMenuItem(value:x.id,child:Text(x.name))).toList(),onChanged:(v){if(v!=null)set(()=>pid=v);},decoration:InputDecoration(labelText:t('جنس','Product'))),
  field(q,t('مقدار','Quantity'),num:true),field(cost,t('واحد قیمت','Unit cost'),num:true),
  SwitchListTile(contentPadding:EdgeInsets.zero,value:invoice,title:Text(t('بل / رسید لري؟','Has invoice?')),onChanged:(v)=>set(()=>invoice=v)),
  DropdownButtonFormField<String>(value:paymentType,items:[DropdownMenuItem(value:'cash',child:Text(t('نغدي','Cash'))),DropdownMenuItem(value:'credit',child:Text(t('پور / وروسته تادیه','Credit / Pay later')))],onChanged:(v)=>set(()=>paymentType=v??'cash'),decoration:InputDecoration(labelText:t('د خرید د پیسو حالت','Purchase payment type')))
 ])),actions:[
  TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(t('لغوه','Cancel'))),
  FilledButton(onPressed:()async{final qty=double.tryParse(q.text)??0,unit=double.tryParse(cost.text)??0;if(qty<=0||unit<0)return;await s.addPurchase(Purchase(productId:pid,quantity:qty,unitCost:unit,date:DateTime.now(),invoice:invoice,paymentType:paymentType));if(ctx.mounted)Navigator.pop(ctx);},child:Text(t('ثبت','Save')))
 ])));
}
Future<void> showExpenseDialog(BuildContext c,RhStore s,String Function(String,String)t,{bool vehicle=false})async{
 final amount=TextEditingController(),note=TextEditingController();final cats=vehicle?[t('ګیس/سونګ','Fuel/Gas'),t('تیل','Oil'),t('ترمیم','Repair'),t('نور','Other')]:[t('دکان','Shop'),t('ترانسپورت','Transport'),t('نور','Other')];String cat=cats.first;
 await showDialog(context:c,builder:(_)=>StatefulBuilder(builder:(ctx,set)=>AlertDialog(title:Text(vehicle?t('د موټر مصرف','Vehicle Expense'):t('د کاروبار مصرف','Business Expense')),content:Column(mainAxisSize:MainAxisSize.min,children:[
  DropdownButtonFormField<String>(value:cat,items:cats.map((x)=>DropdownMenuItem(value:x,child:Text(x))).toList(),onChanged:(v)=>set(()=>cat=v??cat),decoration:InputDecoration(labelText:t('کټګوري','Category'))),field(amount,t('مبلغ','Amount'),num:true),field(note,t('یادښت','Note'))]),actions:[
  TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:()async{final a=double.tryParse(amount.text)??0;if(a<=0)return;await s.addExpense(Expense(category:vehicle?'vehicle:'+cat:'business:'+cat,amount:a,note:note.text.trim(),date:DateTime.now()));if(ctx.mounted)Navigator.pop(ctx);},child:Text(t('ثبت','Save')))])));
}
Future<void> showCustomers(BuildContext c,RhStore s,String Function(String,String)t)async{
 await showModalBottomSheet(context:c,isScrollControlled:true,builder:(_)=>ListView(padding:const EdgeInsets.all(20),children:[
  Row(children:[Expanded(child:Text(t('مشتریان او پورونه','Customers & Debts'),style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900))),IconButton(onPressed:()=>showCustomerDialog(c,s,t),icon:const Icon(Icons.add))]),
   ...s.customers.map((x) => Card(
    child: ListTile(
     title: Text(x.name),
     subtitle: Text('${x.phone} • ${t('پاتې پور','Balance')}: ${money(s.customerDebt(x.id))}'),
     trailing: Row(mainAxisSize: MainAxisSize.min, children: [
      if (s.customerDebt(x.id) > 0)
       IconButton(tooltip: t('د پور قسط ثبتول','Record payment'), icon: const Icon(Icons.payments_outlined), onPressed: () => showCollectPayment(c,s,t,x)),
      PopupMenuButton<String>(
       onSelected: (v) {
        if (v == 'edit') showCustomerDialog(c,s,t,old:x);
        if (v == 'delete') deleteWithConfirm(c,s,() => s.deleteCustomer(x.id),t('دا مشتری حذف شي؟','Delete this customer?'));
       },
       itemBuilder: (_) => [
        PopupMenuItem(value:'edit', child: Text(t('سمول','Edit'))),
        PopupMenuItem(value:'delete', child: Text(t('حذف','Delete'))),
       ],
      ),
     ]),
    ),
   )),
 ]));
}
Future<void> showCollectPayment(BuildContext c,RhStore s,String Function(String,String)t,Customer customer)async{
 final amount=TextEditingController(),note=TextEditingController();
 await showDialog(context:c,builder:(_)=>AlertDialog(title:Text(t('د پور پیسې اخیستل','Receive debt payment')),content:Column(mainAxisSize:MainAxisSize.min,children:[Text(t('اوسنی پور: ','Current debt: ')+money(s.customerDebt(customer.id))),field(amount,t('ترلاسه شوې پیسې','Amount received'),num:true),field(note,t('یادښت','Note'))]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:()async{final a=double.tryParse(amount.text)??0;try{await s.collectCustomerPayment(customer.id,a,note:note.text.trim());if(c.mounted){Navigator.pop(c);ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('قسط ثبت شو','Payment recorded'))));}}catch(e){if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('مبلغ یا پور ناسم دی','Invalid amount or debt'))));}},child:Text(t('ثبت','Save')))]));
}
Future<void> showPurchases(BuildContext c,RhStore s,String Function(String,String)t)async{
 await showModalBottomSheet(context:c,builder:(_)=>ListView(padding:const EdgeInsets.all(20),children:[Text(t('خریدونه','Purchases'),style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900)),...s.purchases.reversed.map((x)=>Card(child:ListTile(title:Text(s.product(x.productId)?.name??''),subtitle:Text(x.quantity.toStringAsFixed(0)+' × '+money(x.unitCost)+' • '+(x.invoice?t('بل لري','Invoiced'):t('بې له بله','No invoice'))+' • '+(x.paymentType=='cash'?t('نغدي','Cash'):t('پور','Credit'))),trailing:PopupMenuButton<String>(onSelected:(v){if(v=='delete')deleteWithConfirm(c,s,()=>s.deletePurchase(x.id),t('دا خرید حذف شي؟','Delete this purchase?'));},itemBuilder:(_)=>[PopupMenuItem(value:'delete',child:Text(t('حذف','Delete')))])))) ]));
}
Future<void> showExpenses(BuildContext c,RhStore s,String Function(String,String)t,{bool vehicle=false})async{
 final list=s.expenses.where((e)=>vehicle?e.category.startsWith('vehicle:'):e.category.startsWith('business:')).toList();await showModalBottomSheet(context:c,builder:(_)=>ListView(padding:const EdgeInsets.all(20),children:[
  Row(children:[Expanded(child:Text(vehicle?t('د موټر مصارف','Vehicle Expenses'):t('د کاروبار مصارف','Business Expenses'),style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900))),IconButton(onPressed:()=>showExpenseDialog(c,s,t,vehicle:vehicle),icon:const Icon(Icons.add))]),
  ...list.reversed.map((x)=>Card(child:ListTile(title:Text(x.category.split(':').last),subtitle:Text(x.note),trailing:Row(mainAxisSize:MainAxisSize.min,children:[Text(money(x.amount)),PopupMenuButton<String>(onSelected:(v){if(v=='delete')deleteWithConfirm(c,s,()=>s.deleteExpense(x.id),t('دا مصرف حذف شي؟','Delete this expense?'));},itemBuilder:(_)=>[PopupMenuItem(value:'delete',child:Text(t('حذف','Delete')))])]))))
 ]));
}
Future<void> showStockAdjustment(BuildContext c,RhStore s,String Function(String,String)t)async{
 if(s.products.isEmpty){ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('لومړی جنس اضافه کړه','Add a product first'))));return;}
 String pid=s.products.first.id;final qty=TextEditingController(),reason=TextEditingController();
 await showDialog(context:c,builder:(_)=>StatefulBuilder(builder:(ctx,set)=>AlertDialog(title:Text(t('د سټاک تعدیل','Stock Adjustment')),content:Column(mainAxisSize:MainAxisSize.min,children:[
  DropdownButtonFormField<String>(value:pid,items:s.products.map((p)=>DropdownMenuItem(value:p.id,child:Text(p.name))).toList(),onChanged:(v)=>set(()=>pid=v??pid),decoration:InputDecoration(labelText:t('جنس','Product'))),
  field(qty,t('د مقدار بدلون (+ اضافه / - کمول)','Quantity change (+ add / - remove)'),num:true),
  field(reason,t('دلیل / یادښت','Reason / Note'))
 ]),actions:[TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:()async{final delta=double.tryParse(qty.text)??0;if(delta==0||reason.text.trim().isEmpty)return;try{await s.addStockAdjustment(StockAdjustment(productId:pid,quantityDelta:delta,reason:reason.text.trim(),date:DateTime.now()));if(ctx.mounted)Navigator.pop(ctx);}catch(_){if(ctx.mounted)ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content:Text(t('موجوده سټاک کافي نه دی','Insufficient stock'))));}},child:Text(t('ثبت','Save')))])));
}
Future<void> showJournal(BuildContext c,RhStore s,String Function(String,String)t)async{
 final rows=<({DateTime date,String title,String detail,double amount})>[
  ...s.sales.map((x)=>(date:x.date,title:t('خرڅلاو','Sale'),detail:(s.product(x.productId)?.name??'')+' • '+t('ترلاسه','Paid')+': '+money(x.paid),amount:x.total)),
  ...s.purchases.map((x)=>(date:x.date,title:t('خرید','Purchase'),detail:s.product(x.productId)?.name??'',amount:x.total)),
  ...s.expenses.map((x)=>(date:x.date,title:x.category.startsWith('vehicle:')?t('د موټر مصرف','Vehicle expense'):t('د کاروبار مصرف','Business expense'),detail:x.note,amount:x.amount)),
  ...s.payments.map((x)=>(date:x.date,title:t('د پور قسط','Debt payment'),detail:s.customer(x.customerId)?.name??'',amount:x.amount)),
  ...s.adjustments.map((x)=>(date:x.date,title:t('د سټاک تعدیل','Stock adjustment'),detail:(s.product(x.productId)?.name??'')+' • '+x.reason,amount:x.quantityDelta)),
  ...s.returns.map((x){final rs=s.sales.where((z)=>z.id==x.saleId).firstOrNull;return (date:x.date,title:t('واپس اخیستل','Sale return'),detail:s.product(rs?.productId??'')?.name??'',amount:x.refund);})
 ]..sort((a,b)=>b.date.compareTo(a.date));
 await showModalBottomSheet(context:c,isScrollControlled:true,builder:(_)=>SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
  Text(t('ورځنۍ روزنامچه','Daily Journal'),style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900)),
  if(rows.isEmpty)Empty(text:t('تر اوسه ثبت نشته','No entries yet')),
  ...rows.map((x)=>Card(child:ListTile(title:Text(x.title),subtitle:Text(x.detail+' • '+x.date.toLocal().toString().substring(0,16)),trailing:Text(money(x.amount)))))
 ])));
}
Future<void> showReports(BuildContext c,RhStore s,String Function(String,String)t)async{
 final sales=s.sales.fold(0.0,(a,x)=>a+(x.total-(s.saleReturnedQty(x.id)*x.unitPrice)));
 final gross=s.sales.fold(0.0,(a,x)=>a+s.saleProfit(x));
 final net=gross-s.totalExpenses;
 await showDialog(context:c,builder:(_)=>AlertDialog(
  title:Text(t('راپورونه','Reports')),
  content:SingleChildScrollView(child:Column(
   mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
    Text(t('مالي لنډیز','Financial summary'),style:const TextStyle(fontWeight:FontWeight.w900)),
    Text(t('ټول خرڅلاو','Total sales')+': '+money(sales)),
    Text(t('ناخالصه ګټه','Gross profit')+': '+money(gross)),
    Text(t('ټول مصارف','Expenses')+': '+money(s.totalExpenses)),
    Text(t('خالصه ګټه','Net profit')+': '+money(net)),
    Text(t('ټول پور','Receivables')+': '+money(s.totalDebt)),
    const Divider(),
    Text(t('د سټاک راپور','Stock report'),style:const TextStyle(fontWeight:FontWeight.w900)),
    if(s.products.isEmpty)Text(t('جنس نشته','No products')),
    ...s.products.map((p)=>Text('${p.name}: ${p.quantity}'+(p.quantity<=p.lowStockThreshold?' • '+t('کم سټاک','Low stock'):''))),
    const Divider(),
    Text(t('د مشتریانو پورونه','Customer balances'),style:const TextStyle(fontWeight:FontWeight.w900)),
    if(s.customers.isEmpty)Text(t('مشتری نشته','No customers')),
    ...s.customers.where((x)=>s.customerDebt(x.id)>0).map((x)=>Text('${x.name}: ${money(s.customerDebt(x.id))}')),
   ],
  )),
  actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(t('بندول','Close')))],
 ));
}
Future<void> showSettings(BuildContext c,RhStore s,String Function(String,String)t,{required VoidCallback onLanguage})async{
 await showDialog(context:c,builder:(_)=>AlertDialog(
  title:Text(t('تنظیمات','Settings')),
  content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
   ListTile(leading:const Icon(Icons.language),title:Text(t('ژبه','Language')),subtitle:Text(t('پښتو','English')),onTap:(){Navigator.pop(c);onLanguage();}),
   ListTile(leading:const Icon(Icons.security),title:Text(t('امنیت','Security')),onTap:(){Navigator.pop(c);showSecurity(c,t);}),
   ListTile(leading:const Icon(Icons.backup),title:Text(t('Backup / Restore','Backup / Restore')),onTap:(){Navigator.pop(c);showFileBackup(c,s,t);}),
   ListTile(leading:const Icon(Icons.receipt_long),title:Text(t('PDF رسید','PDF receipt')),onTap:(){Navigator.pop(c);showReceiptPicker(c,s,t);}),
   ListTile(leading:const Icon(Icons.email),title:Text('Gmail / Email'),onTap:(){Navigator.pop(c);openGmail(c,t);}),
   ListTile(leading:const Icon(Icons.delete_sweep),title:Text(t('Trial Data پاکول','Clear trial data')),onTap:(){Navigator.pop(c);confirmClear(c,s,t);}),
   const Divider(),
   Text('RH Commerce',style:const TextStyle(fontWeight:FontWeight.w900)),
   Text(t('Offline کاروباري مدیریت • AFN','Offline business management • AFN'),style:TextStyle(color:Colors.grey,fontSize:12))
  ])),
  actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(t('بندول','Close')))]
 ));
}
Future<void> showBackup(BuildContext c,RhStore s,String Function(String,String)t)async{
 final ctrl=TextEditingController();await showDialog(context:c,builder:(_)=>AlertDialog(title:Text(t('Backup / Restore','Backup / Restore')),content:SingleChildScrollView(child:Column(children:[
  FilledButton.icon(onPressed:()async{await Clipboard.setData(ClipboardData(text:s.backup()));if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('Backup کاپي شو','Backup copied'))));},icon:const Icon(Icons.copy),label:Text(t('Backup کاپي کول','Copy backup'))),
  const SizedBox(height:12),TextField(controller:ctrl,maxLines:5,decoration:InputDecoration(labelText:t('Restore JSON دلته واچوه','Paste backup JSON here')))
 ])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:()async{final ok=await s.restore(ctrl.text);if(c.mounted){Navigator.pop(c);ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(ok?t('Restore بریالی شو','Restore successful'):t('Restore ناکام شو','Restore failed'))));}},child:Text(t('Restore','Restore')))]));
}
Future<void> confirmClear(BuildContext c,RhStore s,String Function(String,String)t)async{
 final ok=await showDialog<bool>(context:c,builder:(_)=>AlertDialog(title:Text(t('Trial Data پاکول؟','Clear trial data?')),content:Text(t('دا عمل ټول محلي معلومات پاکوي.','This clears all local data.')),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:()=>Navigator.pop(c,true),child:Text(t('پاکول','Clear')))]));if(ok==true)await s.clearTrialData();
}

Future<void> showSecurity(BuildContext c,String Function(String,String)t)async{
  final p=await SharedPreferences.getInstance();
  final pin=TextEditingController(),confirm=TextEditingController();
  bool enabled=p.getBool('rh_lock_enabled')??false, bio=p.getBool('rh_biometric_enabled')??false;
  await showDialog(context:c,builder:(_)=>StatefulBuilder(builder:(ctx,set)=>AlertDialog(
    title:Text(t('امنیت','Security')),
    content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
      SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(t('د اپلیکیشن PIN قفل','App PIN lock')),value:enabled,onChanged:(v)=>set(()=>enabled=v)),
      if(enabled) ...[
        TextField(controller:pin,obscureText:true,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:t('نوی PIN','New PIN'))),
        TextField(controller:confirm,obscureText:true,keyboardType:TextInputType.number,decoration:InputDecoration(labelText:t('PIN بیا ولیکه','Confirm PIN'))),
      ],
      SwitchListTile(contentPadding:EdgeInsets.zero,title:Text(t('بایومیټریک','Biometric')),value:bio,onChanged:(v)=>set(()=>bio=v)),
    ])),
    actions:[
      TextButton(onPressed:()=>Navigator.pop(ctx),child:Text(t('لغوه','Cancel'))),
      FilledButton(onPressed:()async{
        if(enabled){
          if(pin.text.length<4||pin.text!=confirm.text){ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content:Text(t('PIN باید لږ تر لږه ۴ عدد وي او یو شان وي','PIN must be at least 4 digits and match'))));return;}
          await p.setString('rh_pin_hash',sha256.convert(utf8.encode(pin.text)).toString());
        }
        await p.setBool('rh_lock_enabled',enabled); await p.setBool('rh_biometric_enabled',bio);
        if(ctx.mounted)Navigator.pop(ctx);
      },child:Text(t('ثبت','Save')))
    ])));
  final auth=LocalAuthentication();
  bool supported=false,biometric=false;
  try{supported=await auth.isDeviceSupported();biometric=await auth.canCheckBiometrics;}catch(_){}
  if(!c.mounted)return;
  await showDialog(context:c,builder:(_)=>AlertDialog(
    title:Text(t('امنیت','Security')),
    content:Column(mainAxisSize:MainAxisSize.min,crossAxisAlignment:CrossAxisAlignment.start,children:[
      Text(t('د موبایل بایومیټریک ملاتړ: ','Device biometric support: ')+(supported?t('شته','Available'):t('نشته','Not available'))),
      Text(t('Fingerprint / Face: ','Fingerprint / Face: ')+(biometric?t('شته','Available'):t('نشته','Not available'))),
      const SizedBox(height:12),
      FilledButton.icon(onPressed:!supported?null:()async{try{final ok=await auth.authenticate(localizedReason:t('د RH Commerce د خلاصولو لپاره تایید وکړئ','Authenticate to access RH Commerce'),biometricOnly:false);if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(ok?t('تایید بریالی شو','Authentication successful'):t('تایید لغوه شو','Authentication canceled'))));}catch(_){if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('بایومیټریک فعال نه شو','Biometric authentication failed'))));}},icon:const Icon(Icons.fingerprint),label:Text(t('بایومیټریک وازمویه','Test biometrics')))
    ]),
    actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(t('بندول','Close')))]
  ));
}


Future<void> showFileBackup(BuildContext c,RhStore s,String Function(String,String)t)async{
 await showDialog(context:c,builder:(_)=>AlertDialog(title:Text(t('فایلي Backup / Restore','File Backup / Restore')),content:Column(mainAxisSize:MainAxisSize.min,children:[
  FilledButton.icon(icon:const Icon(Icons.save_alt),label:Text(t('Backup فایل جوړول','Create backup file')),onPressed:()async{try{final path=await FilePicker.platform.saveFile(dialogTitle:'Save RH Commerce Backup',fileName:'rh_commerce_backup.json',type:FileType.custom,allowedExtensions:['json']);if(path==null)return;await File(path).writeAsString(s.backup());if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('Backup فایل جوړ شو','Backup file created'))));}catch(_){if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('Backup جوړ نه شو','Backup failed'))));}}),
  const SizedBox(height:10),
  FilledButton.icon(icon:const Icon(Icons.folder_open),label:Text(t('Backup فایل Restore کول','Restore backup file')),onPressed:()async{try{final r=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['json'],withData:true);if(r==null)return;final f=r.files.single;final text=f.path!=null?await File(f.path!).readAsString():utf8.decode(f.bytes!);final ok=await s.restore(text);if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(ok?t('Restore بریالی شو','Restore successful'):t('Restore ناکام شو','Restore failed'))));}catch(_){if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('Restore ناکام شو','Restore failed'))));}}),
  const SizedBox(height:8),Text(t('Backup فایل په خوندي ځای کې وساته.','Keep the backup file in a safe place.'),style:TextStyle(color:Colors.grey,fontSize:12))
 ]),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(t('بندول','Close')))]));
}

Future<void> showReceiptPicker(BuildContext c,RhStore s,String Function(String,String)t)async{
 if(s.sales.isEmpty){ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('لومړی خرڅلاو ثبت کړه','Record a sale first'))));return;}
 await showModalBottomSheet(context:c,builder:(_)=>ListView(padding:const EdgeInsets.all(18),children:[
  Text(t('د رسید لپاره خرڅلاو وټاکه','Select a sale for receipt'),style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900)),
  ...s.sales.reversed.map((sale){final p=s.product(sale.productId);final cu=s.customer(sale.customerId);return Card(child:ListTile(
    title:Text(p?.name??t('حذف شوی جنس','Deleted product')),
    subtitle:Text(sale.quantity.toString()+' × '+money(sale.unitPrice)+' • '+(cu?.name??t('نقدي','Cash'))),
    trailing:const Icon(Icons.picture_as_pdf),
    onTap:()=>_shareReceipt(c,sale,s,t),
  ));})
 ]));
}
Future<void> _shareReceipt(BuildContext c,Sale sale,RhStore s,String Function(String,String)t)async{
 final p=s.product(sale.productId);final cu=s.customer(sale.customerId);final doc=pw.Document();
 doc.addPage(pw.Page(build:(_)=>pw.Column(children:[
  pw.Text('RH Commerce',style:pw.TextStyle(fontSize:22,fontWeight:pw.FontWeight.bold)),pw.SizedBox(height:12),pw.Text('Receipt'),pw.Divider(),
  pw.Text('Product: '+(p?.name??'')),pw.Text('Quantity: '+sale.quantity.toString()),pw.Text('Unit price: '+sale.unitPrice.toStringAsFixed(2)+' AFN'),
  pw.Text('Total: '+(sale.total-(s.saleReturnedQty(sale.id)*sale.unitPrice)).toStringAsFixed(2)+' AFN'),pw.Text('Paid: '+sale.paid.toStringAsFixed(2)+' AFN'),
  pw.Text('Balance: '+s.saleRemaining(sale).toStringAsFixed(2)+' AFN'),if(cu!=null)pw.Text('Customer: '+cu.name),pw.SizedBox(height:20),pw.Text('Rafi Habibi • RH Commerce')
 ])));
 await Printing.sharePdf(bytes:await doc.save(),filename:'rh_receipt_'+sale.id+'.pdf');
 if(c.mounted)Navigator.pop(c);
}
Future<void> openGmail(BuildContext c,String Function(String,String)t)async{
 try{final ok=await launchUrl(Uri.parse('https://mail.google.com/mail/u/0/#inbox?compose=new'),mode:LaunchMode.externalApplication);if(!ok&&c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('Gmail خلاص نه شو','Gmail could not be opened'))));}catch(_){if(c.mounted)ScaffoldMessenger.of(c).showSnackBar(SnackBar(content:Text(t('Gmail خلاص نه شو','Gmail could not be opened'))));}
}

Future<void> showCashReconciliation(BuildContext c,RhStore s,String Function(String,String)t)async{
 final opening=TextEditingController(),closing=TextEditingController(),note=TextEditingController();final now=DateTime.now();
 await showDialog(context:c,builder:(_)=>AlertDialog(title:Text(t('د نغدو پیسو تصفیه','Cash Reconciliation')),content:SingleChildScrollView(child:Column(mainAxisSize:MainAxisSize.min,children:[
  field(opening,t('د ورځې پیل Cash','Opening cash'),num:true),field(closing,t('حقیقي Closing Cash','Actual closing cash'),num:true),field(note,t('یادښت','Note')),
  Text(t('د ثبت وروسته Expected Cash حسابېږي.','Expected cash is calculated after saving.'),style:TextStyle(color:Colors.grey,fontSize:12))
 ])),actions:[TextButton(onPressed:()=>Navigator.pop(c),child:Text(t('لغوه','Cancel'))),FilledButton(onPressed:()async{final o=double.tryParse(opening.text)??-1,cl=double.tryParse(closing.text)??-1;if(o<0||cl<0)return;await s.addCashReconciliation(CashReconciliation(date:now,openingCash:o,closingCash:cl,note:note.text.trim()));if(c.mounted)Navigator.pop(c);},child:Text(t('ثبت','Save')))]));
}

Future<void> showAuditHistory(BuildContext c,RhStore s,String Function(String,String)t)async{
 await showModalBottomSheet(context:c,isScrollControlled:true,builder:(_)=>SafeArea(child:ListView(padding:const EdgeInsets.all(18),children:[
  Text(t('د فعالیتونو تاریخچه','Audit History'),style:const TextStyle(fontSize:22,fontWeight:FontWeight.w900)),if(s.audit.isEmpty)Empty(text:t('تر اوسه فعالیت نشته','No activity yet')),
  ...s.audit.reversed.map((x)=>Card(child:ListTile(title:Text(x.action),subtitle:Text(x.details+' • '+x.date.toLocal().toString().substring(0,16)))))
 ])));
}
