# QA Project – E-Commerce Web Application Testing

> **A complete, production-grade QA portfolio project** demonstrating professional test planning, test case authoring, API testing, database validation, and defect management for a full-stack e-commerce web application.

---

## 📁 Project Structure

```
qa-ecommerce-project/
│
├── 📄 README.md                          ← You are here
│
├── docs/
│   └── Test_Plan.docx                    ← Full test plan document (Word)
│
├── test-cases/
│   └── Test_Cases_Master.xlsx            ← Master test workbook (Excel)
│       ├── 📋 Cover          — Index & project metadata
│       ├── 📝 Test Cases     — 35 functional test cases
│       ├── 🔥 Smoke Suite    — 10 smoke test cases
│       ├── 🔄 Regression     — 15 regression test cases
│       ├── 🐛 Bug Reports    — 5 Jira-format bug reports
│       └── 📊 Exec Summary   — Pass/fail metrics & sign-off
│
├── api-testing/
│   └── ECommerce_API_Test_Suite.postman_collection.json
│
├── db-testing/
│   └── Database_Test_Queries.sql
│
└── reports/
    └── (execution screenshots go here)
```

---

## 🎯 Project Overview

| Attribute       | Detail                                      |
|-----------------|---------------------------------------------|
| Application     | E-Commerce Web Application                  |
| Test Approach   | Manual + Automated API + DB Validation      |
| Browser         | Google Chrome (Latest Stable)               |
| API Tool        | Postman v10+                                |
| DB Tool         | MySQL Workbench 8.0                         |
| Bug Tracker     | Jira                                        |
| Documentation   | Microsoft Excel + Word                      |

---

## 🧪 Testing Types Covered

| Type                | Tool            | Coverage                                      |
|---------------------|-----------------|-----------------------------------------------|
| Functional Testing  | Chrome / Manual | 35 test cases across 9 modules                |
| Smoke Testing       | Manual          | 10 build-gate cases                           |
| Regression Testing  | Manual          | 15 post-fix verification cases                |
| API Testing         | Postman         | 4 APIs × 4–5 test scenarios each             |
| Database Testing    | MySQL / SQL     | Registration, orders, cart, security checks   |

---

## 📦 Modules Under Test

| #  | Module                   | Test Cases |
|----|--------------------------|------------|
| 1  | User Registration        | TC-001 to TC-005 |
| 2  | Login / Logout           | TC-006 to TC-010 |
| 3  | Product Search           | TC-011 to TC-014 |
| 4  | Product Details Page     | TC-015 to TC-017 |
| 5  | Add to Cart              | TC-018 to TC-021 |
| 6  | Cart Update              | TC-022 to TC-025 |
| 7  | Checkout Process         | TC-026 to TC-029 |
| 8  | Order Confirmation       | TC-030 to TC-032 |
| 9  | Basic Admin – View Orders| TC-033 to TC-035 |

---

## 🔥 Smoke Test Suite

10 build-verification cases that must pass before full test execution begins. Covers:
- Application launch
- Registration and Login
- Product Search and PDP
- Add to Cart and Cart page
- Checkout access
- Admin login

---

## 🔄 Regression Test Suite

15 targeted regression cases mapped to specific prior test cases. Triggered when:
- A bug fix is deployed
- A module or service is refactored
- Pre-release build is prepared

---

## 🐛 Bug Reports (Sample)

| Bug ID   | Title                                                    | Severity | Priority |
|----------|----------------------------------------------------------|----------|----------|
| BUG-001  | Cart total does not update after removing an item        | High     | P2       |
| BUG-002  | Password confirmation accepts mismatched passwords       | Critical | P1       |
| BUG-003  | Search returns 500 error with special characters         | Critical | P1       |
| BUG-004  | Checkout proceeds without required shipping fields       | High     | P2       |
| BUG-005  | Admin panel accessible by regular user via direct URL    | Critical | P1       |

---

## 🔌 Postman API Test Collection

**Import:** `api-testing/ECommerce_API_Test_Suite.postman_collection.json`

### Collection Structure

