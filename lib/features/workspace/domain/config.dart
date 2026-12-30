// Use the SDK Material facade for cross-version Flutter compatibility.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

const appName = "StockWise";
const eyebrow = "INVENTORY CONTROL";
const tagline = "Know what is on hand.";
const description = "Stock tracking and reorder signals";
const accent = Color(0xFF2563BB);
const heroColor = Color(0xFF162C52);
const heroIcon = Icons.inventory_2_outlined;
const itemLabel = "SKU";
const pluralLabel = "Inventory";
const metricLabel = "Units on hand";
const actionLabel = "Adjust stock";
const actionHelp =
    "Enter a signed unit adjustment, e.g. -5 for outgoing stock or 10 for received stock.";
const actionType = "stock";
const valueLabel = "Units";
const statusDone = "In stock";
const statuses = ["Low stock", "In stock"];
const seedJson =
    r'''[{"id": "SKU-1001", "title": "USB-C Cable", "subtitle": "Rack A · Accessories", "status": "In stock", "value": 48, "detail": "Safety stock: 15 units. Scan or search by SKU."}, {"id": "SKU-1002", "title": "Wireless Mouse", "subtitle": "Rack B · Electronics", "status": "Low stock", "value": 7, "detail": "Safety stock: 15 units. Reorder recommended."}, {"id": "SKU-1003", "title": "Laptop Stand", "subtitle": "Rack C · Accessories", "status": "In stock", "value": 32, "detail": "Safety stock: 15 units. Stock level above threshold."}, {"id": "SKU-1004", "title": "Power Adapter", "subtitle": "Rack B · Electronics", "status": "Low stock", "value": 11, "detail": "Safety stock: 15 units. Reorder recommended."}]''';
