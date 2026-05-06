# DreamSaver Final Year Project Proposal (Version 2.0)
## AI-Powered Personal Finance Platform (Mobile + Web + ML + Explainable Chatbot)

Prepared: April 17, 2026  
Supervisor Proposal Confirmation Target: Before April 26, 2026

---

## 1. Executive Summary

DreamSaver is proposed as a production-style financial intelligence platform that combines:

1. Android Mobile App for fast daily tracking
2. Web Dashboard for advanced analysis and management
3. Machine Learning Engine for prediction and anomaly detection
4. Hybrid Data Architecture (Firestore + PostgreSQL)
5. Unique AI Copilot chatbot with evidence-based responses, not a generic chatbot

This version improves the original scope with stronger innovation, technical depth, and complete architecture diagrams for supervisor review.

---

## 2. Problem Statement

Users track expenses manually but struggle to:

1. Understand why they overspend
2. Predict future cash-flow risk
3. Receive actionable and personalized recommendations
4. Trust AI outputs due to black-box answers

Current market solutions mostly provide static charts without explainability.

---

## 3. Proposed Solution

Develop a cross-platform financial decision-support system that provides:

1. Real-time transaction capture and synchronization
2. ML-driven forecasting, categorization, and anomaly detection
3. A unique Explainable Financial Copilot chatbot that cites user data and model evidence
4. Risk scoring and scenario simulation for better financial planning

---

## 4. Core Innovation: Unique Chatbot (Not a Normal Chatbot)

### 4.1 Chatbot Name

DreamSaver Copilot (Explainable Financial Agent)

### 4.2 Why It Is Unique

Unlike a normal Q and A chatbot, this chatbot is designed as an explainable decision assistant:

1. Evidence-grounded answers only
2. Each answer includes source trace (transaction set, period, model output id)
3. Goal-aware planning (advice changes based on user savings goals)
4. What-if simulation (user can test scenarios)
5. Adaptive behavior coaching style (strict, balanced, motivational)

### 4.3 Example Unique Use Cases

1. Explain spending spike:
   Query: Why did I overspend this month?
   Response: Top 3 categories, variance percentage, merchant clusters, confidence score.

2. Scenario simulation:
   Query: If I reduce food spending by 20 percent for 6 weeks, when can I reach my laptop goal?
   Response: Date projection with assumptions and sensitivity range.

3. Risk intervention:
   Query: What are the earliest signs that I will miss my rent target next month?
   Response: Risk factors, threshold levels, preventive action list.

### 4.4 Chatbot Technical Design

1. Retrieval-Augmented Generation style pipeline using structured personal data
2. Prompt guardrails to prevent hallucinated financial claims
3. Rule layer to block unsupported advice
4. Explanation composer that outputs:
   - insight
   - evidence
   - confidence
   - recommended next action

---

## 5. Project Objectives

1. Build a full-stack system supporting mobile and web clients
2. Integrate ML services for prediction and risk intelligence
3. Implement explainable AI chatbot for personalized support
4. Ensure secure, scalable, and testable architecture
5. Deliver measurable outcomes in usability and prediction quality

---

## 6. Functional Scope

### 6.1 Must Have (MVP)

1. Secure authentication (mobile + web)
2. Expense, income, bill, goal management
3. Real-time sync with offline-first mobile support
4. ML models:
   - auto-categorization
   - spending forecast
   - anomaly detection
5. DreamSaver Copilot chatbot with explainability output
6. Budget alerts and monthly summary reports

### 6.2 Enhanced Features (Target)

1. Receipt OCR ingestion
2. Behavioral risk score timeline
3. Financial health scorecard
4. PDF and CSV export
5. Weekly coaching digest notification

### 6.3 Out of Scope

1. Live banking payment execution
2. Investment trading automation
3. Tax filing automation

---

## 7. Non-Functional Requirements

1. Availability: 99 percent target for backend services
2. API latency: P95 below 400 ms for standard reads
3. Security:
   - role-based access
   - encrypted transport
   - least-privilege service accounts
4. Privacy:
   - user-isolated data access
   - masking for sensitive logs
5. Reliability:
   - retry queue for sync events
   - graceful offline behavior on mobile

---

## 8. Technology Stack

