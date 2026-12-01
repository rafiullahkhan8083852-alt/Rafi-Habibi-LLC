import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Product {
  Product({required this.name, required this.purchasePrice, required this.salePrice, required this.quantity, required this.lowStockThreshold});
  String name; double purchasePrice; double salePrice; double quantity; double lowStockThreshold;
  Map<String,dynamic> toJson()=>{'name':name,'purchasePrice':purchasePrice,'salePrice':salePrice,'quantity':quantity,'lowStockThreshold':lowStockThreshold};
  factory Product.fromJson(Map<String,dynamic> j)=>Product(name:j['name'] as String,purchasePrice:(j['purchasePrice'] as num).toDouble(),salePrice:(j['salePrice'] as num).toDouble(),quantity:(j['quantity'] as num).toDouble(),lowStockThreshold:(j['lowStockThreshold'] as num).toDouble());
}
class Customer {
  Customer({required this.name, this.phone = ''});
  String name; String phone; double balance=0;
  Map<String,dynamic> toJson()=>{'name':name,'phone':phone,'balance':balance};
  factory Customer.fromJson(Map<String,dynamic> j)=>Customer(name:j['name'] as String,phone:(j['phone'] ?? '') as String)..balance=(j['balance'] as num?)?.toDouble()??0;
}
class Sale {
  Sale({required this.customer, required this.product, required this.quantity, required this.unitPrice, required this.paid, required this.date});
  final Customer? customer; final Product product; final double quantity; final double unitPrice; final double paid; final DateTime date;
  double get total=>quantity*unitPrice; double get remaining=>total-paid; double get profit=>quantity*(unitPrice-product.purchasePrice);
}
class Purchase {
  Purchase({required this.product,required this.quantity,required this.unitCost,required this.date});
  final Product product; final double quantity; final double unitCost; final DateTime date;
  double get total=>quantity*unitCost;
}
class Expense {
  Expense({required this.category,required this.amount,required this.note,required this.date});
  final String category; final double amount; final String note; final DateTime date;
}

class RhStore extends ChangeNotifier {
  static const _key='rh_commerce_data_v1';
  final products=<Product>[]; final customers=<Customer>[]; final sales=<Sale>[]; final purchases=<Purchase>[]; final expenses=<Expense>[];
  bool ready=false;
  double get todaySales{final n=DateTime.now();return sales.where((s)=>_day(s.date,n)).fold(0.0,(a,s)=>a+s.total);}
  double get todayProfit{final n=DateTime.now();return sales.where((s)=>_day(s.date,n)).fold(0.0,(a,s)=>a+s.profit);}
  double get totalDebt=>customers.fold(0.0,(a,c)=>a+c.balance);
  int get lowStockCount=>products.where((p)=>p.quantity<=p.lowStockThreshold).length;

  Future<void> load() async {
    final prefs=await SharedPreferences.getInstance();
    final raw=prefs.getString(_key);
    if(raw!=null && raw.isNotEmpty){
      final root=jsonDecode(raw) as Map<String,dynamic>;
      products..clear()..addAll((root['products'] as List<dynamic>? ?? []).map((e)=>Product.fromJson(Map<String,dynamic>.from(e))));
      customers..clear()..addAll((root['customers'] as List<dynamic>? ?? []).map((e)=>Customer.fromJson(Map<String,dynamic>.from(e))));
    }
    ready=true; notifyListeners();
  }
  Future<void> _save() async {
    final prefs=await SharedPreferences.getInstance();
    await prefs.setString(_key,jsonEncode({'products':products.map((e)=>e.toJson()).toList(),'customers':customers.map((e)=>e.toJson()).toList()}));
  }
  Future<void> addProduct(Product p) async {products.add(p);notifyListeners();await _save();}
  Future<void> addCustomer(Customer c) async {customers.add(c);notifyListeners();await _save();}
  Future<void> addSale(Sale s) async {s.product.quantity-=s.quantity;if(s.customer!=null)s.customer!.balance+=s.remaining;sales.add(s);notifyListeners();await _save();}
  Future<void> addPurchase(Purchase p) async {p.product.quantity+=p.quantity;purchases.add(p);notifyListeners();await _save();}
  Future<void> addExpense(Expense e) async {expenses.add(e);notifyListeners();await _save();}
  Future<void> deleteSale(int i) async {final s=sales[i];s.product.quantity+=s.quantity;if(s.customer!=null)s.customer!.balance-=s.remaining;sales.removeAt(i);notifyListeners();await _save();}
  Future<void> clearTrialData() async {products.clear();customers.clear();sales.clear();purchases.clear();expenses.clear();notifyListeners();await _save();}
  bool _day(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;
}
