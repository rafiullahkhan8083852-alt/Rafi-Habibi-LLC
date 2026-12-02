import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

int _lastId=0;
String _id(){final now=DateTime.now().microsecondsSinceEpoch;if(now<=_lastId){_lastId++;}else{_lastId=now;}return _lastId.toString();}

class Product{
 Product({String? id,required this.name,required this.purchasePrice,required this.salePrice,required this.quantity,required this.lowStockThreshold}):id=id??_id();
 final String id; String name; double purchasePrice,salePrice,quantity,lowStockThreshold;
 Map<String,dynamic> toJson()=>{'id':id,'name':name,'purchasePrice':purchasePrice,'salePrice':salePrice,'quantity':quantity,'lowStockThreshold':lowStockThreshold};
 factory Product.fromJson(Map<String,dynamic> j)=>Product(id:j['id']?.toString(),name:(j['name']??'') as String,purchasePrice:(j['purchasePrice'] as num? ??0).toDouble(),salePrice:(j['salePrice'] as num? ??0).toDouble(),quantity:(j['quantity'] as num? ??0).toDouble(),lowStockThreshold:(j['lowStockThreshold'] as num? ??0).toDouble());
}
class Customer{
 Customer({String? id,required this.name,this.phone=''}):id=id??_id();
 final String id; String name,phone;
 Map<String,dynamic> toJson()=>{'id':id,'name':name,'phone':phone};
 factory Customer.fromJson(Map<String,dynamic> j)=>Customer(id:j['id']?.toString(),name:(j['name']??'') as String,phone:(j['phone']??'') as String);
}
class Sale{
 Sale({String? id,required this.productId,required this.customerId,required this.quantity,required this.unitPrice,required this.costPrice,required this.paid,required this.date}):id=id??_id();
 final String id; final String productId; final String? customerId; final double quantity,unitPrice,costPrice; double paid; final DateTime date;
 double get total=>quantity*unitPrice; double get remaining=>total-paid; double get profit=>quantity*(unitPrice-costPrice);
 Map<String,dynamic> toJson()=>{'id':id,'productId':productId,'customerId':customerId,'quantity':quantity,'unitPrice':unitPrice,'costPrice':costPrice,'paid':paid,'date':date.toIso8601String()};
 factory Sale.fromJson(Map<String,dynamic> j)=>Sale(id:j['id']?.toString(),productId:j['productId'].toString(),customerId:j['customerId']?.toString(),quantity:(j['quantity'] as num? ??0).toDouble(),unitPrice:(j['unitPrice'] as num? ??0).toDouble(),costPrice:(j['costPrice'] as num? ??0).toDouble(),paid:(j['paid'] as num? ??0).toDouble(),date:DateTime.tryParse(j['date']?.toString()??'')??DateTime.now());
}
class Purchase{
 Purchase({String? id,required this.productId,required this.quantity,required this.unitCost,required this.date,this.invoice=false,this.paymentType='cash'}):id=id??_id();
 final String id,productId; final double quantity,unitCost; final DateTime date; final bool invoice; final String paymentType;
 double get total=>quantity*unitCost;
 Map<String,dynamic> toJson()=>{'id':id,'productId':productId,'quantity':quantity,'unitCost':unitCost,'date':date.toIso8601String(),'invoice':invoice,'paymentType':paymentType};
 factory Purchase.fromJson(Map<String,dynamic> j)=>Purchase(id:j['id']?.toString(),productId:j['productId'].toString(),quantity:(j['quantity'] as num? ??0).toDouble(),unitCost:(j['unitCost'] as num? ??0).toDouble(),date:DateTime.tryParse(j['date']?.toString()??'')??DateTime.now(),invoice:j['invoice']==true,paymentType:(j['paymentType']??'cash') as String);
}
class Expense{
 Expense({String? id,required this.category,required this.amount,required this.note,required this.date}):id=id??_id();
 final String id,category,note; final double amount; final DateTime date;
 Map<String,dynamic> toJson()=>{'id':id,'category':category,'amount':amount,'note':note,'date':date.toIso8601String()};
 factory Expense.fromJson(Map<String,dynamic> j)=>Expense(id:j['id']?.toString(),category:(j['category']??'business') as String,amount:(j['amount'] as num? ??0).toDouble(),note:(j['note']??'') as String,date:DateTime.tryParse(j['date']?.toString()??'')??DateTime.now());
}

