# Ved Motors OS: project story

## Context
Ved Motors is a multi-brand two- and three-wheeler showroom in Kalwa, Thane.

## Problem
Enquiries, stock, bookings, payments and delivery steps are linked. A change in one affects the others.

## Solution
A web application with Owner and Employee roles covering CRM, inventory, bookings, payments, quotations, delivery tracking and analytics.

## Architecture
React + TypeScript + Vite + Tailwind CSS front end. Supabase provides authentication and PostgreSQL. Row Level Security limits data by role; a database function completes a delivery and deducts stock once.

## Engineering challenges
- Rebuilding a missing base schema for a separate demo database from the queries in the code
- Keeping financial data visible to the owner only
- Requiring inspection, insurance, registration and approval before delivery

## Limits of the demo
- Synthetic data only
- No separate employee dashboard
- Staff invitations are not set up in the demo
