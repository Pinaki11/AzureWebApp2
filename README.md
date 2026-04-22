# Azure FastAPI WebApp - Quick Start

## 🚀 Quick Start (5 minutes)

### 1. **Run Locally**
```bash
python -m venv venv
venv\Scripts\activate  # Windows
pip install -r requirements.txt
python main.py
```
Visit: http://localhost:8000

### 2. **Deploy to Azure (using CLI)**
```bash
# Login
az login

# Create resources
az group create --name myResourceGroup --location eastus
az appservice plan create --name myPlan --resource-group myResourceGroup --sku B1 --is-linux
az webapp create --resource-group myResourceGroup --plan myPlan --name myFastAPIApp --runtime "PYTHON|3.9"

# Configure and deploy
az webapp config appsettings set --resource-group myResourceGroup --name myFastAPIApp --settings WEBSITES_PORT=8000 SCM_DO_BUILD_DURING_DEPLOYMENT=true
az webapp deployment source config-local-git --resource-group myResourceGroup --name myFastAPIApp
```

Then push your code:
```bash
git push azure main
```

Your app is now live at: `https://myFastAPIApp.azurewebsites.net`

---

## 📋 Full Guide

See [AZURE_DEPLOYMENT_GUIDE.md](AZURE_DEPLOYMENT_GUIDE.md) for detailed step-by-step instructions.

---

## 🔗 API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/` | GET | Welcome message |
| `/health` | GET | Health check |
| `/api/info` | GET | App information |
| `/api/echo` | POST | Echo back data |
| `/api/calculate` | GET | Simple calculator |
| `/docs` | GET | Interactive API docs (Swagger UI) |
| `/redoc` | GET | ReDoc documentation |

---

## 💻 Test Endpoints

```bash
# Welcome
curl https://myFastAPIApp.azurewebsites.net/

# Health check
curl https://myFastAPIApp.azurewebsites.net/health

# Get info
curl https://myFastAPIApp.azurewebsites.net/api/info

# Calculate
curl "https://myFastAPIApp.azurewebsites.net/api/calculate?a=10&b=5&operation=add"

# Echo (POST request)
curl -X POST "https://myFastAPIApp.azurewebsites.net/api/echo" \
  -H "Content-Type: application/json" \
  -d '{"message":"Hello World"}'
```

---

## 📁 Project Structure

```
AzureWebApp/
├── main.py                          # Main FastAPI application
├── requirements.txt                 # Python dependencies
├── Procfile                         # Deployment configuration
├── .gitignore                       # Git ignore file
├── .env.example                     # Environment variables template
├── README.md                        # This file
└── AZURE_DEPLOYMENT_GUIDE.md       # Detailed deployment guide
```

---

## 🛠️ Tech Stack

- **FastAPI**: Modern, fast web framework
- **Uvicorn**: ASGI server
- **Gunicorn**: Production HTTP server
- **Azure App Services**: Cloud hosting platform

---

## 🔒 Security Notes

1. Never commit `.env` files with secrets
2. Use Azure Key Vault for sensitive data
3. Enable HTTPS (automatic on Azure)
4. Configure authentication for sensitive endpoints
5. Use environment-based settings

---

## 📊 Monitoring

After deployment, monitor your app in Azure Portal:
- Go to App Service → Monitoring → Log stream
- Check Application Insights for performance metrics
- Review error rates and response times

---

## ❌ Troubleshooting

**App won't start?**
```bash
az webapp log tail --resource-group myResourceGroup --name myFastAPIApp
```

**Module not found?**
- Ensure all packages are in `requirements.txt`
- SSH into app: `az webapp create-remote-connection --resource-group myResourceGroup --name myFastAPIApp`

**502 Bad Gateway?**
- Restart app: `az webapp restart --resource-group myResourceGroup --name myFastAPIApp`
- Check if port is set to 8000

---

## 💰 Estimated Costs

- **Free Tier (F1)**: Limited, development only
- **Basic Tier (B1)**: ~$50/month (recommended for production)
- **Standard Tier (S1)**: ~$100/month

---

## 📚 Resources

- [FastAPI Docs](https://fastapi.tiangolo.com/)
- [Azure App Service Docs](https://docs.microsoft.com/azure/app-service/)
- [Full Deployment Guide](AZURE_DEPLOYMENT_GUIDE.md)

---

## 🎯 Next Steps

1. Customize `main.py` with your business logic
2. Add database connection if needed
3. Set up CI/CD pipeline with GitHub Actions
4. Configure custom domain and SSL
5. Set up monitoring and alerts

Enjoy your FastAPI app on Azure! 🎉
