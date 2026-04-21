using my.o2c as o2c from '../db/schema';

service O2CService @(path: '/odata/v4/o2c') {

  entity Customers    as projection on o2c.Customers;
  entity Products     as projection on o2c.Products;
  entity SalesOrders  as projection on o2c.SalesOrders;
  entity SalesOrderItems as projection on o2c.SalesOrderItems;
  entity Deliveries   as projection on o2c.Deliveries;
  entity Invoices     as projection on o2c.Invoices;

  // O2C lifecycle actions
  action confirmOrder(orderID: UUID)    returns SalesOrders;
  action createDelivery(orderID: UUID)  returns Deliveries;
  action createInvoice(orderID: UUID)   returns Invoices;
  action processPayment(invoiceID: UUID) returns Invoices;
}
