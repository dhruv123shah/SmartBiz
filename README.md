<div align="center">

# 🏢 SmartBiz AI

### An AI co-founder for people starting their first business in Canada

[![React](https://img.shields.io/badge/React-18-61DAFB?style=flat-square&logo=react)](https://react.dev/)
[![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=flat-square&logo=typescript&logoColor=white)](https://www.typescriptlang.org/)
[![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white)](https://www.python.org/)
[![Flask](https://img.shields.io/badge/Flask-000000?style=flat-square&logo=flask)](https://flask.palletsprojects.com/)
[![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=flat-square&logo=supabase&logoColor=white)](https://supabase.com/)
[![Groq](https://img.shields.io/badge/Groq-GPT--OSS_20B-F55036?style=flat-square)](https://groq.com/)
[![CI](https://github.com/dhruv123shah/SmartBiz/actions/workflows/ci.yml/badge.svg)](https://github.com/dhruv123shah/SmartBiz/actions/workflows/ci.yml)
[![License](https://img.shields.io/badge/License-MIT-brightgreen?style=flat-square)](LICENSE)

Made for Winnipeg, Manitoba, and built to grow across Canada.

**[🚀 Try the live app](https://dhruv-smartbiz.vercel.app)**

<sub>Runs on free hosting. The first AI answer after a quiet period can take about a minute while the server wakes up.</sub>

</div>

---

## Why I built it

Starting a business is confusing, especially the first time. You have an idea and some savings, but then come the questions: *How much money do I really need? Where do I buy supplies? Which registrations does the government want? How do I find customers?*

Most first-time founders either pay for advice they can't afford or guess and hope. Many new businesses close in their first few years because of poor planning or running out of money.

**SmartBiz AI** walks you from "I have an idea" to "I have a plan": tell it your budget, city and interests, and it builds a plan around your real situation, in Canadian dollars.

## What you can do

| | Feature | In plain words |
|---|---|---|
| 💬 | **AI business advisor** | Chat about your idea, ask follow-up questions and change direction. Your chats are saved. |
| 💡 | **Business ideas** | Enter your budget, city and interests and get 3–5 ideas with cost, expected revenue, risk and break-even time. |
| 📝 | **Full business plan** | Materials, production steps, staff, location, pricing, marketing and a growth roadmap for the product you choose. |
| 🏭 | **Real Canadian suppliers** | Supplier names come from the **official Corporations Canada registry** (through the CompanyLens API), not made up by the AI. Prices and delivery times are AI estimates to confirm with the supplier. |
| 💰 | **Cash flow forecast** | Log real expenses and see a 12-month forecast, profit margins and break-even charts update. |
| 📣 | **Ad campaigns** | Ready-to-use ad text for Instagram, Facebook and LinkedIn, with hashtags and ideas for images. |
| ✅ | **Registration checklist** | The usual steps for a new Manitoba business: CRA Business Number, GST/HST, health permit and provincial licence. |
| 📈 | **Local trends** | What people in your city are searching for (Google Trends). If Google Trends is unavailable, sample data is shown instead. |
| 🥊 | **Competitor analysis** | A SWOT (strengths, weaknesses, opportunities, threats) for any competitor and how to stand out. |
| 📒 | **Digital ledger** | A simple income, expense and inventory tracker for people who aren't accountants. |
| 🎤 | **Pitch deck** | Turn your plan into an investor deck (.pptx) or a bank-loan style PDF. |
| 🤝 | **Community** | A local founder feed, mentor booking, and points and milestones to keep you going. |

## Good to know (what's real and what isn't)

- Supplier **names** are real registered companies. Their **prices, minimum orders and delivery times are AI estimates.**
- The camera lock on the cash-flow pages **captures a photo, but the face match is simulated** for now.
- If no Groq key is set, you can run the backend with `MOCK_AI=True` to see sample answers.
- If the Supabase keys are missing, the website still opens and shows a yellow notice; only sign-in and saving are turned off.
- The contact form has no mail server behind it, so it opens your email app with the message filled in.
- The sample data in the database (demo suppliers, listings and exporters) is **fictional** and only there so the app isn't empty.

## How it works

1. The **React** website (TypeScript, Tailwind, shadcn/ui) is what you see and click.
2. A **Python Flask** backend handles the heavy work: business plans, supplier search, trends and competitor research.
3. **Supabase Edge Functions** handle a few quick AI tasks, like suggesting ideas.
4. The AI text comes from **Groq** (`openai/gpt-oss-20b`) and, for some edge functions, models through **OpenRouter**.
5. Everything you save (profile, plans, cash flow, ledger, chats) lives in **Supabase** (Postgres), and each user can only see their own data.

<details>
<summary><b>Architecture diagram</b></summary>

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
    │  Gemini 2.5 Flash (via OpenRouter)           │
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

</details>

<details>
<summary><b>Full tech stack</b></summary>

#### Frontend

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

#### Backend

| Technology | Purpose |
|---|---|
| Python 3.14 + Flask | REST API server |
| Flask-CORS | Cross-origin request handling |
| Flask-Limiter | Rate limiting per endpoint |
| OpenAI SDK | Groq LLM client (OpenAI-compatible) |
| Supabase Python | Database access |
| Requests | HTTP calls to external APIs |
| python-pptx | Pitch deck generation |


#### AI models

| Model | Provider | Used for |
|---|---|---|
| GPT-OSS 20B (`openai/gpt-oss-20b`) | Groq | Business plans, recommendations, supplier analysis |
| LLaMA 3.1 8B Instruct | OpenRouter | Idea, plan, product and supplier edge functions |
| Gemini 2.5 Flash | OpenRouter | Recommendations edge function |

</details>

## Run it yourself

<details>
<summary><b>Step-by-step setup</b></summary>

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

Copy the example file and fill in your own keys:

```bash
cp .env.example .env
```

| Key | Needed for |
|---|---|
| `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, `SUPABASE_URL`, `SUPABASE_SERVICE_KEY` | Login and saving your data |
| `GROQ_API_KEY` | All AI features (free at [console.groq.com](https://console.groq.com)) |
| `COMPANYLENS_API_KEY` | Real Canadian supplier search |
| `VITE_API_URL` | Only if the Flask backend runs somewhere other than `http://127.0.0.1:5000` |
| `SERPAPI_KEY` | Optional: competitor research |
| `MOCK_AI=True` | Optional: try the app with sample AI answers and no API cost |

---

### Step 3 — Install Frontend Dependencies

```bash
npm install
```

> The included `.npmrc` turns on `legacy-peer-deps`, because `react-leaflet@5` asks for React 19 while this project uses React 18.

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

### Run the tests

```bash
cd backend
pip install -r requirements-dev.txt
pytest
```

The tests run in mock mode, so they need no API keys or database. The same checks (lint, type-check, build and tests) run automatically on GitHub for every push.

---

### Deploy it online (free)

- **Backend:** on [Render](https://render.com), choose *New → Blueprint* and pick this repo. `render.yaml` sets everything up; you only paste in your keys. Set `ALLOWED_ORIGINS` to your website's URL.
- **Website:** on [Vercel](https://vercel.com), import this repo (it detects Vite). Add `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY`, and `VITE_API_URL` (your Render URL). `vercel.json` makes page links like `/dashboard` work on refresh.
- **Supabase:** under *Authentication → URL Configuration*, add your Vercel URL so sign-in redirects work.

The free Render plan sleeps after 15 minutes without visitors, so the first AI request after a break can take about a minute.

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

</details>

<details>
<summary><b>Project structure</b></summary>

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
│   │   └── LedgerPage.tsx        # Digital ledger / ERP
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
│   │   └── sample_supplier_data.py # Sample Canadian suppliers (fallback)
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

</details>

<details>
<summary><b>API endpoints</b></summary>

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

</details>

<details>
<summary><b>Database tables</b></summary>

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

</details>

<details>
<summary><b>Moving an existing database from the old sample data</b></summary>

If your Supabase database was set up with an older version of this project, run `supabase/migrations/RESEED_CANADA.sql` once in the Supabase SQL Editor. It swaps the old sample rows for the Canadian ones and leaves your own data alone.

</details>

## What's next

- 🌐 **Put it online** with a live demo
- 🏦 **Grant finder**: match each business with BDC, federal and Manitoba programs
- 📍 **More cities**: Brandon, Saskatoon, Regina and the rest of the Prairies
- 💵 **Live prices** from Canadian wholesalers instead of AI estimates
- 📱 **Mobile app** with React Native
- 🔐 **Real face matching** for the cash-flow lock

## Why Winnipeg?

Winnipeg has a large, diverse community of newcomers and small business owners, real government support (BDC, Economic Development Winnipeg, Manitoba programs), and lower costs than Toronto or Vancouver, which makes food, retail and service businesses more doable. Most business tools are built with the biggest cities in mind, so SmartBiz starts here.

## Security

- Never commit your `.env` file. It's listed in `.gitignore`.
- All Supabase tables use Row Level Security, so users can only read and change their own data.

## License

[MIT](LICENSE)

---

<div align="center">

Built by **Dhruv Shah** · [GitHub](https://github.com/dhruv123shah) · [LinkedIn](https://www.linkedin.com/in/dhruv-shah-10ad/)

</div>