| Layer | Technology | Rationale |
|---|---|---|
| Mobile | Android (Java/Kotlin) | Existing codebase reuse, native performance |
| Web | React.js + TailwindCSS | Fast UI delivery and dashboard flexibility |
| Backend API | FastAPI (Python) | Easier ML integration and high performance |
| ML | Scikit-learn, Prophet, Pandas | Practical and proven for tabular/time series data |
| Operational DB | Firestore | Realtime sync and mobile offline suitability |
| Analytical DB | PostgreSQL | Reliable SQL analytics and model feature engineering |
| Messaging/Jobs | WorkManager + Cloud Functions | resilient background processing |
| Infra | Docker + Cloud platform | portable deployment and CI/CD support |

---

## 9. Database Strategy (Final Recommendation)

### Hybrid Architecture

1. Firestore for operational workloads (app-facing, realtime)
2. PostgreSQL for analytical workloads (reporting, feature engineering, ML)
3. ETL/CDC bridge for synchronized analytical snapshots

### Why Not Fully NoSQL

Complex financial analytics and explainability evidence queries are more maintainable in SQL.

### Why Not Fully SQL for This Timeline

A complete migration from existing Firestore mobile flows increases delivery risk before final-year deadlines.

---

## 10. Machine Learning Plan

### 10.1 Model A: Smart Categorization

1. Input: transaction description, merchant tokens, amount range
2. Method: TF-IDF + Logistic Regression
3. Output: predicted category + confidence

### 10.2 Model B: Spending Forecast

1. Input: 6 to 12 months time series
2. Method: Prophet or ARIMA baseline comparison
3. Output: projected month-end balance + risk class

### 10.3 Model C: Anomaly Detection

1. Input: amount, time, merchant, category pattern
2. Method: Isolation Forest
3. Output: anomaly score and alert priority

### 10.4 Model Governance

1. Monthly retraining schedule
2. Drift checks on prediction distribution
3. Model registry with version tags

---

## 11. Explainable Chatbot Architecture

### 11.1 Response Contract

Each chatbot response returns:

1. Answer text
2. Evidence items (top records or aggregates)
3. Confidence score
4. Assumptions
5. Recommended actions

### 11.2 Guardrails

1. No unsupported financial claim output
2. Explicit uncertainty statements
3. Safety policy for high-risk advice

### 11.3 Sample Response Template

- Insight: You are likely to miss your savings target by approximately 12 percent.
- Evidence: Food category variance +23 percent compared to 3-month average.
- Confidence: 0.86
- Action: Cap food spending to a weekly maximum and enable Friday warning alert.

---

## 12. API Modules

1. auth
2. transactions
3. budgets
4. goals
5. reports
6. ml
7. copilot-chat

Example endpoints:

- POST /api/copilot/query
- GET /api/ml/forecast
- GET /api/reports/monthly-summary
- POST /api/transactions

---

## 13. Diagrams (Supervisor Package)

### 13.1 System Context Diagram

```mermaid
flowchart LR
    U[End User] --> M[Android App]
    U --> W[Web Dashboard]
    M --> API[Backend API]
    W --> API
    API --> FS[Firestore]
    API --> PG[PostgreSQL]
    API --> ML[ML Service]
    API --> BOT[Copilot Chat Service]
    ML --> PG
    BOT --> PG
    BOT --> FS
```

### 13.2 Use Case Diagram

```mermaid
flowchart TB
    actor1((User))
    actor2((Admin))

    subgraph DS[DreamSaver Platform]
      UC1[Manage Expenses]
      UC2[Set Budgets and Goals]
      UC3[View Reports]
      UC4[Receive Alerts]
      UC5[Ask Copilot]
      UC6[Run Forecast]
      UC7[Detect Anomalies]
      UC8[Manage Model Versions]
    end

    actor1 --> UC1
    actor1 --> UC2
    actor1 --> UC3
    actor1 --> UC4
    actor1 --> UC5
    UC5 --> UC6
    UC5 --> UC7
    actor2 --> UC8
```

### 13.3 Container Architecture Diagram

