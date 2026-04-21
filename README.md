# Order-to-Cash (O2C) - SAP CAP Capstone Project

## Overview
A complete Order-to-Cash implementation using SAP Cloud Application Programming Model (CAP).
Covers the full O2C cycle: Sales Order → Confirm → Deliver → Invoice → Payment.

## Tech Stack
- SAP CAP (Node.js)
- OData V4
- SAP Fiori Elements (annotations-driven UI)
- SQLite (local) / SAP HANA (BTP production)

## O2C Flow
```
Customer Places Order → [NEW]
       ↓  confirmOrder()
   [CONFIRMED]
       ↓  createDelivery()
   [DELIVERED]
       ↓  createInvoice()
   [INVOICED]
       ↓  processPayment()
     [PAID]
```

## Local Setup

```bash
npm install
cds watch
```

Access at: http://localhost:4004

## OData Endpoints
- GET /odata/v4/o2c/Customers
- GET /odata/v4/o2c/Products
- GET /odata/v4/o2c/SalesOrders
- GET /odata/v4/o2c/SalesOrderItems
- GET /odata/v4/o2c/Deliveries
- GET /odata/v4/o2c/Invoices

## Actions (POST)
```
POST /odata/v4/o2c/confirmOrder     { "orderID": "<uuid>" }
POST /odata/v4/o2c/createDelivery   { "orderID": "<uuid>" }
POST /odata/v4/o2c/createInvoice    { "orderID": "<uuid>" }
POST /odata/v4/o2c/processPayment   { "invoiceID": "<uuid>" }
```

## BTP Deployment

```bash
# Build and deploy via MTA
mbt build
cf deploy mta_archives/o2c-cap_1.0.0.mtar
```

## Project Structure
```
o2c-cap/
├── db/
│   ├── schema.cds          # Data model
│   └── data/               # Sample CSV data
├── srv/
│   ├── o2c-service.cds     # Service definition
│   ├── o2c-service.js      # Business logic handlers
│   └── annotations.cds     # Fiori Elements UI annotations
├── mta.yaml                # BTP deployment descriptor
└── package.json
```
