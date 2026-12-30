# SpendWise

SpendWise is a personal cash-flow and expense-tracking application built as a monorepo with a Flutter client (`spendwise/`) and a backend API service (`spendwise_app_backend/`). It helps users log income and expenses, inspect category breakdowns, review monthly reports, and manage account settings.

## Repository Structure

```text
D:\Projects/
├── spendwise/               # Flutter mobile/web client (Dart)
├── spendwise_app_backend/   # Backend API server and configuration
└── README.md                # Main repository documentation
```

## Key Features (from Current Screens)

* **Authentication & Validation:** Sign in and create account flows with email format validation and password visibility toggles[cite: 8, 9, 10].
* **Dashboard (Home):** Monthly balance summary, income vs. expense cards, category donut chart, and recent transactions[cite: 3, 4].
* **Transactions:** Search by note or category, filter by All / Income / Expense, and view grouped entries[cite: 5].
* **Add Transaction:** Toggle between Income and Expense, enter amounts, choose categories (e.g., Bills & Utilities, Education, Entertainment, Food & Dining, Health, Rent, Shopping, Transportation; Business, Freelancing, Investments, Salary), pick dates, and add optional notes[cite: 11, 12].
* **Reports:** Month switcher, income vs. expense comparison chart, and top spending categories[cite: 6].
* **Profile & Settings:** Profile summary, edit profile, currency preference (PKR), category management, password change, and log out[cite: 7].

## Local Setup

### 1. Backend (`spendwise_app_backend`)

```powershell
cd D:\Projects\spendwise_app_backend
copy .env.example .env
npm install
```

Fill in the required environment variables in `.env` (never commit `.env`), then start the server according to `package.json`.

### 2. Frontend (`spendwise`)

```powershell
cd D:\Projects\spendwise
flutter pub get
flutter run -d chrome
```

## Git Notes

* Keep secrets and build artifacts out of Git via `.gitignore` at the root and in `spendwise_app_backend/.gitignore`.
* After adding `README.md`, stage and commit from `D:\Projects` before pushing to `origin main`.