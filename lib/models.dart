import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _id()=>DateTime.now().microsecondsSinceEpoch.toString();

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
 final String id; final String productId; final String? customerId; final double quantity,unitPrice,costPrice,paid; final DateTime date;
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

class RhStore extends ChangeNotifier{
 static const _key='rh_commerce_data_v2';
 final products=<Product>[],customers=<Customer>[],sales=<Sale>[],purchases=<Purchase>[],expenses=<Expense>[]; bool ready=false;
 Future<void> load()async{final p=await SharedPreferences.getInstance(),raw=p.getString(_key);if(raw!=null&&raw.isNotEmpty){final r=Map<String,dynamic>.from(jsonDecode(raw));products..clear()..addAll(_list(r['products'],Product.fromJson));customers..clear()..addAll(_list(r['customers'],Customer.fromJson));sales..clear()..addAll(_list(r['sales'],Sale.fromJson));purchases..clear()..addAll(_list(r['purchases'],Purchase.fromJson));expenses..clear()..addAll(_list(r['expenses'],Expense.fromJson));}ready=true;notifyListeners();}
 List<T> _list<T>(dynamic v,T Function(Map<String,dynamic>) f)=>v is List?v.map((e)=>f(Map<String,dynamic>.from(e as Map))).toList():<T>[];
 Future<void> _save()async{final p=await SharedPreferences.getInstance();await p.setString(_key,jsonEncode({'version':2,'products':products.map((e)=>e.toJson()).toList(),'customers':customers.map((e)=>e.toJson()).toList(),'sales':sales.map((e)=>e.toJson()).toList(),'purchases':purchases.map((e)=>e.toJson()).toList(),'expenses':expenses.map((e)=>e.toJson()).toList()}));notifyListeners();}
 Product? product(String id){for(final x in products){if(x.id==id)return x;}return null;}
 Customer? customer(String? id){if(id==null)return null;for(final x in customers){if(x.id==id)return x;}return null;}
 double customerDebt(String id)=>sales.where((s)=>s.customerId==id).fold(0.0,(a,s)=>a+s.remaining);
 double get todaySales{final n=DateTime.now();return sales.where((s)=>_day(s.date,n)).fold(0.0,(a,s)=>a+s.total);}
 double get todayProfit{final n=DateTime.now();final p=sales.where((s)=>_day(s.date,n)).fold(0.0,(a,s)=>a+s.profit),e=expenses.where((x)=>_day(x.date,n)).fold(0.0,(a,x)=>a+x.amount);return p-e;}
 double get totalDebt=>customers.fold(0.0,(a,c)=>a+customerDebt(c.id));
 int get lowStockCount=>products.where((p)=>p.quantity<=p.lowStockThreshold).length;
 double get totalExpenses=>expenses.fold(0.0,(a,e)=>a+e.amount);
 Future<void> addProduct(Product x)async{products.add(x);await _save();}
 Future<void> updateProduct(Product x)async{final i=products.indexWhere((p)=>p.id==x.id);if(i>=0){products[i]=x;await _save();}}
 Future<void> deleteProduct(String id)async{if(sales.any((s)=>s.productId==id)||purchases.any((p)=>p.productId==id))return;products.removeWhere((p)=>p.id==id);await _save();}
 Future<void> addCustomer(Customer x)async{customers.add(x);await _save();}
 Future<void> updateCustomer(Customer x)async{final i=customers.indexWhere((c)=>c.id==x.id);if(i>=0){customers[i]=x;await _save();}}
 Future<void> deleteCustomer(String id)async{if(sales.any((s)=>s.customerId==id))return;customers.removeWhere((c)=>c.id==id);await _save();}
 Future<void> addSale(Sale x)async{final p=product(x.productId);if(p==null||x.quantity<=0||x.quantity>p.quantity||x.paid<0||x.paid>x.total)throw Exception('Invalid sale');p.quantity-=x.quantity;sales.add(x);await _save();}
 Future<void> updateSale(Sale x)async{final i=sales.indexWhere((s)=>s.id==x.id);if(i<0)return;final old=sales[i],op=product(old.productId),np=product(x.productId);if(op==null||np==null)return;op.quantity+=old.quantity;if(x.quantity>np.quantity)throw Exception('Insufficient stock');np.quantity-=x.quantity;sales[i]=x;await _save();}
 Future<void> deleteSale(String id)async{final i=sales.indexWhere((s)=>s.id==id);if(i<0)return;final s=sales[i];product(s.productId)?.quantity+=s.quantity;sales.removeAt(i);await _save();}
 Future<void> addPurchase(Purchase x)async{final p=product(x.productId);if(p==null||x.quantity<=0)return;p.quantity+=x.quantity;p.purchasePrice=x.unitCost;purchases.add(x);await _save();}
 Future<void> deletePurchase(String id)async{final i=purchases.indexWhere((p)=>p.id==id);if(i<0)return;final x=purchases[i];product(x.productId)?.quantity-=x.quantity;purchases.removeAt(i);await _save();}
 Future<void> addExpense(Expense x)async{expenses.add(x);await _save();}
 Future<void> deleteExpense(String id)async{expenses.removeWhere((e)=>e.id==id);await _save();}
 Future<void> clearTrialData()async{products.clear();customers.clear();sales.clear();purchases.clear();expenses.clear();await _save();}
 String backup()=>jsonEncode({'version':2,'products':products.map((e)=>e.toJson()).toList(),'customers':customers.map((e)=>e.toJson()).toList(),'sales':sales.map((e)=>e.toJson()).toList(),'purchases':purchases.map((e)=>e.toJson()).toList(),'expenses':expenses.map((e)=>e.toJson()).toList()});
 Future<bool> restore(String text)async{try{final r=Map<String,dynamic>.from(jsonDecode(text));products..clear()..addAll(_list(r['products'],Product.fromJson));customers..clear()..addAll(_list(r['customers'],Customer.fromJson));sales..clear()..addAll(_list(r['sales'],Sale.fromJson));purchases..clear()..addAll(_list(r['purchases'],Purchase.fromJson));expenses..clear()..addAll(_list(r['expenses'],Expense.fromJson));await _save();return true;}catch(_){return false;}}
 bool _day(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;
}
