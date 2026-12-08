#!/bin/bash

# Script to generate secure random secrets for deployment
# Usage: bash scripts/generate-secrets.sh

echo "🔐 Generating secure secrets for HOPE Platform deployment..."
echo ""
echo "Copy these values to your Render environment variables:"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Generate JWT Secret (32 bytes = 64 hex chars)
JWT_SECRET=$(node -e "console.log(require('crypto').randomBytes(32).toString('hex'))")
echo "JWT_SECRET:"
echo "$JWT_SECRET"
echo ""

# Generate Token Hash Secret (32 bytes = 64 hex chars)
TOKEN_HASH_SECRET=$(node -e "console.log(require('crypto').randomBytes(32).toString('hex'))")
echo "TOKEN_HASH_SECRET:"
echo "$TOKEN_HASH_SECRET"
echo ""

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "⚠️  IMPORTANT: Store these secrets securely!"
echo "   - Never commit them to git"
echo "   - Use different secrets for production and development"
echo "   - Save them in a password manager"
echo ""
echo "✅ Next steps:"
echo "   1. Add these to Render dashboard → Backend API → Environment"
echo "   2. Set up Upstash Redis (visit: https://upstash.com)"
echo "   3. Set up Gmail App Password (visit: https://myaccount.google.com/security)"
echo ""