class DebtPayment{
 DebtPayment({String? id,required this.customerId,required this.amount,required this.date,this.note=''}):id=id??_id();
 final String id,customerId,note; final double amount; final DateTime date;
 Map<String,dynamic> toJson()=>{'id':id,'customerId':customerId,'amount':amount,'date':date.toIso8601String(),'note':note};
 factory DebtPayment.fromJson(Map<String,dynamic> j)=>DebtPayment(id:j['id']?.toString(),customerId:(j['customerId']??'').toString(),amount:(j['amount'] as num? ??0).toDouble(),date:DateTime.tryParse(j['date']?.toString()??'')??DateTime.now(),note:(j['note']??'').toString());
}
class SaleReturn{
 SaleReturn({String? id,required this.saleId,required this.quantity,required this.refund,required this.date,this.note=''}):id=id??_id();
 final String id,saleId,note; final double quantity,refund; final DateTime date;
 Map<String,dynamic> toJson()=>{'id':id,'saleId':saleId,'quantity':quantity,'refund':refund,'date':date.toIso8601String(),'note':note};
 factory SaleReturn.fromJson(Map<String,dynamic> j)=>SaleReturn(id:j['id']?.toString(),saleId:(j['saleId']??'').toString(),quantity:(j['quantity'] as num? ??0).toDouble(),refund:(j['refund'] as num? ??0).toDouble(),date:DateTime.tryParse(j['date']?.toString()??'')??DateTime.now(),note:(j['note']??'').toString());
}
class AuditEntry{
 AuditEntry({String? id,required this.action,required this.details,required this.date}):id=id??_id();
 final String id,action,details; final DateTime date;
 Map<String,dynamic> toJson()=>{'id':id,'action':action,'details':details,'date':date.toIso8601String()};
 factory AuditEntry.fromJson(Map<String,dynamic> j)=>AuditEntry(id:j['id']?.toString(),action:(j['action']??'').toString(),details:(j['details']??'').toString(),date:DateTime.tryParse(j['date']?.toString()??'')??DateTime.now());
}
class CashReconciliation{
 CashReconciliation({String? id,required this.date,required this.openingCash,required this.closingCash,this.note=''}):id=id??_id();
 final String id; final DateTime date; final double openingCash,closingCash; final String note;
 Map<String,dynamic> toJson()=>{'id':id,'date':date.toIso8601String(),'openingCash':openingCash,'closingCash':closingCash,'note':note};
 factory CashReconciliation.fromJson(Map<String,dynamic> j)=>CashReconciliation(id:j['id']?.toString(),date:DateTime.tryParse(j['date']?.toString()??'')??DateTime.now(),openingCash:(j['openingCash'] as num? ??0).toDouble(),closingCash:(j['closingCash'] as num? ??0).toDouble(),note:(j['note']??'').toString());
}
class StockAdjustment{
 StockAdjustment({String? id,required this.productId,required this.quantityDelta,required this.reason,required this.date}):id=id??_id();
 final String id,productId,reason; final double quantityDelta; final DateTime date;
 Map<String,dynamic> toJson()=>{'id':id,'productId':productId,'quantityDelta':quantityDelta,'reason':reason,'date':date.toIso8601String()};
 factory StockAdjustment.fromJson(Map<String,dynamic> j)=>StockAdjustment(id:j['id']?.toString(),productId:(j['productId']??'').toString(),quantityDelta:(j['quantityDelta'] as num? ??0).toDouble(),reason:(j['reason']??'').toString(),date:DateTime.tryParse(j['date']?.toString()??'')??DateTime.now());
}
class RhStore extends ChangeNotifier{
 static const _key='rh_commerce_data_v3';
 static const _legacyKey='rh_commerce_data_v2';
 final products=<Product>[],customers=<Customer>[],sales=<Sale>[],purchases=<Purchase>[],expenses=<Expense>[]; final payments=<DebtPayment>[],adjustments=<StockAdjustment>[],returns=<SaleReturn>[],audit=<AuditEntry>[],cashReconciliations=<CashReconciliation>[]; bool ready=false;
 Future<void> load()async{final p=await SharedPreferences.getInstance(),raw=p.getString(_key)??p.getString(_legacyKey);if(raw!=null&&raw.isNotEmpty){final r=Map<String,dynamic>.from(jsonDecode(raw));products..clear()..addAll(_list(r['products'],Product.fromJson));customers..clear()..addAll(_list(r['customers'],Customer.fromJson));sales..clear()..addAll(_list(r['sales'],Sale.fromJson));purchases..clear()..addAll(_list(r['purchases'],Purchase.fromJson));expenses..clear()..addAll(_list(r['expenses'],Expense.fromJson));payments..clear()..addAll(_list(r['payments'],DebtPayment.fromJson));adjustments..clear()..addAll(_list(r['adjustments'],StockAdjustment.fromJson));returns..clear()..addAll(_list(r['returns'],SaleReturn.fromJson));audit..clear()..addAll(_list(r['audit'],AuditEntry.fromJson));cashReconciliations..clear()..addAll(_list(r['cashReconciliations'],CashReconciliation.fromJson));}ready=true;notifyListeners();}
 List<T> _list<T>(dynamic v,T Function(Map<String,dynamic>) f)=>v is List?v.map((e)=>f(Map<String,dynamic>.from(e as Map))).toList():<T>[];
 Future<void> _save()async{final p=await SharedPreferences.getInstance();await p.setString(_key,jsonEncode({'version':3,'products':products.map((e)=>e.toJson()).toList(),'customers':customers.map((e)=>e.toJson()).toList(),'sales':sales.map((e)=>e.toJson()).toList(),'purchases':purchases.map((e)=>e.toJson()).toList(),'expenses':expenses.map((e)=>e.toJson()).toList(),'payments':payments.map((e)=>e.toJson()).toList(),'adjustments':adjustments.map((e)=>e.toJson()).toList(),'returns':returns.map((e)=>e.toJson()).toList(),'audit':audit.map((e)=>e.toJson()).toList(),'cashReconciliations':cashReconciliations.map((e)=>e.toJson()).toList()}));notifyListeners();}
 Product? product(String id){for(final x in products){if(x.id==id)return x;}return null;}
 Customer? customer(String? id){if(id==null)return null;for(final x in customers){if(x.id==id)return x;}return null;}
 double customerDebt(String id)=>sales.where((s)=>s.customerId==id).fold(0.0,(a,s)=>a+saleRemaining(s));
 double saleReturnedQty(String saleId)=>returns.where((r)=>r.saleId==saleId).fold(0.0,(a,r)=>a+r.quantity);
 double saleRefunded(String saleId)=>returns.where((r)=>r.saleId==saleId).fold(0.0,(a,r)=>a+r.refund);
 double saleRemaining(Sale s)=>((s.total-(saleReturnedQty(s.id)*s.unitPrice))-(s.paid-saleRefunded(s.id))).clamp(0.0,double.infinity);
 double saleProfit(Sale s)=>s.profit-returns.where((r)=>r.saleId==s.id).fold(0.0,(a,r)=>a+r.quantity*(s.unitPrice-s.costPrice));
 double get todaySales{final n=DateTime.now();return sales.where((s)=>_day(s.date,n)).fold(0.0,(a,s)=>a+s.total);}
 double get todayProfit{final n=DateTime.now();final p=sales.where((s)=>_day(s.date,n)).fold(0.0,(a,s)=>a+saleProfit(s)),e=expenses.where((x)=>_day(x.date,n)).fold(0.0,(a,x)=>a+x.amount);return p-e;}
 double get totalDebt=>sales.fold(0.0,(a,s)=>a+saleRemaining(s));
 int get lowStockCount=>products.where((p)=>p.quantity<=p.lowStockThreshold).length;
 double get totalExpenses=>expenses.fold(0.0,(a,e)=>a+e.amount);
double get totalCashSales=>sales.fold(0.0,(a,s)=>a+s.paid);
double get totalDebtPayments=>payments.fold(0.0,(a,p)=>a+p.amount);
double get totalCashPurchases=>purchases.where((p)=>p.paymentType=='cash').fold(0.0,(a,p)=>a+p.total);
double expectedCashFor(DateTime day,double openingCash)=>openingCash+
  sales.where((s)=>_day(s.date,day)).fold(0.0,(a,s)=>a+s.paid)+
  payments.where((p)=>_day(p.date,day)).fold(0.0,(a,p)=>a+p.amount)-
  purchases.where((p)=>_day(p.date,day)&&p.paymentType=='cash').fold(0.0,(a,p)=>a+p.total)-
  expenses.where((e)=>_day(e.date,day)).fold(0.0,(a,e)=>a+e.amount);
Future<void> addAudit(String action,String details)async{audit.add(AuditEntry(action:action,details:details,date:DateTime.now()));}
Future<void> addCashReconciliation(CashReconciliation x)async{if(!x.openingCash.isFinite||x.openingCash<0||!x.closingCash.isFinite||x.closingCash<0)throw Exception('Invalid cash reconciliation');cashReconciliations.add(x);await addAudit('Cash reconciliation','Closing cash recorded: '+x.closingCash.toStringAsFixed(2)+' AFN');await _save();}
 Future<void> addProduct(Product x)async{_validateProduct(x);if(products.any((p)=>p.id==x.id))throw Exception('Duplicate product');products.add(x);await addAudit('Product added',x.name);await _save();}
 Future<void> updateProduct(Product x)async{_validateProduct(x);final i=products.indexWhere((p)=>p.id==x.id);if(i>=0){products[i]=x;await addAudit('Product updated',x.name);await _save();}}
 Future<void> deleteProduct(String id)async{if(sales.any((s)=>s.productId==id)||purchases.any((p)=>p.productId==id))return;products.removeWhere((p)=>p.id==id);await _save();}
 Future<void> addCustomer(Customer x)async{customers.add(x);await addAudit('Customer added',x.name);await _save();}
 Future<void> updateCustomer(Customer x)async{final i=customers.indexWhere((c)=>c.id==x.id);if(i>=0){customers[i]=x;await _save();}}
 Future<void> deleteCustomer(String id)async{if(sales.any((s)=>s.customerId==id))return;customers.removeWhere((c)=>c.id==id);await _save();}
 Future<void> addSale(Sale x)async{final p=product(x.productId);if(p==null||!x.quantity.isFinite||x.quantity<=0||x.quantity>p.quantity||!x.unitPrice.isFinite||x.unitPrice<=0||!x.costPrice.isFinite||x.costPrice<0||!x.paid.isFinite||x.paid<0||x.paid>x.total+0.000001||(x.remaining>0&&x.customerId==null)||(x.customerId!=null&&customer(x.customerId)==null))throw Exception('Invalid sale');p.quantity-=x.quantity;sales.add(x);await addAudit('Sale added',p.name+' • '+x.quantity.toString()+' × '+x.unitPrice.toString()+' AFN');await _save();}
 Future<void> updateSale(Sale x)async{final i=sales.indexWhere((s)=>s.id==x.id);if(i<0)return;final old=sales[i],op=product(old.productId),np=product(x.productId);if(op==null||np==null)throw Exception('Product not found');final available=np.quantity+(op.id==np.id?old.quantity:0);if(!x.quantity.isFinite||x.quantity<=0||x.quantity>available||!x.unitPrice.isFinite||x.unitPrice<=0||!x.costPrice.isFinite||x.costPrice<0||!x.paid.isFinite||x.paid<0||x.paid>x.total+0.000001||(x.remaining>0&&x.customerId==null)||(x.customerId!=null&&customer(x.customerId)==null))throw Exception('Invalid sale or insufficient stock');if(op.id==np.id){np.quantity=available-x.quantity;}else{op.quantity+=old.quantity;np.quantity-=x.quantity;}sales[i]=x;await addAudit('Sale updated',x.id);await _save();}
 Future<void> deleteSale(String id)async{final i=sales.indexWhere((s)=>s.id==id);if(i<0)return;final s=sales[i];product(s.productId)?.quantity+=s.quantity;sales.removeAt(i);returns.removeWhere((r)=>r.saleId==id);await addAudit('Sale deleted',id);await _save();}
 Future<void> addPurchase(Purchase x)async{final p=product(x.productId);if(p==null||!x.quantity.isFinite||x.quantity<=0||!x.unitCost.isFinite||x.unitCost<=0)throw Exception('Invalid purchase');p.quantity+=x.quantity;p.purchasePrice=x.unitCost;purchases.add(x);await addAudit('Purchase added',p.name+' • '+x.quantity.toString()+' × '+x.unitCost.toString()+' AFN');await _save();}
 Future<void> deletePurchase(String id)async{final i=purchases.indexWhere((p)=>p.id==id);if(i<0)return;final x=purchases[i],p=product(x.productId);if(p==null)throw Exception('Product not found');if(sales.any((s)=>s.productId==x.productId)||adjustments.any((a)=>a.productId==x.productId))throw Exception('Cannot remove purchase after sales or stock adjustments exist');if(p.quantity<x.quantity)throw Exception('Cannot remove purchase: insufficient stock');p.quantity-=x.quantity;purchases.removeAt(i);await addAudit('Purchase deleted',id);await _save();}
 Future<void> addSaleReturn(SaleReturn x)async{
  final s=sales.cast<Sale?>().firstWhere((v)=>v?.id==x.saleId,orElse:()=>null);
  if(s==null||!x.quantity.isFinite||x.quantity<=0||!x.refund.isFinite||x.refund<0)throw Exception('Invalid return');
  final remainingQty=s.quantity-saleReturnedQty(s.id);
  if(x.quantity>remainingQty+0.000001)throw Exception('Return quantity exceeds sale');
  final maxRefund=s.paid-saleRefunded(s.id);
  if(x.refund>maxRefund+0.000001)throw Exception('Refund exceeds paid amount');
  final p=product(s.productId);if(p==null)throw Exception('Product not found');
  p.quantity+=x.quantity;returns.add(x);await addAudit('Sale return',p.name+' • '+x.quantity.toString()+' returned • refund '+x.refund.toString()+' AFN');await _save();
}
Future<void> collectCustomerPayment(String customerId,double amount,{String note=''})async{if(amount<=0||customer(customerId)==null)throw Exception('Invalid payment');final due=sales.where((s)=>s.customerId==customerId&&s.remaining>0).toList()..sort((a,b)=>a.date.compareTo(b.date));final total=due.fold(0.0,(a,s)=>a+s.remaining);if(amount>total+0.000001)throw Exception('Payment exceeds outstanding debt');var left=amount;for(final sale in due){if(left<=0)break;final part=left<sale.remaining?left:sale.remaining;sale.paid+=part;left-=part;}payments.add(DebtPayment(customerId:customerId,amount:amount,date:DateTime.now(),note:note));await addAudit('Debt payment',(customer(customerId)?.name??customerId)+' • '+amount.toString()+' AFN');await _save();}
 Future<void> addStockAdjustment(StockAdjustment x)async{final p=product(x.productId);if(p==null||x.quantityDelta==0||p.quantity+x.quantityDelta<0)throw Exception('Invalid stock adjustment');p.quantity+=x.quantityDelta;adjustments.add(x);await addAudit('Stock adjustment',p.name+' • '+x.quantityDelta.toString());await _save();}
 Future<void> addExpense(Expense x)async{if(!x.amount.isFinite||x.amount<=0)throw Exception('Invalid expense');expenses.add(x);await addAudit('Expense added',x.category+' • '+x.amount.toString()+' AFN');await _save();}
 Future<void> deleteExpense(String id)async{expenses.removeWhere((e)=>e.id==id);await _save();}
 Future<void> clearTrialData()async{products.clear();customers.clear();sales.clear();purchases.clear();expenses.clear();payments.clear();adjustments.clear();returns.clear();audit.clear();cashReconciliations.clear();await _save();}
 String backup()=>jsonEncode({'version':4,'products':products.map((e)=>e.toJson()).toList(),'customers':customers.map((e)=>e.toJson()).toList(),'sales':sales.map((e)=>e.toJson()).toList(),'purchases':purchases.map((e)=>e.toJson()).toList(),'expenses':expenses.map((e)=>e.toJson()).toList(),'payments':payments.map((e)=>e.toJson()).toList(),'adjustments':adjustments.map((e)=>e.toJson()).toList(),'returns':returns.map((e)=>e.toJson()).toList(),'audit':audit.map((e)=>e.toJson()).toList(),'cashReconciliations':cashReconciliations.map((e)=>e.toJson()).toList()});
 Future<bool> restore(String text)async{
  try{
    final r=Map<String,dynamic>.from(jsonDecode(text));
    final version=r['version'];
    if(version is num && version.toInt()>4)return false;
    final np=_list(r['products'],Product.fromJson),nc=_list(r['customers'],Customer.fromJson),ns=_list(r['sales'],Sale.fromJson),npu=_list(r['purchases'],Purchase.fromJson),ne=_list(r['expenses'],Expense.fromJson),npm=_list(r['payments'],DebtPayment.fromJson),na=_list(r['adjustments'],StockAdjustment.fromJson),nr=_list(r['returns'],SaleReturn.fromJson),nau=_list(r['audit'],AuditEntry.fromJson),ncr=_list(r['cashReconciliations'],CashReconciliation.fromJson);
    final productIds=np.map((x)=>x.id).toSet(),customerIds=nc.map((x)=>x.id).toSet(),saleIds=ns.map((x)=>x.id).toSet();
    if(productIds.length!=np.length||customerIds.length!=nc.length||saleIds.length!=ns.length)return false;
    if(np.any((x)=>x.id.isEmpty||x.name.trim().isEmpty||!x.purchasePrice.isFinite||!x.salePrice.isFinite||!x.quantity.isFinite||!x.lowStockThreshold.isFinite||x.purchasePrice<0||x.salePrice<=0||x.quantity<0||x.lowStockThreshold<0))return false;
    if(ns.any((x)=>x.id.isEmpty||!productIds.contains(x.productId)||(x.customerId!=null&&!customerIds.contains(x.customerId))||x.quantity<=0||!x.quantity.isFinite||!x.unitPrice.isFinite||!x.costPrice.isFinite||!x.paid.isFinite||x.unitPrice<0||x.costPrice<0||x.paid<0||x.paid>x.total||(x.paid<x.total&&x.customerId==null)))return false;
    if(npu.any((x)=>x.id.isEmpty||!productIds.contains(x.productId)||x.quantity<=0||!x.quantity.isFinite||!x.unitCost.isFinite||x.unitCost<0))return false;
    if(ne.any((x)=>x.id.isEmpty||x.amount<=0||!x.amount.isFinite))return false;
    if(npm.any((x)=>x.id.isEmpty||!customerIds.contains(x.customerId)||x.amount<=0||!x.amount.isFinite))return false;
    if(na.any((x)=>x.id.isEmpty||!productIds.contains(x.productId)||x.quantityDelta==0||!x.quantityDelta.isFinite))return false;
    if(nr.any((x)=>x.id.isEmpty||!saleIds.contains(x.saleId)||x.quantity<=0||!x.quantity.isFinite||x.refund<0||!x.refund.isFinite))return false;
    if(nau.any((x)=>x.id.isEmpty)||ncr.any((x)=>x.id.isEmpty||!x.openingCash.isFinite||!x.closingCash.isFinite))return false;
    products..clear()..addAll(np);customers..clear()..addAll(nc);sales..clear()..addAll(ns);purchases..clear()..addAll(npu);expenses..clear()..addAll(ne);payments..clear()..addAll(npm);adjustments..clear()..addAll(na);returns..clear()..addAll(nr);audit..clear()..addAll(nau);cashReconciliations..clear()..addAll(ncr);
    await _save();
    return true;
  }catch(_){return false;}
 }
 void _validateProduct(Product x){if(x.name.trim().isEmpty||!x.purchasePrice.isFinite||x.purchasePrice<0||!x.salePrice.isFinite||x.salePrice<=0||!x.quantity.isFinite||x.quantity<0||!x.lowStockThreshold.isFinite||x.lowStockThreshold<0)throw Exception('Invalid product');}
 bool _day(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;
}
