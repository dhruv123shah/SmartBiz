<div align="center">

# SmartBiz AI — Your AI-Powered Business Co-Founder

### *From Idea to Action Plan in Minutes*

[![React](https://img.shields.io/badge/React-18-61DAFB?style=flat&logo=react)](https://reactjs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.0-3178C6?style=flat&logo=typescript)](https://typescriptlang.org/)
[![Python](https://img.shields.io/badge/Python-3.14-3776AB?style=flat&logo=python)](https://python.org/)
[![Flask](https://img.shields.io/badge/Flask-3.1-000000?style=flat&logo=flask)](https://flask.palletsprojects.com/)
[![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?style=flat&logo=supabase)](https://supabase.com/)
[![License](https://img.shields.io/badge/License-MIT-brightgreen)](LICENSE)

**Focused on Winnipeg, Manitoba, Canada** — Built for local entrepreneurs, powered by real Canadian business data.

[Report Bug](https://github.com/dhruv123shah/SmartBiz/issues) · [Request Feature](https://github.com/dhruv123shah/SmartBiz/issues)

</div>

---

## The Problem We Are Solving

Every year, thousands of aspiring entrepreneurs in Canada abandon their business dreams — not because their ideas are bad, but because starting a business is overwhelmingly complex.

Here is what most first-time founders face:

| Challenge | Reality |
|---|---|
| **Market Research** | No idea what products are in demand locally, what competitors exist, or whether there is a real market gap |
| **Financial Planning** | No clue how much capital is actually needed, what expenses to expect, or when they will break even |
| **Finding Suppliers** | No way to find verified, trusted Canadian suppliers without spending weeks cold-calling |
| **Regulatory Compliance** | Confused by CRA business numbers, GST/HST registration, provincial licenses, and industry permits |
| **Marketing Strategy** | No budget for an agency, no idea how to write ad copy or reach their target audience |
| **Business Plan Writing** | Generic templates that don't account for their specific product, budget, or city |

> **The result?** Many new businesses close in their first few years, often because of poor planning, too little money set aside, and too much information to sort through.

**SmartBiz AI exists to change that.**

---

## What Is SmartBiz AI?

SmartBiz AI is a **full-stack, AI-powered business intelligence platform** that acts as your personal co-founder. You tell it your budget, city, and interests — it builds a complete, data-driven, hyper-local business plan in minutes.

Under the hood it brings together:

- **Generative AI** (the open-source GPT-OSS 20B model, run on Groq) for business plans, supplier analysis, and ad copy
- **Real company registry data** (CompanyLens + Corporations Canada) for verified Canadian suppliers
- **Live market intelligence** (Google Trends API) for hyper-local demand signals
- **Financial forecasting** with dynamic cash flow recalculation
- **Compliance automation** for legal registration requirements
- **Community and gamification** for ongoing entrepreneur support

Whether you are a student with $5,000 CAD or a professional with $50,000 CAD, SmartBiz AI meets you where you are and builds a plan around your exact reality.

---

## Core Features

### 1. Conversational AI Business Advisor (SmartBiz Agent)
A multi-turn conversational AI mentor — not a rigid chatbot, but a real dialogue partner. Tell it your idea, get guided through refining it, ask follow-up questions, and pivot on demand. Your entire chat history is saved so you can resume any conversation.

### 2. AI-Generated Business Ideas
Input your budget, city (Winnipeg-focused), interest area, and experience level. The AI returns 3-5 tailored business ideas with:
- Investment ranges in CAD
- Projected monthly revenue
- Profit margins and risk level
- Break-even timeline
- Why this idea is right for your market *right now*

### 3. Comprehensive Business Plan Generation
Once you select an idea and your specific product focus, the AI generates a complete plan including:
- **Raw Materials** — exactly what you need to source, where to get it in Winnipeg/Canada, and estimated monthly cost
- **Production Plan** — step-by-step manufacturing or service delivery workflow
- **Workforce** — required roles, skill levels, and realistic Canadian wage estimates
- **Location** — recommended Winnipeg neighbourhood, shop size, estimated rent, setup checklist
- **Pricing Strategy** — cost components, market price range, suggested retail price, profit margin
- **Marketing** — 30-day launch plan, online/offline strategies, low-budget ideas
- **Growth Roadmap** — 1-3 month foundation, 4-6 month scaling, expansion ideas, mistakes to avoid

### 4. Verified Canadian Supplier Discovery (Powered by CompanyLens)
The AI doesn't make up suppliers. The company names come from the **official Corporations Canada registry** (through the CompanyLens API). The AI then adds *estimates* for pricing, minimum order and delivery, which you should confirm with the supplier.

- Every supplier includes their official **Corporations Canada registration number**
- Side-by-side comparison of up to 3 suppliers
- Pros/cons breakdown per supplier
- Direct link to source data

### 5. Financial Dashboard & Cash Flow Forecasting
- Log actual expenses in real time
- AI automatically recalculates your 12-month revenue trajectory based on real data
- Interactive charts: revenue forecast, profit margin trends, break-even analysis, ROI projections
- A camera lock screen before the sensitive cash-flow pages (demo: the face match itself is simulated)

### 6. AI Ad Campaign Generator
Tell it who you want to reach and your budget, and you get:
- Platform-specific ad copy (Instagram, Facebook, LinkedIn)
- Visual direction and creative concepts
- Hashtag suggestions and CTAs
- Projected ROI estimates

### 7. Compliance & Registration Tracker
A checklist of the registrations a new Manitoba business usually needs:
- **CRA Business Number (BN)** — federal business registration
- **GST/HST Registration** — required above $30,000 CAD revenue
- **Manitoba Health Permit** — food & beverage businesses
- **Provincial Business License** — Province of Manitoba
- Auto-fill forms with your business details saved once, reused everywhere

### 8. Market Trends Intelligence
Local search-interest trends from Google Trends (through the `pytrends` library). If Google Trends is unavailable, the app shows sample data instead:
- Demand level, competition, and growth % for key business categories
- City-specific signals (Winnipeg by default)
- Insights like: *"Food Truck is the #1 trending category in Winnipeg with +38% growth"*

### 9. Competitor Analysis (SWOT)
Enter a competitor's name, get a full SWOT breakdown (Strengths, Weaknesses, Opportunities, Threats) with a differentiation strategy tailored to your business.

### 10. Product Intelligence Panel
Research before you commit:
- Demand level and trend direction for your product
- Estimated profit margin range
- Investment range and risk score
- Market size in Canadian dollars
- Best seasonal timing

### 11. Digital Ledger (Kisan Khata ERP)
A micro-business accounting tool for small traders and entrepreneurs:
- Track daily income and expenses
- Manage inventory
- Monitor cash position in real time
- Built for non-accountants

### 12. Pitch Deck Generator
Turn your business plan into an investor pitch deck. Download it as a PowerPoint file (.pptx) or as a bank-loan style PDF.

### 13. Community & Gamification
- Community feed to connect with other Winnipeg entrepreneurs
- Mentor booking with calendar scheduling
- Points and leaderboard system (earn points for creating plans, generating campaigns, reaching milestones)
- Progress tracker with visual milestone timeline

---

## Technology Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    FRONTEND (React + Vite)                   │
│  TypeScript · Tailwind CSS · shadcn/ui · Recharts · Leaflet │
│  React Query · Framer Motion · jsPDF · react-webcam         │
└──────────────────────────┬──────────────────────────────────┘
                           │ HTTP / REST
         ┌─────────────────┴──────────────────┐
         │                                    │
┌────────▼───────────┐            ┌───────────▼──────────────┐
│  Python Flask API  │            │  Supabase Edge Functions  │
│  (localhost:5000)  │            │  (Deno Runtime)           │
│                    │            │                           │
│  ├─ BI Service     │            │  ├─ generate-business-plan│
│  ├─ Plan Service   │            │  ├─ suggest-ideas         │
│  ├─ Trends Service │            │  ├─ get-suppliers         │
│  ├─ CompanyLens    │            │  └─ generate-recommendations│
│  └─ Competitor Svc │            └───────────────────────────┘
└────────┬───────────┘
         │
    ┌────┴──────────────────────────────────────────┐
    │              EXTERNAL AI & DATA               │
    │                                               │
    │  Groq API (GPT-OSS 20B) — Fast free AI       │
    │  CompanyLens API — 1.5M Canadian companies   │
    │  Google Trends API — Live market signals     │
    │  Google Gemini API — Multimodal analysis     │
    │  OpenRouter — LLM model gateway              │
    │  SerpAPI — Google search intelligence        │
    └──────────────────────────────────────────────┘
         │
┌────────▼──────────────────────────────────────────┐
│              Supabase (PostgreSQL)                 │
│                                                    │
│  profiles · business_ideas · saved_business_plans │
│  cash_flow · suppliers · raw_materials · products  │
│  user_progress · user_points · generated_ads       │
│  compliance_tasks · chat_sessions · community_posts│
└────────────────────────────────────────────────────┘
```

### Frontend Stack
| Technology | Purpose |
|---|---|
| React 18 + Vite | UI framework + build tool |
| TypeScript | End-to-end type safety |
| Tailwind CSS + shadcn/ui | Design system (Radix UI primitives) |
| Recharts | Financial data visualisation |
| React Router v6 | Client-side navigation |
| TanStack Query | Server state & caching |
| Leaflet + React-Leaflet | Supplier location maps |
| Framer Motion | Smooth animations |
| html2canvas + jsPDF | PDF export (business plans, pitch decks) |
| react-webcam | Camera capture for the cash-flow lock screen |
| Zod | Schema validation |
| Supabase JS | Database + auth client |

### Backend Stack
| Technology | Purpose |
|---|---|
| Python 3.14 + Flask | REST API server |
| Flask-CORS | Cross-origin request handling |
| Flask-Limiter | Rate limiting per endpoint |
| OpenAI SDK | Groq LLM client (OpenAI-compatible) |
| Supabase Python | Database access |
| Requests | HTTP calls to external APIs |
| python-pptx | Pitch deck generation |
| google-generativeai | Google Gemini integration |

### AI Models
| Model | Provider | Used For |
|---|---|---|
| GPT-OSS 20B (`openai/gpt-oss-20b`) | Groq (free, fast) | Business plans, recommendations, supplier analysis |
| LLaMA 3.1 8B Instruct | OpenRouter | Supabase Edge Functions |
| Gemini | Google | Multimodal / image analysis |

---

## Project Structure

```
smartbiz-ai/
├── src/                          # React frontend
│   ├── pages/                    # 24 application pages
│   │   ├── Index.tsx             # Landing page
│   │   ├── StartPage.tsx         # User onboarding questionnaire
│   │   ├── RecommendationsPage.tsx # AI business idea recommendations
│   │   ├── BusinessPlanPage.tsx  # Full business plan dashboard
│   │   ├── DashboardPage.tsx     # Main command center (9 tabs)
│   │   ├── SmartBizAgent.tsx     # Conversational AI advisor
│   │   ├── MarketplacePage.tsx   # Supplier marketplace
│   │   ├── CompliancePage.tsx    # Legal registration tracker
│   │   ├── MarketInsightsPage.tsx # Market trends
│   │   ├── CompetitorPage.tsx    # SWOT competitor analysis
│   │   └── KhataErpPage.tsx      # Digital ledger / ERP
│   ├── components/               # Reusable UI components
│   │   ├── bi/                   # Business Intelligence widgets
│   │   ├── dashboard/            # Dashboard widgets (cash flow, sales, ads)
│   │   ├── suppliers/            # Supplier discovery + map
│   │   ├── charts/               # Financial visualisations
│   │   ├── compliance/           # Compliance tracker
│   │   ├── community/            # Feed + mentor booking
│   │   └── ui/                   # shadcn/ui base components
│   └── services/                 # Frontend API service layer
│
├── backend/                      # Python Flask API
│   ├── app.py                    # Main Flask app + all core routes
│   ├── routes/
│   │   └── bi_routes.py          # /api/bi/* blueprint (9 endpoints)
│   ├── services/
│   │   ├── bi_service.py         # Product research, supplier enrichment
│   │   ├── plan_service.py       # Business plan generation
│   │   ├── companylens_service.py # Real Canadian company data
│   │   ├── trends_service.py     # Google Trends integration
│   │   ├── competitor_service.py # SWOT analysis
│   │   └── pitch_deck_service.py # Pitch deck PDF generation
│   ├── data/
│   │   └── msme_dummy_data.py    # Canadian SMB fallback data
│   └── requirements.txt          # Python dependencies
│
├── supabase/
│   ├── functions/                # Deno Edge Functions
│   │   ├── generate-business-plan/
│   │   ├── suggest-ideas/
│   │   ├── get-suppliers/
│   │   └── generate-recommendations/
│   └── migrations/               # PostgreSQL schema + seed data
│
├── public/                       # Static assets
├── index.html                    # App entry point
├── package.json                  # Node.js dependencies
├── vite.config.ts                # Vite configuration
└── tailwind.config.ts            # Tailwind CSS configuration
```

---

## Local Setup Guide

### Prerequisites
- **Node.js** v18+ and npm
- **Python** 3.9+
- **Git**
- A [Supabase](https://supabase.com) account (free tier works)
- A [Groq](https://console.groq.com) account for a free API key
- A [CompanyLens](https://companylens.io) account for Canadian company data

---

### Step 1 — Clone the Repository

```bash
git clone https://github.com/dhruv123shah/SmartBiz.git
cd SmartBiz
```

---

### Step 2 — Configure Environment Variables

Create a `.env` file in the project root:

```env
# Supabase (required)
VITE_SUPABASE_URL=your_supabase_project_url
VITE_SUPABASE_PUBLISHABLE_KEY=your_supabase_anon_key
SUPABASE_URL=your_supabase_project_url
SUPABASE_SERVICE_KEY=your_supabase_service_role_key

# AI — Groq (required, free at console.groq.com)
GROQ_API_KEY=your_groq_api_key

# CompanyLens — Canadian company data (required for supplier features)
COMPANYLENS_API_KEY=your_companylens_api_key

# Optional — additional AI providers
GEMINI_API_KEY=your_google_gemini_key
OPENROUTER_API_KEY=your_openrouter_key

# Optional — for competitor research
SERPAPI_KEY=your_serpapi_key

# Development setting
MOCK_AI=False
```

---

### Step 3 — Install Frontend Dependencies

```bash
npm install --legacy-peer-deps
```

> `--legacy-peer-deps` is required because `react-leaflet@5` declares a peer dependency on React 19, while this project uses React 18.

---

### Step 4 — Set Up Python Backend

```bash
cd backend

# Create a virtual environment
python -m venv venv

# Activate it
# Windows:
venv\Scripts\activate
# Mac/Linux:
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt
```

---

### Step 5 — Run Both Servers

**Terminal 1 — Flask Backend:**
```bash
cd backend
python app.py
# Runs on http://127.0.0.1:5000
```

**Terminal 2 — Vite Frontend:**
```bash
# From the project root
npm run dev
# Runs on http://localhost:8080
```

Open **http://localhost:8080** in your browser.

---

### Step 6 — (Optional) Deploy Supabase Edge Functions

If you are setting up a fresh Supabase project:

```bash
# Install Supabase CLI
npm install -g supabase

# Link your project
supabase link --project-ref your_project_ref

# Deploy edge functions
supabase functions deploy generate-business-plan
supabase functions deploy suggest-ideas
supabase functions deploy get-suppliers
supabase functions deploy generate-recommendations

# Run database migrations
supabase db push
```

---

## API Endpoints Reference

### Flask Backend (`http://127.0.0.1:5000`)

| Endpoint | Method | Description |
|---|---|---|
| `/api/recommendations` | POST | Generate AI business idea recommendations |
| `/api/chat` | POST | SmartBiz conversational AI agent |
| `/api/predict-budget` | POST | Predict required budget for a business idea |
| `/api/market-research` | POST | Get curated Canadian market research links |
| `/api/identify-raw-materials` | POST | Identify raw materials for a business type |
| `/api/trends` | GET | Get hyper-local market trends by city |
| `/health` | GET | Health check |

### BI Intelligence Routes (`/api/bi/*`)

| Endpoint | Method | Description |
|---|---|---|
| `/api/bi/research-product` | POST | Research product demand, margins, competition |
| `/api/bi/enriched-suppliers` | POST | Fetch real verified Canadian suppliers + AI enrichment |
| `/api/bi/product-materials` | POST | Get raw materials needed for a product |
| `/api/bi/recipe-breakdown` | POST | Step-by-step production/recipe breakdown |
| `/api/bi/product-list` | POST | List products for a given business type |
| `/api/bi/generate-business-plan` | POST | Full business plan generation |
| `/api/bi/company-search` | POST | Search verified Canadian companies (CompanyLens) |
| `/api/bi/exporters` | POST | Find Canadian exporters for a product |

---

## Database Schema Overview

| Table | Purpose |
|---|---|
| `profiles` | User profile data |
| `saved_business_plans` | Generated business plans (full JSON) |
| `cash_flow` | Expense entries for cash flow forecasting |
| `suppliers` | Supplier directory with contact and rating |
| `raw_materials` | Material catalog with unit costs |
| `products` | Product catalog per business type |
| `generated_ads` | AI-generated ad campaigns |
| `user_progress` | Plans created, campaigns generated, revenue milestones |
| `user_points` | Gamification: total points, rank |
| `compliance_tasks` | Legal registration checklists |
| `chat_sessions` | SmartBiz AI conversation history |
| `community_posts` | Community feed entries |
| `mentor_bookings` | Mentor session reservations |

---

## Current Features vs. Roadmap

### What Works Today

- [x] AI business idea recommendations (budget + city + interest)
- [x] Full product-specific business plan generation
- [x] Verified Canadian supplier discovery (CompanyLens + AI enrichment)
- [x] Real-time market trends (Google Trends, Winnipeg-focused)
- [x] Financial dashboard with 12-month cash flow forecasting
- [x] AI ad campaign generator (Instagram, Facebook, LinkedIn)
- [x] Compliance tracker (CRA BN, GST/HST, Manitoba Health, Provincial License)
- [x] Conversational AI advisor (SmartBiz Agent)
- [x] Competitor SWOT analysis
- [x] Product intelligence panel (demand, margins, competition)
- [x] Side-by-side supplier comparison
- [x] Pitch deck PDF generation
- [x] Community feed and mentor booking
- [x] Digital ledger (Kisan Khata ERP)
- [x] Gamification (points, leaderboard, milestones)
- [x] Business plan PDF export
- [x] Camera lock screen for financial sections (face match simulated)

---

## Future Plans & Roadmap

### Phase 1 — Enhanced Data Intelligence (Next 3 Months)
- [ ] **Live pricing integration** — connect to real Canadian wholesale price feeds so cost estimates are live, not AI-estimated
- [ ] **Manitoba government grant finder** — scrape and match BDC, ISED, and Province of Manitoba grants to user's business profile automatically
- [ ] **Real-time competitor monitoring** — track competitor websites, review changes, and alert users of market shifts
- [ ] **Bank/lender matching** — based on business plan data, match users to suitable Canadian lenders (BDC, credit unions, Manitoba banks)

### Phase 2 — Platform Expansion (3–6 Months)
- [ ] **Mobile app** (React Native) — full feature parity on iOS and Android
- [ ] **Multi-city support** — expand beyond Winnipeg to Brandon, Saskatoon, Regina, and all Prairie cities with localised data
- [ ] **Real supplier order placement** — allow users to contact or place sample orders directly through the platform (B2B marketplace)
- [ ] **Accountant integration** — export financial data to QuickBooks or Wave in one click
- [ ] **CRA tax filing assistant** — guided Canadian tax preparation for small business owners

### Phase 3 — Community & Scale (6–12 Months)
- [ ] **Mentor marketplace** — paid mentorship sessions with verified Canadian entrepreneurs and business advisors
- [ ] **Investor matchmaking** — connect validated business plans with angel investors and VC firms active in Manitoba
- [ ] **Business plan versioning** — track how your plan evolves over time with A/B scenario comparison
- [ ] **AI-powered market entry analysis** — for entrepreneurs expanding from India, Philippines, Nigeria, and other immigrant-heavy communities in Winnipeg
- [ ] **Partnership with Economic Development Winnipeg** — official data integration for verified local business statistics

### Phase 4 — Intelligence Layer (12+ Months)
- [ ] **Predictive failure detection** — AI flags early warning signs in your cash flow before they become crises
- [ ] **Supply chain risk monitoring** — alerts when key suppliers face disruptions (weather, regulatory, etc.)
- [ ] **Cohort benchmarking** — compare your business KPIs against similar businesses in Winnipeg anonymously
- [ ] **Automated government reporting** — pre-fill annual provincial business filings

---

## Why Winnipeg?

Winnipeg is a city of 800,000+ people with a **thriving entrepreneurial ecosystem** that is often underserved by tech tools built for Toronto or Vancouver:

- **Diverse immigrant population** — large Filipino, South Asian, and African communities with strong entrepreneurial drive but limited access to business planning resources
- **Growing tech sector** — Peg City Cat Café, Skip the Dishes, Neo Financial all started here
- **Lower cost of living** — makes physical retail and food businesses more viable than in Vancouver or Toronto
- **Strong government support** — BDC, Manitoba Chambers of Commerce, Economic Development Winnipeg all provide grants and resources that are currently hard to navigate
- **Underserved market** — no AI-powered business planning tool exists specifically for Winnipeg entrepreneurs

SmartBiz AI is built *for* Winnipeg first, then scaling across the Prairies and all of Canada.

---

## Contributing

Contributions are welcome. To contribute:

1. Fork this repository
2. Create a feature branch: `git checkout -b feature/your-feature`
3. Commit your changes: `git commit -m "Add your feature"`
4. Push to the branch: `git push origin feature/your-feature`
5. Open a Pull Request

Please ensure your code follows the existing TypeScript and Python style conventions.

---

## Security Notes

- **Never commit your `.env` file** — it is listed in `.gitignore`
- The `.env` file should contain all API keys (Supabase, Groq, CompanyLens, etc.)
- The `backend/venv/` directory is excluded from version control
- All Supabase tables use Row Level Security (RLS) — users can only access their own data

---

## License

This project is licensed under the [MIT License](LICENSE). Build freely; credit appreciated.

---

<div align="center">

Built with purpose for Winnipeg entrepreneurs.

**Dhruv Shah** — [GitHub](https://github.com/dhruv123shah)

*"The best time to start a business was yesterday. The second best time is right now — with the right tools."*

</div>
