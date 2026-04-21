using O2CService as service from './o2c-service';

// ─── Sales Orders List & Object Page ───────────────────────────────────────

annotate service.SalesOrders with @(
  UI.HeaderInfo: {
    TypeName      : 'Sales Order',
    TypeNamePlural: 'Sales Orders',
    Title         : { Value: orderNumber },
    Description   : { Value: status }
  },
  UI.LineItem: [
    { Value: orderNumber,   Label: 'Order #'   },
    { Value: customer.name, Label: 'Customer'  },
    { Value: orderDate,     Label: 'Order Date'},
    { Value: totalAmount,   Label: 'Total (₹)' },
    { Value: status,        Label: 'Status'    },
    { Value: currency,      Label: 'Currency'  }
  ],
  UI.FieldGroup #OrderDetails: {
    Label : 'Order Details',
    Data  : [
      { Value: orderNumber   },
      { Value: customer_ID,  Label: 'Customer' },
      { Value: orderDate     },
      { Value: requestedDate },
      { Value: status        },
      { Value: totalAmount   },
      { Value: currency      },
      { Value: notes         }
    ]
  },
  UI.Facets: [
    { $Type: 'UI.ReferenceFacet', Label: 'Order Details', Target: '@UI.FieldGroup#OrderDetails' },
    { $Type: 'UI.ReferenceFacet', Label: 'Items',         Target: 'items/@UI.LineItem'          },
    { $Type: 'UI.ReferenceFacet', Label: 'Delivery',      Target: 'delivery/@UI.FieldGroup#DeliveryInfo' },
    { $Type: 'UI.ReferenceFacet', Label: 'Invoice',       Target: 'invoice/@UI.FieldGroup#InvoiceInfo'   }
  ],
  UI.SelectionFields: [ status, customer_ID, orderDate ]
);

// ─── Order Items ─────────────────────────────────────────────────────────────

annotate service.SalesOrderItems with @(
  UI.LineItem: [
    { Value: product.name, Label: 'Product'     },
    { Value: quantity,     Label: 'Qty'         },
    { Value: unitPrice,    Label: 'Unit Price'  },
    { Value: totalPrice,   Label: 'Total Price' }
  ]
);

// ─── Deliveries ──────────────────────────────────────────────────────────────

annotate service.Deliveries with @(
  UI.FieldGroup #DeliveryInfo: {
    Label: 'Delivery Info',
    Data : [
      { Value: status          },
      { Value: trackingNumber  },
      { Value: deliveryDate    },
      { Value: shippingAddress }
    ]
  }
);

// ─── Invoices ────────────────────────────────────────────────────────────────

annotate service.Invoices with @(
  UI.FieldGroup #InvoiceInfo: {
    Label: 'Invoice Info',
    Data : [
      { Value: invoiceNumber },
      { Value: invoiceDate   },
      { Value: dueDate       },
      { Value: amount        },
      { Value: status        },
      { Value: paymentDate   }
    ]
  }
);

// ─── Customers List ───────────────────────────────────────────────────────────

annotate service.Customers with @(
  UI.HeaderInfo: {
    TypeName      : 'Customer',
    TypeNamePlural: 'Customers',
    Title         : { Value: name }
  },
  UI.LineItem: [
    { Value: name        },
    { Value: email       },
    { Value: phone       },
    { Value: creditLimit, Label: 'Credit Limit (₹)' }
  ]
);

// ─── Products List ────────────────────────────────────────────────────────────

annotate service.Products with @(
  UI.HeaderInfo: {
    TypeName      : 'Product',
    TypeNamePlural: 'Products',
    Title         : { Value: name }
  },
  UI.LineItem: [
    { Value: code,  Label: 'Code'      },
    { Value: name,  Label: 'Name'      },
    { Value: price, Label: 'Price (₹)' },
    { Value: stock, Label: 'In Stock'  },
    { Value: unit,  Label: 'Unit'      }
  ]
);
