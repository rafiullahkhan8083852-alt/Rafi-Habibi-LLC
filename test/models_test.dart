import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rh_commerce/models.dart';

void main() {
  late RhStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = RhStore();
    await store.load();
  });

  tearDown(() {
    store.dispose();
  });

  test('sale deducts stock and customer payment reduces remaining debt', () async {
    final product = Product(
      name: 'Test item',
      purchasePrice: 100,
      salePrice: 150,
      quantity: 10,
      lowStockThreshold: 2,
    );
    final customer = Customer(name: 'Test customer');
    await store.addProduct(product);
    await store.addCustomer(customer);

    final sale = Sale(
      productId: product.id,
      customerId: customer.id,
      quantity: 2,
      unitPrice: 150,
      costPrice: 100,
      paid: 100,
      date: DateTime.now(),
    );
    await store.addSale(sale);

    expect(store.product(product.id)!.quantity, 8);
    expect(store.customerDebt(customer.id), 200);

    await store.collectCustomerPayment(customer.id, 50);

    expect(store.customerDebt(customer.id), 150);
    expect(store.payments.length, 1);
  });

  test('failed sale update does not corrupt stock', () async {
    final product = Product(
      name: 'Test item',
      purchasePrice: 10,
      salePrice: 20,
      quantity: 5,
      lowStockThreshold: 1,
    );
    await store.addProduct(product);
    final sale = Sale(
      productId: product.id,
      customerId: null,
      quantity: 2,
      unitPrice: 20,
      costPrice: 10,
      paid: 40,
      date: DateTime.now(),
    );
    await store.addSale(sale);
    expect(store.product(product.id)!.quantity, 3);

    final invalid = Sale(
      id: sale.id,
      productId: product.id,
      customerId: null,
      quantity: 99,
      unitPrice: 20,
      costPrice: 10,
      paid: 0,
      date: sale.date,
    );

    await expectLater(store.updateSale(invalid), throwsException);
    expect(store.product(product.id)!.quantity, 3);
    expect(store.sales.single.quantity, 2);
  });

  test('credit sale requires a registered customer', () async {
    final product = Product(
      name: 'Test item',
      purchasePrice: 10,
      salePrice: 20,
      quantity: 5,
      lowStockThreshold: 1,
    );
    await store.addProduct(product);

    final sale = Sale(
      productId: product.id,
      customerId: null,
      quantity: 1,
      unitPrice: 20,
      costPrice: 10,
      paid: 0,
      date: DateTime.now(),
    );

    await expectLater(store.addSale(sale), throwsException);
    expect(store.product(product.id)!.quantity, 5);
    expect(store.sales, isEmpty);
  });

  test('sale return restores stock and reduces debt', () async {
    final product = Product(name:'Return item', purchasePrice:100, salePrice:150, quantity:5, lowStockThreshold:1);
    final customer = Customer(name:'Return customer');
    await store.addProduct(product); await store.addCustomer(customer);
    final sale = Sale(productId:product.id, customerId:customer.id, quantity:2, unitPrice:150, costPrice:100, paid:0, date:DateTime.now());
    await store.addSale(sale);
    expect(store.product(product.id)!.quantity, 3);
    expect(store.customerDebt(customer.id), 300);
    await store.addSaleReturn(SaleReturn(saleId:sale.id, quantity:1, refund:0, date:DateTime.now(), note:'Customer return'));
    expect(store.product(product.id)!.quantity, 4);
    expect(store.customerDebt(customer.id), 150);
    expect(store.saleProfit(sale), 50);
  });

  test('purchase deletion is blocked after sales or stock adjustments', () async {
    final product = Product(name:'Purchase item', purchasePrice:10, salePrice:20, quantity:0, lowStockThreshold:1);
    await store.addProduct(product);
    final purchase = Purchase(productId:product.id, quantity:5, unitCost:10, date:DateTime.now());
    await store.addPurchase(purchase);
    await store.addSale(Sale(productId:product.id, customerId:null, quantity:1, unitPrice:20, costPrice:10, paid:20, date:DateTime.now()));
    await expectLater(store.deletePurchase(purchase.id), throwsException);
    expect(store.purchases.length, 1);
  });

  test('invalid product and purchase values are rejected', () async {
    await expectLater(
      store.addProduct(Product(
        name: 'Invalid',
        purchasePrice: 10,
        salePrice: -1,
        quantity: 2,
        lowStockThreshold: 1,
      )),
      throwsException,
    );

    final product = Product(
      name: 'Valid item',
      purchasePrice: 10,
      salePrice: 20,
      quantity: 2,
      lowStockThreshold: 1,
    );
    await store.addProduct(product);

    await expectLater(
      store.addPurchase(Purchase(
        productId: product.id,
        quantity: 1,
        unitCost: 0,
        date: DateTime.now(),
      )),
      throwsException,
    );
    expect(store.product(product.id)!.quantity, 2);
  });

  test('cash reconciliation and audit history are recorded', () async {
    final product = Product(name:'Cash item', purchasePrice:10, salePrice:20, quantity:5, lowStockThreshold:1);
    await store.addProduct(product);
    await store.addSale(Sale(productId:product.id, customerId:null, quantity:1, unitPrice:20, costPrice:10, paid:20, date:DateTime.now()));
    await store.addExpense(Expense(category:'business:Shop', amount:5, note:'Test', date:DateTime.now()));
    await store.addCashReconciliation(CashReconciliation(date:DateTime.now(), openingCash:100, closingCash:115));
    expect(store.audit.isNotEmpty, isTrue);
    expect(store.cashReconciliations.single.closingCash, 115);
    expect(store.expectedCashFor(DateTime.now(), 100), 115);
  });

  test('stock adjustments and payment history survive backup restore', () async {
    final product = Product(
      name: 'Test item',
      purchasePrice: 10,
      salePrice: 20,
      quantity: 5,
      lowStockThreshold: 1,
    );
    final customer = Customer(name: 'Test customer');
    await store.addProduct(product);
    await store.addCustomer(customer);
    await store.addStockAdjustment(StockAdjustment(
      productId: product.id,
      quantityDelta: 3,
      reason: 'Count correction',
      date: DateTime.now(),
    ));
    await store.addSale(Sale(
      productId: product.id,
      customerId: customer.id,
      quantity: 1,
      unitPrice: 20,
      costPrice: 10,
      paid: 0,
      date: DateTime.now(),
    ));
    await store.collectCustomerPayment(customer.id, 5);

    final backup = store.backup();
    final restored = RhStore();
    await restored.load();
    expect(await restored.restore(backup), isTrue);
    expect(restored.product(product.id)!.quantity, 7);
    expect(restored.adjustments.length, 1);
    expect(restored.payments.length, 1);
    expect(restored.customerDebt(customer.id), 15);
    restored.dispose();
  });
}
