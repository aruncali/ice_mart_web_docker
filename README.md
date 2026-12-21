# IceMart – IndiaMART-style ice cream listing (Flask + MySQL)

## Run locally
    python -m venv venv && source venv/bin/activate   # Windows: venv\Scripts\activate
    pip install -r requirements.txt
    mysql -u root -p < schema.sql
    export DB_PASSWORD=yourpassword                   # Windows: set DB_PASSWORD=yourpassword
    python app.py                                     # http://localhost:5000

## Run with Docker (one command)
    docker compose up --build

## API
GET /api/products?q=&flavour=&city=&max_price=&veg=1&sort=low|high|new
GET /api/filters · POST /api/enquiry · GET /health

## Roadmap
1. Docker: done (Dockerfile + compose)
2. AWS: push image to ECR -> run on EC2 or ECS; use RDS MySQL (set DB_HOST to the RDS endpoint)
3. CI/CD: GitHub Actions / Jenkins -> build image -> push ECR -> deploy; use /health as the check