```
📁 🔐 AUTH – Login API
   ✅ POST Login – Valid Credentials         (extracts + stores token)
   ❌ POST Login – Invalid Password          (expects 401)
   ❌ POST Login – Missing Email Field       (expects 400)
   ❌ POST Login – SQL Injection Attempt     (security check)

📁 🛍️ PRODUCTS – Product List API
   ✅ GET Product List – Default Page        (pagination, schema)
   ✅ GET Product List – Search by Keyword   (relevancy check)
   ❌ GET Product List – Invalid Page Number (negative test)
   ✅ GET Single Product by ID              (full detail schema)
   ❌ GET Product – Non-Existent ID         (expects 404)

📁 🛒 CART – Add to Cart API
   ✅ POST Add Item to Cart                  (validates cart schema)
   ❌ POST Add to Cart – Invalid Product ID  (expects 404)
   ❌ POST Add to Cart – Zero Quantity       (expects 400)
   ❌ POST Add to Cart – Unauthenticated     (expects 401)
   ✅ GET Cart Contents                      (math validation)

📁 💳 CHECKOUT – Checkout API
   ✅ POST Checkout – Place Order (Success)  (full schema + order ID)
   ❌ POST Checkout – Declined Payment       (expects 402)
   ❌ POST Checkout – Missing Shipping       (expects 400)
   ❌ POST Checkout – Empty Cart             (expects 400/404)
```

### JavaScript Assertions Used
- ✅ Status code validation (`pm.response.to.have.status(200)`)
- ⏱️ Response time validation (`pm.expect(pm.response.responseTime).to.be.below(2000)`)
- 📐 JSON schema validation (`pm.response.to.have.jsonSchema(schema)`)
- 🔗 Dynamic variable chaining (token → cart ID → order ID)
- 🧮 Business logic math checks (cart total = sum of line items)

---

## 🗄️ Database Testing (MySQL)

**File:** `db-testing/Database_Test_Queries.sql`

### Query Sections

| Section | Purpose |
|---------|---------|
| Section 1 | User registration — record creation, password hashing, deduplication |
| Section 2 | Order validation — total math, order_items, shipping address, payment |
| Section 3 | Cart validation — item add/remove, quantity, total calculation, status |
| Section 4 | Product & inventory — stock decrement, OOS flag |
| Section 5 | Admin & security — role assignment, privilege escalation check |
| Section 6 | Data integrity summary — orphan orders, broken FK, overall stats |

All queries include inline `✅ PASS / ❌ FAIL` CASE logic for quick visual validation.

---

## 📊 Test Execution Summary (Sample Results)

| Module               | Total | Pass | Fail | Pass Rate |
|----------------------|-------|------|------|-----------|
| User Registration    | 5     | 4    | 1    | 80%       |
| Login / Logout       | 5     | 4    | 1    | 80%       |
| Product Search       | 4     | 4    | 0    | 100%      |
| Product Details      | 3     | 3    | 0    | 100%      |
| Add to Cart          | 4     | 3    | 1    | 75%       |
| Cart Update          | 4     | 4    | 0    | 100%      |
| Checkout Process     | 4     | 3    | 1    | 75%       |
| Order Confirmation   | 3     | 3    | 0    | 100%      |
| Admin – View Orders  | 3     | 2    | 1    | 67%       |
| **TOTAL**            | **35**|**30**| **5**| **86%**   |

---

## ✍️ How to Use This Project

### 1. Import Postman Collection
```
Postman → Import → Upload File → ECommerce_API_Test_Suite.postman_collection.json
```
Create an environment with variables: `base_url`, `auth_token`, `cart_id`, `product_id`

### 2. Run Database Queries
```sql
-- Open MySQL Workbench
-- Connect to test schema
-- Open Database_Test_Queries.sql
-- Execute per section after each test event
```

### 3. Open Test Case Workbook
- Open `Test_Cases_Master.xlsx` in Excel or Google Sheets
- Update **Actual Result** and **Status** columns as you execute
- Execution Summary sheet auto-calculates pass rates via Excel formulas

### 4. Review Test Plan
- Open `Test_Plan.docx` for the complete test strategy and scope

---

## 🛠️ Tools & Tech Stack

| Tool | Version | Purpose |
|------|---------|---------|
| Chrome | Latest | Test execution browser |
| Postman | v10+ | API test automation |
| MySQL Workbench | 8.0 | Database validation |
| Microsoft Excel | 365 | Test case management |
| Microsoft Word | 365 | Test plan document |
| Jira | Cloud | Bug tracking |
| Git / GitHub | Latest | Portfolio version control |

---

## 👤 Author

**Senior QA Engineer**  
QA Portfolio Project — E-Commerce Web Application  
Version 1.0 | 2025

---

> *This project is designed as a QA portfolio artifact demonstrating professional test engineering practices including test planning, case design, API automation, database validation, and defect management.*
