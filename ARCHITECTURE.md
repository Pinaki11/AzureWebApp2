# Architecture & Visual Guide

## 🏗️ Application Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         CLIENT BROWSERS                          │
│                  https://myFastAPIApp.azurewebsites.net           │
└────────────────────────┬──────────────────────────────────────────┘
                         │
                         │ HTTPS (SSL/TLS)
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                    AZURE APP SERVICES                            │
│        (Load Balancer, Auto-scaling, SSL Termination)           │
└────────────────────────┬──────────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────────┐
│                  APP SERVICE INSTANCE(S)                         │
│  ├─ Instance 1: Gunicorn (4 workers)                            │
│  │  └─ Uvicorn ASGI Servers (Each with Asyncio Event Loop)    │
│  │     ├─ FastAPI Application                                  │
│  │     ├─ 5 API Endpoints                                      │
│  │     ├─ Health Check Endpoint                                │
│  │     ├─ Error Handling                                       │
│  │     └─ Logging                                              │
│  │                                                              │
│  └─ Instance 2+: Auto-scaled (if needed)                       │
└────────────────────────┬──────────────────────────────────────────┘
                         │
         ┌───────────────┼───────────────┐
         │               │               │
         ▼               ▼               ▼
   ┌─────────┐    ┌──────────┐    ┌──────────┐
   │  Logs   │    │Monitoring│    │Databases │
   │(Azure   │    │(App      │    │(Optional)│
   │ Portal) │    │Insights) │    │          │
   └─────────┘    └──────────┘    └──────────┘
```

---

## 🔄 Deployment Workflow

### GitHub Actions CI/CD Pipeline

```
┌──────────────────────────────────────────────────────────────────────┐
│ Developer commits code and pushes to main branch                     │
└────────────────────────┬─────────────────────────────────────────────┘
                         │
                         ▼
┌──────────────────────────────────────────────────────────────────────┐
│ GitHub Actions Workflow Triggered (.github/workflows/azure-deploy.yml)
└────────────────────────┬─────────────────────────────────────────────┘
                         │
         ┌───────────────┼───────────────┐
         │               │               │
         ▼               ▼               ▼
┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│   CHECKOUT   │  │   SETUP      │  │   INSTALL    │
│   Code       │  │   Python     │  │  Deps from   │
│              │  │   3.9        │  │  requirements│
└──────┬───────┘  └──────┬───────┘  └──────┬───────┘
       │                 │                  │
       └─────────────────┼──────────────────┘
                         │
                         ▼
┌──────────────────────────────────────────────────────────────────────┐
│   RUN TESTS (pytest) - Verify code quality                          │
│   ├─ Unit tests for all endpoints                                  │
│   ├─ Error handling verification                                   │
│   └─ Health check test                                             │
└────────────────────────┬─────────────────────────────────────────────┘
                         │
            ┌────────────┴────────────┐
            │ Tests Pass?             │
       YES  │                    NO   │
            ▼                         ▼
    ┌──────────────┐        ┌──────────────────┐
    │   DEPLOY TO  │        │  Build Failed    │
    │   AZURE      │        │  Notify Developer│
    └──────┬───────┘        └──────────────────┘
           │
           ▼
┌──────────────────────────────────────────────────────────────────────┐
│ Azure WebApps Deploy Action (azure/webapps-deploy@v2)               │
│   ├─ Upload package                                                 │
│   ├─ Extract files                                                  │
│   ├─ Install Python dependencies                                    │
│   ├─ Start Gunicorn/Uvicorn                                        │
│   └─ Health check verification                                     │
└────────────────────────┬─────────────────────────────────────────────┘
                         │
                         ▼
┌──────────────────────────────────────────────────────────────────────┐
│ Deployment Complete ✅                                               │
│ App is LIVE at: https://myFastAPIApp.azurewebsites.net              │
└──────────────────────────────────────────────────────────────────────┘
```

---

## 💻 Local Development Setup

```
┌─────────────────────────────────────────────────────────────┐
│                   LOCAL DEVELOPMENT                         │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│  1. Virtual Environment                                     │
│     └─ python -m venv venv                                 │
│     └─ venv\Scripts\activate                               │
│                                                             │
│  2. Install Dependencies                                   │
│     └─ pip install -r requirements.txt                     │
│                                                             │
│  3. Run Locally                                            │
│     └─ python main.py                                      │
│     └─ Server runs on: http://localhost:8000              │
│                                                             │
│  4. Test Endpoints                                         │
│     └─ GET  http://localhost:8000/                        │
│     └─ GET  http://localhost:8000/docs (Swagger UI)       │
│     └─ GET  http://localhost:8000/api/info               │
│                                                             │
│  5. Run Tests                                              │
│     └─ pytest tests/                                       │
│                                                             │
│  6. Commit & Push                                          │
│     └─ git add .                                           │
│     └─ git commit -m "message"                            │
│     └─ git push origin main                               │
│                                                             │
│  7. Automated Deployment                                  │
│     └─ GitHub Actions triggers automatically             │
│     └─ Tests run → Deploy → Live ✅                       │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 📊 Request Flow Through Application

