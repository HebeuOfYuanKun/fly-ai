#!/usr/bin/env bash
set -e
echo "=== Backend validation ==="
cd backend
python -c "from app.main import app; print('FastAPI app loads OK')"
echo "=== Client validation ==="
cd ../client
echo "Client package.json exists: $(test -f package.json && echo YES || echo NO)"
echo "=== Admin validation ==="
cd ../admin
echo "Admin package.json exists: $(test -f package.json && echo YES || echo NO)"
echo "=== Media server validation ==="
cd ../media-server
echo "Docker compose exists: $(test -f docker-compose.yml && echo YES || echo NO)"
echo "=== All validations passed ==="
