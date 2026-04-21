namespace my.o2c;

using { cuid, managed } from '@sap/cds/common';

entity Customers : cuid, managed {
  name        : String(100) @mandatory;
  email       : String(100);
  phone       : String(20);
  address     : String(300);
  creditLimit : Decimal(15, 2) default 50000;
  orders      : Association to many SalesOrders on orders.customer = $self;
}

entity Products : cuid, managed {
  code        : String(20)  @mandatory;
  name        : String(100) @mandatory;
  description : String(500);
  price       : Decimal(15, 2) @mandatory;
  stock       : Integer default 0;
  unit        : String(10) default 'EA';
}

type OrderStatus : String(20) enum {
  New       = 'NEW';
  Confirmed = 'CONFIRMED';
  Delivered = 'DELIVERED';
  Invoiced  = 'INVOICED';
  Paid      = 'PAID';
  Cancelled = 'CANCELLED';
}

entity SalesOrders : cuid, managed {
  orderNumber   : String(20);
  customer      : Association to Customers @mandatory;
  orderDate     : Date;
  requestedDate : Date;
  status        : OrderStatus default 'NEW';
  totalAmount   : Decimal(15, 2) default 0;
  currency      : String(3) default 'INR';
  notes         : String(500);
  items         : Composition of many SalesOrderItems on items.order = $self;
  delivery      : Association to one Deliveries on delivery.order = $self;
  invoice       : Association to one Invoices on invoice.order = $self;
}

entity SalesOrderItems : cuid {
  order      : Association to SalesOrders;
  product    : Association to Products @mandatory;
  quantity   : Integer @mandatory;
  unitPrice  : Decimal(15, 2);
  totalPrice : Decimal(15, 2);
}

entity Deliveries : cuid, managed {
  order          : Association to SalesOrders;
  deliveryDate   : Date;
  status         : String(20) default 'PENDING';
  trackingNumber : String(50);
  shippingAddress: String(300);
}

entity Invoices : cuid, managed {
  order         : Association to SalesOrders;
  invoiceNumber : String(20);
  invoiceDate   : Date;
  dueDate       : Date;
  amount        : Decimal(15, 2);
  currency      : String(3) default 'INR';
  status        : String(20) default 'PENDING';
  paymentDate   : Date;
}
