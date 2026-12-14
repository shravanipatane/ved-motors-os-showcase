# Ved Motors OS — Dealership Operations Management System

A digital operations management platform designed to streamline vehicle dealership workflows, bookings, inventory, employee management, and business reporting.

## Project Overview

Ved Motors OS is a dealership operations platform designed around the operational requirements of a multi-brand two-wheeler dealership.

The project focuses on simplifying day-to-day business operations through a centralized digital system.

This repository is a **public portfolio showcase** containing project documentation, architecture notes, and synthetic demonstration data. The production application source code and business database are maintained separately in a private repository.

## Key Features

- Vehicle booking management
- Vehicle inventory tracking
- Customer booking records
- Employee management
- Business and sales reporting
- Role-based access and authentication
- Responsive desktop and mobile experience
- Progressive Web App (PWA) support

## Technology Stack

| Technology | Purpose |
|---|---|
| React | Frontend application |
| TypeScript | Type-safe development |
| Vite | Development and build tooling |
| Tailwind CSS | User interface styling |
| Supabase | Backend services and database |
| PostgreSQL | Relational data storage |
| Git & GitHub | Version control |

## Project Architecture

The application follows a frontend-and-backend architecture:

1. React and TypeScript provide the user interface.
2. Supabase provides backend services and authentication.
3. PostgreSQL stores application data.
4. Role-based access controls help protect operational workflows.

See [Architecture Documentation](docs/architecture.md).

## Documentation

- [Features](docs/features.md)
- [Architecture](docs/architecture.md)
- [Technical Overview](docs/technical-overview.md)
- [Demo Dataset](data/README.md)
- [Demo Video](demo/demo-video-link.md)

## Synthetic Demo Dataset

This repository includes 300 fictional vehicle booking records for demonstration and portfolio purposes.

**Important:** All demo records are synthetic. They do not represent actual customers or production transactions and must never be uploaded to the production system.

Dataset: `data/fake-bookings.csv`

## Screenshots

Application screenshots will be added to the `screenshots/` directory after sanitization.

## Project Status

The production application is maintained privately. This repository provides a public overview of the project and its documentation.

## Author

**Shravani Patane**

- GitHub: [@shravanipatane](https://github.com/shravanipatane)

---

*Built as a practical software engineering project focused on real-world dealership operations.*