```mermaid
flowchart TB
    subgraph Client
      A[Android App]
      B[React Web App]
    end

    subgraph Server
      C[API Gateway / FastAPI]
      D[Copilot Service]
      E[ML Inference Service]
      F[ETL Sync Worker]
    end

    subgraph Data
      G[(Firestore)]
      H[(PostgreSQL)]
      I[(Model Store)]
    end

    A --> C
    B --> C
    C --> D
    C --> E
    C --> G
    C --> H
    F --> G
    F --> H
    E --> H
    E --> I
    D --> H
    D --> G
```

### 13.4 Data Flow Diagram Level 0

```mermaid
flowchart LR
    U[User] --> P0[DreamSaver Platform]
    P0 --> R1[(Firestore)]
    P0 --> R2[(PostgreSQL)]
    P0 --> R3[(Model Outputs)]
    P0 --> U
```

### 13.5 Data Flow Diagram Level 1

```mermaid
flowchart TB
    U[User]
    P1[1. Transaction Management]
    P2[2. Analytics and Reporting]
    P3[3. ML Processing]
    P4[4. Copilot Intelligence]
    D1[(Firestore)]
    D2[(PostgreSQL)]
    D3[(Model Registry)]

    U --> P1
    P1 --> D1
    D1 --> P2
    P2 --> U
    D1 --> P3
    D2 --> P3
    P3 --> D3
    P3 --> D2
    U --> P4
    P4 --> D2
    P4 --> D1
    P4 --> U
```

### 13.6 ER Diagram (Logical)

```mermaid
erDiagram
    USER ||--o{ ACCOUNT : owns
    USER ||--o{ GOAL : sets
    USER ||--o{ BUDGET : defines
    ACCOUNT ||--o{ TRANSACTION : contains
    CATEGORY ||--o{ TRANSACTION : labels
    USER ||--o{ CHAT_SESSION : starts
    CHAT_SESSION ||--o{ CHAT_MESSAGE : includes
    USER ||--o{ ML_PREDICTION : receives
    USER ||--o{ ANOMALY_ALERT : receives

    USER {
      string user_id PK
      string email
      datetime created_at
    }
    ACCOUNT {
      string account_id PK
      string user_id FK
      string name
      float balance
    }
    TRANSACTION {
      string tx_id PK
      string account_id FK
      string category_id FK
      float amount
      string type
      datetime tx_time
    }
    CATEGORY {
      string category_id PK
      string name
    }
    GOAL {
      string goal_id PK
      string user_id FK
      float target_amount
      date target_date
    }
    BUDGET {
      string budget_id PK
      string user_id FK
      string category_id
      float monthly_limit
    }
    CHAT_SESSION {
      string session_id PK
      string user_id FK
      datetime started_at
    }
    CHAT_MESSAGE {
      string message_id PK
      string session_id FK
      string role
      string content
      float confidence
    }
    ML_PREDICTION {
      string prediction_id PK
      string user_id FK
      string model_name
      float score
      datetime generated_at
    }
    ANOMALY_ALERT {
      string alert_id PK
      string user_id FK
      string severity
      string reason
      datetime created_at
    }
```

### 13.7 Sequence Diagram: Copilot Query

```mermaid
sequenceDiagram
    participant U as User
    participant C as Client App
    participant API as Backend API
    participant CP as Copilot Service
    participant DB as PostgreSQL
    participant ML as ML Service

    U->>C: Ask financial question
    C->>API: POST /copilot/query
    API->>CP: Forward query + user context
    CP->>DB: Fetch aggregates and patterns
    CP->>ML: Request prediction/explanation
    ML-->>CP: Forecast + confidence + factors
    CP-->>API: Structured response with evidence
    API-->>C: JSON response
    C-->>U: Answer + charts + actions
```

### 13.8 Deployment Diagram

```mermaid
flowchart TB
    subgraph Cloud
      LB[HTTPS Load Balancer]
      API[FastAPI Service Container]
      COP[Copilot Container]
      MLS[ML Inference Container]
      ETL[ETL Worker Container]
      FS[(Firestore)]
      PG[(Managed PostgreSQL)]
      OBJ[(Object Storage)]
      MON[Monitoring and Logs]
    end

    LB --> API
    API --> COP
    API --> MLS
    API --> FS
    API --> PG
    ETL --> FS
    ETL --> PG
    MLS --> OBJ
    API --> MON
    COP --> MON
    MLS --> MON
```