```
HTTP Request arrives at Azure App Services
        │
        ▼
HTTPS Termination (Azure load balancer)
        │
        ▼
Routed to Gunicorn (4 worker processes)
        │
        ▼
Worker Process (Uvicorn + asyncio)
        │
        ▼
FastAPI Router
    │
    ├─ GET /                           → Root endpoint
    ├─ GET /health                     → Health check
    ├─ GET /api/info                   → App info
    ├─ POST /api/echo                  → Echo service
    ├─ GET /api/calculate              → Calculator
    ├─ GET /docs                       → Swagger UI
    ├─ GET /openapi.json               → OpenAPI schema
    └─ ... (other auto-generated routes)
    │
    ├─ Error Handling
    │   ├─ 404 Not Found
    │   ├─ 500 Server Error
    │   └─ Exception Handler
    │
    └─ Logging
        ├─ Request info logged
        ├─ Sent to Azure Log Stream
        │   └─ Viewable in Azure Portal
        └─ Performance metrics to Application Insights
        
        │
        ▼
JSON Response
        │
        ▼
Sent Back to Client
```

---

## 🗂️ File Organization & Purpose

```
AzureWebApp/
│
├─ 📄 main.py
│  └─ Core FastAPI application
│     ├─ 5 working endpoints
│     ├─ Health check endpoint
│     ├─ Error handling
│     ├─ CORS middleware
│     └─ Logging configuration
│
├─ 📄 requirements.txt
│  └─ Python dependencies
│     ├─ fastapi (web framework)
│     ├─ uvicorn (ASGI server)
│     ├─ gunicorn (production server)
│     └─ Other utilities
│
├─ 📄 Procfile
│  └─ Production server configuration
│     └─ gunicorn -w 4 -k uvicorn.workers.UvicornWorker main:app
│
├─ 📄 .gitignore
│  └─ Files excluded from Git
│     ├─ __pycache__/
│     ├─ venv/
│     ├─ .env
│     └─ IDE files
│
├─ 🔧 .env.example
│  └─ Environment variables template
│     ├─ ENVIRONMENT
│     ├─ PORT
│     └─ Azure settings
│
├─ 📚 README.md
│  └─ Quick start guide
│     ├─ 5-minute setup
│     ├─ API endpoints list
│     ├─ Testing commands
│     └─ Resource links
│
├─ 📚 DEPLOYMENT_STEPS.md ⭐
│  └─ Step-by-step deployment
│     ├─ Pre-deployment checklist
│     ├─ 7 deployment steps
│     ├─ Verification checks
│     ├─ Troubleshooting
│     └─ Quick commands reference
│
├─ 📚 AZURE_DEPLOYMENT_GUIDE.md
│  └─ Comprehensive deployment guide
│     ├─ Prerequisites
│     ├─ Detailed explanations
│     ├─ Multiple deployment options
│     ├─ Monitoring & scaling
│     ├─ Security recommendations
│     └─ Resource links
│
├─ 📚 SUMMARY.md
│  └─ Complete overview
│     ├─ Project files listing
│     ├─ Quick start (3 steps)
│     ├─ Documentation index
│     ├─ API reference
│     ├─ Deployment options
│     └─ Security tips
│
├─ 🔧 deploy.sh
│  └─ Automated deployment (Linux/Mac)
│     ├─ Checks prerequisites
│     ├─ Creates Azure resources
│     ├─ Configures app service
│     └─ Sets up Git deployment
│
├─ 🔧 deploy.bat
│  └─ Automated deployment (Windows)
│     ├─ Same as deploy.sh
│     ├─ PowerShell compatible
│     └─ Batch format
│
├─ 📁 .github/workflows/
│  └─ CI/CD Pipeline Configuration
│     └─ azure-deploy.yml
│        ├─ Triggers on push to main
│        ├─ Runs tests
│        ├─ Deploys to Azure
│        └─ Verifies deployment
│
└─ 📁 tests/
   └─ Unit Test Suite
      ├─ __init__.py
      └─ test_main.py
         ├─ Root endpoint tests
         ├─ API endpoint tests
         ├─ Calculator tests
         ├─ Error handling tests
         └─ Documentation tests
```

---

## 🔀 Git Workflow for Azure Deployment

