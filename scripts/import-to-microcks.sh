#!/usr/bin/env bash
set -euo pipefail

MICROCKS_URL="${MICROCKS_URL:-http://localhost:${MICROCKS_HTTP_PORT:-8585}}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "=== mobile.de Seller API — Microcks Import ==="
echo "Microcks URL: $MICROCKS_URL"
echo ""

echo "Waiting for Microcks to be ready..."
until curl -sf "${MICROCKS_URL}/api/health" > /dev/null 2>&1; do
  printf "."
  sleep 2
done
echo " ready!"
echo ""

echo "Importing OpenAPI spec..."
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "${MICROCKS_URL}/api/artifact/upload" \
  -F "file=@${PROJECT_DIR}/api/mobile-de-seller-api.yaml" \
  -F "mainArtifact=true")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then
  echo " ✓ OpenAPI spec imported (HTTP $HTTP_CODE)"
  echo "   Artifact: $BODY"
else
  echo " ✗ Failed to import OpenAPI spec (HTTP $HTTP_CODE)"
  echo "   $BODY"
  exit 1
fi

echo ""
echo "Importing Postman collection..."
RESPONSE=$(curl -s -w "\n%{http_code}" -X POST "${MICROCKS_URL}/api/artifact/upload" \
  -F "file=@${PROJECT_DIR}/postman/mobile-de-seller-api.postman_collection.json" \
  -F "mainArtifact=false")

HTTP_CODE=$(echo "$RESPONSE" | tail -1)
BODY=$(echo "$RESPONSE" | sed '$d')

if [ "$HTTP_CODE" -ge 200 ] && [ "$HTTP_CODE" -lt 300 ]; then
  echo " ✓ Postman collection imported (HTTP $HTTP_CODE)"
  echo "   Artifact: $BODY"
else
  echo " ✗ Failed to import Postman collection (HTTP $HTTP_CODE)"
  echo "   $BODY"
  exit 1
fi

echo ""
echo "=== Import complete ==="
echo ""
echo "Microcks UI:  ${MICROCKS_URL}"
echo "Mock base URL: ${MICROCKS_URL}/rest/mobile.de+Seller+API/1.0.0"
echo ""

BASE="${MICROCKS_URL}/rest/mobile.de+Seller+API/1.0.0"

echo "=== Test commands ==="
echo ""
echo "# ── Sellers ──"
echo "curl '$BASE/sellers'"
echo "curl '$BASE/sellers/12345'"
echo "curl '$BASE/sellers/67890'"
echo "curl '$BASE/sellers/12345/feature-settings'"
echo "curl '$BASE/sellers/12345/multi-locations'"
echo ""
echo "# ── Contacts ──"
echo "curl '$BASE/sellers/12345/individual-contacts'"
echo "curl -X POST -H 'Content-Type: application/vnd.de.mobile.api+json' \\"
echo "  -d '{\"salutation\":\"MALE\",\"firstName\":\"Klaus\",\"lastName\":\"Hoffmann\",\"email\":\"klaus@example.com\"}' \\"
echo "  '$BASE/sellers/12345/individual-contacts'"
echo ""
echo "# ── Ads ──"
echo "curl '$BASE/sellers/12345/ads'"
echo "curl '$BASE/sellers/12345/ads/100001'   # → BMW 320d xDrive"
echo "curl '$BASE/sellers/12345/ads/100002'   # → Tesla Model 3"
echo "curl '$BASE/sellers/12345/ads/100003'   # → BMW Motorrad"
echo ""
echo "# ── Create Ad (dynamic response) ──"
echo "curl -X POST -H 'Content-Type: application/vnd.de.mobile.api+json' \\"
echo "  -d '{\"vehicleClass\":\"Car\",\"category\":\"Saloon\",\"make\":\"Audi\",\"model\":\"A4\",\"condition\":\"USED\",\"fuel\":\"DIESEL\",\"gearbox\":\"AUTOMATIC_GEAR\",\"price\":\"34900\",\"mileage\":42000,\"power\":150}' \\"
echo "  '$BASE/sellers/12345/ads'"
echo ""
echo "# ── Update / Delete ──"
echo "curl -X PUT -H 'Content-Type: application/vnd.de.mobile.api+json' \\"
echo "  -d '{\"vehicleClass\":\"Car\",\"category\":\"Saloon\",\"make\":\"BMW\",\"model\":\"320d\",\"condition\":\"USED\",\"fuel\":\"DIESEL\",\"gearbox\":\"AUTOMATIC_GEAR\",\"price\":\"27500\"}' \\"
echo "  '$BASE/sellers/12345/ads/100001'"
echo "curl -X DELETE '$BASE/sellers/12345/ads/100001'"
echo ""
echo "# ── Images ──"
echo "curl '$BASE/sellers/12345/ads/100001/images'"
echo ""
echo "# ── Auto Panorama ──"
echo "curl '$BASE/sellers/12345/ads/100001/auto-panorama/interior'"
echo "curl '$BASE/sellers/12345/ads/100001/auto-panorama/exterior'"
echo ""
echo "# ── Price Rating & Statistics ──"
echo "curl '$BASE/sellers/12345/ads/100001/price-rating'"
echo "curl '$BASE/sellers/12345/ads/100001/statistic'"
echo ""
echo "# ── Quality Check ──"
echo "curl '$BASE/sellers/12345/ads/quality-check'"
echo "curl '$BASE/sellers/12345/ads/100001/quality-check'"
echo ""
echo "# ── Leasing ──"
echo "curl '$BASE/sellers/12345/ads/100001/leasing'"
echo ""
echo "# ── Direct Offer ──"
echo "curl '$BASE/sellers/12345/ads/100001/direct-offer'"
echo ""
echo "# ── Ratings ──"
echo "curl '$BASE/sellers/12345/rating/overview'"
echo "curl '$BASE/sellers/12345/rating/ratings'"
echo "curl '$BASE/sellers/12345/rating/invites'"
echo ""
echo "# ── Account ──"
echo "curl '$BASE/sellers/12345/self-upload-account'"
