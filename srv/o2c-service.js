const cds = require('@sap/cds');

module.exports = class O2CService extends cds.ApplicationService {

  async init() {

    const { SalesOrders, SalesOrderItems, Products, Deliveries, Invoices } = this.entities;

    // Auto-generate order number before insert
    this.before('CREATE', SalesOrders, async (req) => {
      const count = await SELECT.one`count(*) as total`.from(SalesOrders);
      const seq = (parseInt(count.total) + 1).toString().padStart(6, '0');
      req.data.orderNumber = `SO-${new Date().getFullYear()}-${seq}`;
      req.data.orderDate = req.data.orderDate || new Date().toISOString().split('T')[0];
    });

    // Auto-fill unit price from product and compute total on item create/update
    this.before(['CREATE', 'UPDATE'], SalesOrderItems, async (req) => {
      if (req.data.product_ID && !req.data.unitPrice) {
        const product = await SELECT.one(Products).where({ ID: req.data.product_ID });
        if (product) req.data.unitPrice = product.price;
      }
      if (req.data.quantity && req.data.unitPrice) {
        req.data.totalPrice = req.data.quantity * req.data.unitPrice;
      }
    });

    // Recalculate order total after any item change
    this.after(['CREATE', 'UPDATE', 'DELETE'], SalesOrderItems, async (_, req) => {
      const orderID = req.data?.order_ID || req.query?.where?.order_ID;
      if (!orderID) return;
      const items = await SELECT(SalesOrderItems).where({ order_ID: orderID });
      const total = items.reduce((sum, i) => sum + (i.totalPrice || 0), 0);
      await UPDATE(SalesOrders).set({ totalAmount: total }).where({ ID: orderID });
    });

    // confirmOrder action
    this.on('confirmOrder', async (req) => {
      const { orderID } = req.data;
      const order = await SELECT.one(SalesOrders).where({ ID: orderID });
      if (!order) return req.error(404, `Order ${orderID} not found`);
      if (order.status !== 'NEW') return req.error(400, `Order must be in NEW status to confirm`);

      const items = await SELECT(SalesOrderItems).where({ order_ID: orderID });
      if (items.length === 0) return req.error(400, 'Cannot confirm an order with no items');

      // Recalculate total
      const total = items.reduce((sum, i) => sum + (i.totalPrice || 0), 0);
      await UPDATE(SalesOrders)
        .set({ status: 'CONFIRMED', totalAmount: total })
        .where({ ID: orderID });

      return SELECT.one(SalesOrders).where({ ID: orderID });
    });

    // createDelivery action
    this.on('createDelivery', async (req) => {
      const { orderID } = req.data;
      const order = await SELECT.one(SalesOrders).where({ ID: orderID });
      if (!order) return req.error(404, `Order ${orderID} not found`);
      if (order.status !== 'CONFIRMED') return req.error(400, `Order must be CONFIRMED before delivery`);

      const existing = await SELECT.one(Deliveries).where({ order_ID: orderID });
      if (existing) return req.error(400, 'Delivery already exists for this order');

      const trackingNum = `TRK-${Date.now()}`;
      const today = new Date().toISOString().split('T')[0];
      const dueDate = new Date(Date.now() + 3 * 86400000).toISOString().split('T')[0];

      const delivery = {
        ID: cds.utils.uuid(),
        order_ID: orderID,
        deliveryDate: dueDate,
        status: 'SHIPPED',
        trackingNumber: trackingNum,
        shippingAddress: order.shippingAddress || 'Default Shipping Address'
      };

      await INSERT.into(Deliveries).entries(delivery);
      await UPDATE(SalesOrders).set({ status: 'DELIVERED' }).where({ ID: orderID });

      return SELECT.one(Deliveries).where({ ID: delivery.ID });
    });

    // createInvoice action
    this.on('createInvoice', async (req) => {
      const { orderID } = req.data;
      const order = await SELECT.one(SalesOrders).where({ ID: orderID });
      if (!order) return req.error(404, `Order ${orderID} not found`);
      if (order.status !== 'DELIVERED') return req.error(400, `Order must be DELIVERED before invoicing`);

      const existing = await SELECT.one(Invoices).where({ order_ID: orderID });
      if (existing) return req.error(400, 'Invoice already exists for this order');

      const count = await SELECT.one`count(*) as total`.from(Invoices);
      const seq = (parseInt(count.total) + 1).toString().padStart(6, '0');
      const today = new Date().toISOString().split('T')[0];
      const dueDate = new Date(Date.now() + 30 * 86400000).toISOString().split('T')[0];

      const invoice = {
        ID: cds.utils.uuid(),
        order_ID: orderID,
        invoiceNumber: `INV-${new Date().getFullYear()}-${seq}`,
        invoiceDate: today,
        dueDate: dueDate,
        amount: order.totalAmount,
        currency: order.currency || 'INR',
        status: 'SENT'
      };

      await INSERT.into(Invoices).entries(invoice);
      await UPDATE(SalesOrders).set({ status: 'INVOICED' }).where({ ID: orderID });

      return SELECT.one(Invoices).where({ ID: invoice.ID });
    });

    // processPayment action
    this.on('processPayment', async (req) => {
      const { invoiceID } = req.data;
      const invoice = await SELECT.one(Invoices).where({ ID: invoiceID });
      if (!invoice) return req.error(404, `Invoice ${invoiceID} not found`);
      if (invoice.status === 'PAID') return req.error(400, 'Invoice is already paid');

      const today = new Date().toISOString().split('T')[0];
      await UPDATE(Invoices).set({ status: 'PAID', paymentDate: today }).where({ ID: invoiceID });
      await UPDATE(SalesOrders).set({ status: 'PAID' }).where({ ID: invoice.order_ID });

      return SELECT.one(Invoices).where({ ID: invoiceID });
    });

    return super.init();
  }
};