```
┌──────────────────────────────────────────────────┐
│  Step 1: Create Local Repository                │
├──────────────────────────────────────────────────┤
│  git init                                        │
│  git add .                                       │
│  git commit -m "Initial commit"                  │
└──────────────────────────────────────────────────┘
                      │
                      ▼
┌──────────────────────────────────────────────────┐
│  Step 2: Push to GitHub (or Azure Repos)        │
├──────────────────────────────────────────────────┤
│  git remote add origin <https://github...>      │
│  git push -u origin main                        │
└──────────────────────────────────────────────────┘
                      │
                      ▼
┌──────────────────────────────────────────────────┐
│  Step 3: Setup GitHub Actions                   │
├──────────────────────────────────────────────────┤
│  .github/workflows/azure-deploy.yml added       │
│  AZURE_PUBLISH_PROFILE secret configured        │
└──────────────────────────────────────────────────┘
                      │
                      ▼
┌──────────────────────────────────────────────────┐
│  Step 4: Push Code (Triggers Workflow)          │
├──────────────────────────────────────────────────┤
│  git add .                                       │
│  git commit -m "Feature: new endpoint"           │
│  git push origin main                           │
└──────────────────────────────────────────────────┘
                      │
                      ▼
┌──────────────────────────────────────────────────┐
│  Step 5: Automatic Deployment                   │
├──────────────────────────────────────────────────┤
│  • Tests run automatically                       │
│  • If tests pass, deploys to Azure              │
│  • If tests fail, notifies developer            │
│  • App updates live in minutes                  │
└──────────────────────────────────────────────────┘
```

---

## 🚀 One-Click Deployment Process

```
Option 1: Automated Script (Fastest)
┌─────────────────────────────────────┐
│  Run: .\deploy.bat (on Windows)     │
│  Or:  bash deploy.sh (on Mac/Linux) │
└──────────────┬──────────────────────┘
               │
               ├─ Logs in to Azure
               ├─ Creates Resource Group
               ├─ Creates App Service Plan
               ├─ Creates Web App
               ├─ Configures settings
               ├─ Sets up Git deployment
               │
               └─ 🎉 Done! App is live

Option 2: Manual CLI Commands
┌─────────────────────────────────────┐
│  Run each command step by step      │
│  See DEPLOYMENT_STEPS.md            │
└─────────────────────────────────────┘

Option 3: Azure Portal (GUI)
┌─────────────────────────────────────┐
│  Click through web interface        │
│  More visual, fewer commands        │
└─────────────────────────────────────┘
```

---

## 📈 Scaling Architecture

```
As traffic grows:

Low Traffic (B1)
├─ 1 App Instance
├─ ~50/month
└─ Good for: Development, Learning

Medium Traffic (B2)
├─ 1 App Instance (more powerful)
├─ ~100/month
└─ Good for: Production apps

High Traffic (S1+)
├─ Multiple instances
├─ Auto-scaling enabled
├─ ~100+/month
└─ Good for: Popular applications
```

---

## 🔐 Security Architecture

```
┌──────────────────────────────────────────────┐
│              INTERNET                        │
└──────────────────┬───────────────────────────┘
                   │ HTTPS Only
                   │ (SSL/TLS)
                   ▼
┌──────────────────────────────────────────────┐
│   AZURE LOAD BALANCER                        │
│   • DDoS Protection                          │
│   • SSL Termination                          │
│   • Geo-redundancy                           │
└──────────────────┬───────────────────────────┘
                   │
                   ▼
┌──────────────────────────────────────────────┐
│    APP SERVICE (Isolated Requests)           │
│    • Same Origin (CORS enabled)              │
│    • Error handling (no stack traces exposed)│
│    • Logging (no sensitive data logged)      │
└──────────────────┬───────────────────────────┘
                   │
                   ▼
┌──────────────────────────────────────────────┐
│   FASTAPI APPLICATION                        │
│   • Input validation                         │
│   • Error handling                           │
│   • Environment-based config                 │
│   • No secrets in code                       │
└──────────────────────────────────────────────┘
```

---

## ✅ Deployment Verification Checklist

```
┌─ Local Testing
│  ├─ ✅ App starts without errors
│  ├─ ✅ http://localhost:8000 accessible
│  ├─ ✅ All endpoints respond
│  ├─ ✅ Swagger UI works (/docs)
│  ├─ ✅ Tests pass (pytest)
│  └─ ✅ Health check returns 200
│
├─ Azure Resources Created
│  ├─ ✅ Resource group exists
│  ├─ ✅ App Service plan exists
│  ├─ ✅ Web app exists
│  ├─ ✅ Settings configured
│  └─ ✅ Git deployment configured
│
├─ Code Deployed
│  ├─ ✅ Code pushed to main branch
│  ├─ ✅ GitHub Actions workflow ran
│  ├─ ✅ Tests passed in CI pipeline
│  ├─ ✅ Deployment to Azure succeeded
│  └─ ✅ No deployment errors in logs
│
└─ Live Application
   ├─ ✅ App accessible at https://myFastAPIApp.azurewebsites.net
   ├─ ✅ Health endpoint returns 200
   ├─ ✅ Swagger UI accessible
   ├─ ✅ All endpoints respond correctly
   ├─ ✅ Logs visible in Azure Portal
   ├─ ✅ No errors in log stream
   └─ ✅ Performance metrics available
```

---

**Use this guide as a visual reference throughout your deployment process!** 🎉