### 13.9 Timeline Diagram (Gantt)

```mermaid
gantt
    title DreamSaver Final Year Roadmap
    dateFormat  YYYY-MM-DD
    section Proposal
    Supervisor Review           :done, p1, 2026-04-17, 2026-04-26
    section Foundation
    Backend Core                :p2, 2026-05-01, 21d
    Data Pipeline               :p3, 2026-05-10, 18d
    section Intelligence
    ML Models v1                :p4, 2026-06-01, 24d
    Copilot v1                  :p5, 2026-06-15, 20d
    section Product
    Web Dashboard               :p6, 2026-07-05, 24d
    Mobile Enhancements         :p7, 2026-07-10, 20d
    section Hardening
    Testing and Security        :p8, 2026-08-10, 21d
    Deployment and Demo         :p9, 2026-09-01, 14d
```

---

## 14. Milestones and Deliverables

### Milestone 1: Approved Design

1. Final proposal approved
2. All diagrams accepted by supervisor
3. Scope freeze and role assignment complete

### Milestone 2: Platform Foundation

1. API auth and CRUD complete
2. Firestore to PostgreSQL pipeline complete
3. CI/CD baseline complete

### Milestone 3: Intelligence Layer

1. Three ML models integrated
2. Copilot chatbot with explainability complete
3. Alerting engine complete

### Milestone 4: Product Completion

1. Web and mobile full flow complete
2. End-to-end testing complete
3. Final demo and report prepared

---

## 15. Validation and Evaluation Plan

### 15.1 ML Evaluation

1. Categorization:
   - Accuracy
   - F1 score
2. Forecasting:
   - MAE
   - MAPE
3. Anomaly detection:
   - Precision at top-k alerts

### 15.2 Chatbot Evaluation

1. Evidence correctness rate
2. Hallucination rate
3. User action adoption after recommendation
4. Satisfaction score from user testing

### 15.3 System Evaluation

1. API response time
2. Sync reliability
3. Crash-free sessions

---

## 16. Security, Ethics, and Privacy

1. Principle of minimum data collection
2. Transparent AI explanations for user trust
3. No high-risk legal financial advice claims
4. Consent for data usage in model training
5. Data retention and deletion controls

---

## 17. Risk Register and Mitigation

| Risk | Impact | Probability | Mitigation |
|---|---|---|---|
| Scope too large | High | Medium | strict MVP boundary and feature freeze |
| ML performance below expectation | Medium | Medium | baseline models + iterative tuning |
| Data sync inconsistency | High | Low | idempotent ETL and reconciliation jobs |
| Chatbot hallucination | High | Medium | evidence-only response contract |
| Team skill gap | Medium | Medium | role pairing and weekly technical reviews |

---

## 18. Team Role Plan

1. Backend and Data Engineer
2. ML and Copilot Engineer
3. Web Frontend Engineer
4. Mobile and QA Engineer

Each role has a backup owner to reduce dependency risk.

---

## 19. Supervisor Confirmation Checklist

Please review and confirm:

1. Overall scope and feasibility
2. Hybrid database approach
3. ML model set and evaluation metrics
4. Unique chatbot design and boundaries
5. Diagram completeness and correctness
6. Milestone timeline and deliverables

---

## 20. Conclusion

DreamSaver Version 2.0 is a complete final-year level project proposal with:

1. strong technical depth
2. practical innovation
3. explainable AI chatbot differentiation
4. complete architecture and process diagrams
5. realistic roadmap to implementation

This proposal is designed to secure supervisor confirmation and guide execution with low ambiguity.

---

## Appendix A: Suggested Repository Structure

```text
Personal-finance-management-app/
  app/                          # Android app
  web/                          # React dashboard
  backend/                      # FastAPI backend
  ml-engine/                    # model training + inference
  copilot-service/              # explainable chatbot service
  infra/                        # docker, deployment, environment files
  docs/
    diagrams/
    api/
    testing/
```

## Appendix B: Suggested Demo Script

1. Add transactions on mobile while offline, then sync online
2. Open web dashboard to show updated analytics
3. Trigger forecast and anomaly alert
4. Ask Copilot why risk increased this month
5. Run what-if simulation and show revised target completion date
