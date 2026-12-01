import 'package:flutter/foundation.dart';

class Product {
  Product({required this.name, required this.purchasePrice, required this.salePrice, required this.quantity, required this.lowStockThreshold});
  String name;
  double purchasePrice;
  double salePrice;
  double quantity;
  double lowStockThreshold;
}
class Customer {
  Customer({required this.name, this.phone = ''});
  String name;
  String phone;
  double balance = 0;
}
class Sale {
  Sale({required this.customer, required this.product, required this.quantity, required this.unitPrice, required this.paid, required this.date});
  final Customer? customer;
  final Product product;
  final double quantity;
  final double unitPrice;
  final double paid;
  final DateTime date;
  double get total => quantity * unitPrice;
  double get remaining => total - paid;
  double get profit => quantity * (unitPrice - product.purchasePrice);
}
class Purchase {
  Purchase({required this.product, required this.quantity, required this.unitCost, required this.date});
  final Product product;
  final double quantity;
  final double unitCost;
  final DateTime date;
  double get total => quantity * unitCost;
}
class Expense {
  Expense({required this.category, required this.amount, required this.note, required this.date});
  final String category;
  final double amount;
  final String note;
  final DateTime date;
}
class RhStore extends ChangeNotifier {
  final products = <Product>[];
  final customers = <Customer>[];
  final sales = <Sale>[];
  final purchases = <Purchase>[];
  final expenses = <Expense>[];
  double get todaySales { final n=DateTime.now(); return sales.where((s)=>_day(s.date,n)).fold(0.0,(a,s)=>a+s.total); }
  double get todayProfit { final n=DateTime.now(); return sales.where((s)=>_day(s.date,n)).fold(0.0,(a,s)=>a+s.profit); }
  double get totalDebt => customers.fold(0.0,(a,c)=>a+c.balance);
  int get lowStockCount => products.where((p)=>p.quantity<=p.lowStockThreshold).length;
  void addProduct(Product p){products.add(p);notifyListeners();}
  void addCustomer(Customer c){customers.add(c);notifyListeners();}
  void addSale(Sale s){s.product.quantity-=s.quantity;if(s.customer!=null)s.customer!.balance+=s.remaining;sales.add(s);notifyListeners();}
  void addPurchase(Purchase p){p.product.quantity+=p.quantity;purchases.add(p);notifyListeners();}
  void addExpense(Expense e){expenses.add(e);notifyListeners();}
  void deleteSale(int i){final s=sales[i];s.product.quantity+=s.quantity;if(s.customer!=null)s.customer!.balance-=s.remaining;sales.removeAt(i);notifyListeners();}
  bool _day(DateTime a,DateTime b)=>a.year==b.year&&a.month==b.month&&a.day==b.day;
}
