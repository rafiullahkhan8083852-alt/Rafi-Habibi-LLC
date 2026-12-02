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
class StockAdjustment{
 StockAdjustment({String? id,required this.productId,required this.quantityDelta,required this.reason,required this.date}):id=id??_id();
 final String id,productId,reason; final double quantityDelta; final DateTime date;
 Map<String,dynamic> toJson()=>{'id':id,'productId':productId,'quantityDelta':quantityDelta,'reason':reason,'date':date.toIso8601String()};
 factory StockAdjustment.fromJson(Map<String,dynamic> j)=>StockAdjustment(id:j['id']?.toString(),productId:(j['productId']??'').toString(),quantityDelta:(j['quantityDelta'] as num? ??0).toDouble(),reason:(j['reason']??'').toString(),date:DateTime.tryParse(j['date']?.toString()??'')??DateTime.now());
}
class RhStore extends ChangeNotifier{
 static const _key='rh_commerce_data_v3';
 static const _legacyKey='rh_commerce_data_v2';
 final products=<Product>[],customers=<Customer>[],sales=<Sale>[],purchases=<Purchase>[],expenses=<Expense>[]; final payments=<DebtPayment>[],adjustments=<StockAdjustment>[],returns=<SaleReturn>[]; bool ready=false;
 Future<void> load()async{final p=await SharedPreferences.getInstance(),raw=p.getString(_key)??p.getString(_legacyKey);if(raw!=null&&raw.isNotEmpty){final r=Map<String,dynamic>.from(jsonDecode(raw));products..clear()..addAll(_list(r['products'],Product.fromJson));customers..clear()..addAll(_list(r['customers'],Customer.fromJson));sales..clear()..addAll(_list(r['sales'],Sale.fromJson));purchases..clear()..addAll(_list(r['purchases'],Purchase.fromJson));expenses..clear()..addAll(_list(r['expenses'],Expense.fromJson));payments..clear()..addAll(_list(r['payments'],DebtPayment.fromJson));adjustments..clear()..addAll(_list(r['adjustments'],StockAdjustment.fromJson));returns..clear()..addAll(_list(r['returns'],SaleReturn.fromJson));}ready=true;notifyListeners();}
 List<T> _list<T>(dynamic v,T Function(Map<String,dynamic>) f)=>v is List?v.map((e)=>f(Map<String,dynamic>.from(e as Map))).toList():<T>[];
 Future<void> _save()async{final p=await SharedPreferences.getInstance();await p.setString(_key,jsonEncode({'version':3,'products':products.map((e)=>e.toJson()).toList(),'customers':customers.map((e)=>e.toJson()).toList(),'sales':sales.map((e)=>e.toJson()).toList(),'purchases':purchases.map((e)=>e.toJson()).toList(),'expenses':expenses.map((e)=>e.toJson()).toList(),'payments':payments.map((e)=>e.toJson()).toList(),'adjustments':adjustments.map((e)=>e.toJson()).toList(),'returns':returns.map((e)=>e.toJson()).toList()}));notifyListeners();}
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
 Future<void> addProduct(Product x)async{_validateProduct(x);if(products.any((p)=>p.id==x.id))throw Exception('Duplicate product');products.add(x);await _save();}
 Future<void> updateProduct(Product x)async{_validateProduct(x);final i=products.indexWhere((p)=>p.id==x.id);if(i>=0){products[i]=x;await _save();}}
 Future<void> deleteProduct(String id)async{if(sales.any((s)=>s.productId==id)||purchases.any((p)=>p.productId==id))return;products.removeWhere((p)=>p.id==id);await _save();}
 Future<void> addCustomer(Customer x)async{customers.add(x);await _save();}
 Future<void> updateCustomer(Customer x)async{final i=customers.indexWhere((c)=>c.id==x.id);if(i>=0){customers[i]=x;await _save();}}
 Future<void> deleteCustomer(String id)async{if(sales.any((s)=>s.customerId==id))return;customers.removeWhere((c)=>c.id==id);await _save();}
 Future<void> addSale(Sale x)async{final p=product(x.productId);if(p==null||!x.quantity.isFinite||x.quantity<=0||x.quantity>p.quantity||!x.unitPrice.isFinite||x.unitPrice<=0||!x.costPrice.isFinite||x.costPrice<0||!x.paid.isFinite||x.paid<0||x.paid>x.total+0.000001||(x.remaining>0&&x.customerId==null)||(x.customerId!=null&&customer(x.customerId)==null))throw Exception('Invalid sale');p.quantity-=x.quantity;sales.add(x);await _save();}
 Future<void> updateSale(Sale x)async{final i=sales.indexWhere((s)=>s.id==x.id);if(i<0)return;final old=sales[i],op=product(old.productId),np=product(x.productId);if(op==null||np==null)throw Exception('Product not found');final available=np.quantity+(op.id==np.id?old.quantity:0);if(!x.quantity.isFinite||x.quantity<=0||x.quantity>available||!x.unitPrice.isFinite||x.unitPrice<=0||!x.costPrice.isFinite||x.costPrice<0||!x.paid.isFinite||x.paid<0||x.paid>x.total+0.000001||(x.remaining>0&&x.customerId==null)||(x.customerId!=null&&customer(x.customerId)==null))throw Exception('Invalid sale or insufficient stock');if(op.id==np.id){np.quantity=available-x.quantity;}else{op.quantity+=old.quantity;np.quantity-=x.quantity;}sales[i]=x;await _save();}
 Future<void> deleteSale(String id)async{final i=sales.indexWhere((s)=>s.id==id);if(i<0)return;final s=sales[i];product(s.productId)?.quantity+=s.quantity;sales.removeAt(i);await _save();}
 Future<void> addPurchase(Purchase x)async{final p=product(x.productId);if(p==null||!x.quantity.isFinite||x.quantity<=0||!x.unitCost.isFinite||x.unitCost<=0)throw Exception('Invalid purchase');p.quantity+=x.quantity;p.purchasePrice=x.unitCost;purchases.add(x);await _save();}
 Future<void> deletePurchase(String id)async{final i=purchases.indexWhere((p)=>p.id==id);if(i<0)return;final x=purchases[i],p=product(x.productId);if(p==null)throw Exception('Product not found');if(sales.any((s)=>s.productId==x.productId)||adjustments.any((a)=>a.productId==x.productId))throw Exception('Cannot remove purchase after sales or stock adjustments exist');if(p.quantity<x.quantity)throw Exception('Cannot remove purchase: insufficient stock');p.quantity-=x.quantity;purchases.removeAt(i);await _save();}
 Future<void> addSaleReturn(SaleReturn x)async{
  final s=sales.cast<Sale?>().firstWhere((v)=>v?.id==x.saleId,orElse:()=>null);
  if(s==null||!x.quantity.isFinite||x.quantity<=0||!x.refund.isFinite||x.refund<0)throw Exception('Invalid return');
  final remainingQty=s.quantity-saleReturnedQty(s.id);
  if(x.quantity>remainingQty+0.000001)throw Exception('Return quantity exceeds sale');
  final maxRefund=s.paid-saleRefunded(s.id);
  if(x.refund>maxRefund+0.000001)throw Exception('Refund exceeds paid amount');
  final p=product(s.productId);if(p==null)throw Exception('Product not found');
  p.quantity+=x.quantity;returns.add(x);await _save();
}
Future<void> collectCustomerPayment(String customerId,double amount,{String note=''})async{if(amount<=0||customer(customerId)==null)throw Exception('Invalid payment');final due=sales.where((s)=>s.customerId==customerId&&s.remaining>0).toList()..sort((a,b)=>a.date.compareTo(b.date));final total=due.fold(0.0,(a,s)=>a+s.remaining);if(amount>total+0.000001)throw Exception('Payment exceeds outstanding debt');var left=amount;for(final sale in due){if(left<=0)break;final part=left<sale.remaining?left:sale.remaining;sale.paid+=part;left-=part;}payments.add(DebtPayment(customerId:customerId,amount:amount,date:DateTime.now(),note:note));await _save();}
 Future<void> addStockAdjustment(StockAdjustment x)async{final p=product(x.productId);if(p==null||x.quantityDelta==0||p.quantity+x.quantityDelta<0)throw Exception('Invalid stock adjustment');p.quantity+=x.quantityDelta;adjustments.add(x);await _save();}
 Future<void> addExpense(Expense x)async{if(!x.amount.isFinite||x.amount<=0)throw Exception('Invalid expense');expenses.add(x);await _save();}
 Future<void> deleteExpense(String id)async{expenses.removeWhere((e)=>e.id==id);await _save();}
 Future<void> clearTrialData()async{products.clear();customers.clear();sales.clear();purchases.clear();expenses.clear();payments.clear();adjustments.clear();await _save();}
 String backup()=>jsonEncode({'version':3,'products':products.map((e)=>e.toJson()).toList(),'customers':customers.map((e)=>e.toJson()).toList(),'sales':sales.map((e)=>e.toJson()).toList(),'purchases':purchases.map((e)=>e.toJson()).toList(),'expenses':expenses.map((e)=>e.toJson()).toList(),'payments':payments.map((e)=>e.toJson()).toList(),'adjustments':adjustments.map((e)=>e.toJson()).toList(),'returns':returns.map((e)=>e.toJson()).toList()});
 Future<bool> restore(String text)async{try{final r=Map<String,dynamic>.from(jsonDecode(text));if(r['version'] is num && (r['version'] as num).toInt()>3)return false;final np=_list(r['products'],Product.fromJson),nc=_list(r['customers'],Customer.fromJson),ns=_list(r['sales'],Sale.fromJson),npu=_list(r['purchases'],Purchase.fromJson),ne=_list(r['expenses'],Expense.fromJson),npm=_list(r['payments'],DebtPayment.fromJson),na=_list(r['adjustments'],StockAdjustment.fromJson),nr=_list(r['returns'],SaleReturn.fromJson);if(np.any((x)=>x.id.isEmpty||x.name.trim().isEmpty||x.quantity<0)||ns.any((x)=>x.quantity<=0||x.paid<0||x.paid>x.total)||npm.any((x)=>x.amount<=0)||na.any((x)=>x.quantityDelta==0)||nr.any((x)=>x.quantity<=0||x.refund<0||!ns.any((s)=>s.id==x.saleId)))return false;products..clear()..addAll(np);customers..clear()..addAll(nc);sales..clear()..addAll(ns);purchases..clear()..addAll(npu);expenses..clear()..addAll(ne);payments..clear()..addAll(npm);adjustments..clear()..addAll(na);returns..clear()..addAll(nr);await _save();return true;}catch(_){return false;}}
 void _validateProduct(Product x){if(x.name.trim().isEmpty||!x.purchasePrice.isFinite||x.purchasePrice<0||!x.salePrice.isFinite||x.salePrice<=0||!x.quantity.isFinite||x.quantity<0||!x.lowStockThreshold.isFinite||x.lowStockThreshold<0)throw Exception('Invalid product');}
 bool _day(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;
}
