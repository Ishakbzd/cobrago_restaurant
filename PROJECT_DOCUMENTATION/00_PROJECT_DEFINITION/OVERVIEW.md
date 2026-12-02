# Restaurant app: overview

| Property | Value |
| --- | --- |
| ID | RST-OVERVIEW |
| Version | 0.1 |
| Date | November 27, 2026 |
| Status | DRAFT |

## 1. Product context

COBRAGO is a ride booking and food delivery platform for Iqaluit, Nunavut. Partner restaurants receive food orders from customers. The Restaurant app is a tablet app used on the restaurant's own wifi: one login per restaurant, one location. A restaurant answers each order request, prepares the order, and marks it ready; the dispatcher then assigns a driver.

This project is the Restaurant app only. It is a separate Flutter project: it shares no code, package or repository with the Customer or Driver apps.

## 2. What the restaurant can do

1. Sign in and out, and see its device sessions.
2. See and edit its profile; see its approval status; submit for approval; see its approval documents.
3. Set its weekly working hours (ordering is blocked outside them).
4. Manage menu items: create, edit, delete, price, availability and daily limit; manage option groups and options.
5. Receive new order requests with a loud, repeating alert; accept (within 10 minutes) or reject.
6. Move an accepted order to preparing, then ready; open an order's details; print its label; see order history.
7. Pause and resume accepting orders.
8. See weekly payout statements and their status.
9. See resolutions of complaints about its orders; report a customer.
10. Receive push notifications on the tablet (FCM registration).

## 3. What the restaurant cannot do

Approve, suspend or reactivate itself. Cancel an accepted order in the app. See ratings. Create coupons (admin in v1). Manage staff accounts or several locations. Assign drivers.

## 4. User stories covered

| Story | Summary | Feature |
| --- | --- | --- |
| R-1 | Sign up, log in and out, confirm email and phone, recover account, approval status | RST-F01, RST-F03 (sign-up, confirmation and recovery have no route: Q-003) |
| R-2 | Profile and working hours | RST-F02, RST-F04 |
| R-3 | Submit an approval request | RST-F03 |
| R-4 | Menu items with options and daily limits | RST-F05, RST-F06 |
| R-5 | Mark items out of stock in real time | RST-F05 |
| R-6 | New orders with a loud repeating alert | RST-F07 |
| R-7 | Accept or reject within 10 minutes; preparing; ready | RST-F07, RST-F08 |
| R-8 | Print label, pause orders, order history | RST-F08, RST-F09 |
| R-9 | Earnings, charts, best sellers | RST-F14 (BLOCKED: deferred by D-139) |
| R-10 | Bank information, weekly payout statements | RST-F10 (statements), bank information is out of scope (D-189) |
| R-11 | Complaint resolutions; report a customer | RST-F11, RST-F12 |
| R-12 | Create coupons | Out of scope: admin creates them in v1 |

Cross-cutting: push registration (RST-F13), the alert engine (`ALERTS.md`) and the small offline queue (`OFFLINE_AND_SYNC.md`).

## 5. Out of scope for v1 (inherited)

Multi-restaurant staff accounts and locations, bank account data, live maps, WebSockets, SMS, French or Inuktitut, scheduled orders.

## 6. Environment

The restaurant's own wifi. It can drop. A missed order request is costly (the customer waits, the hold is released at expiry), so connection state is always visible and the alert never goes silent without telling the restaurant.
