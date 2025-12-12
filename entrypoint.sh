#!/bin/sh
set -e

# Build the curl command with required parameters
CURL_CMD="curl --silent -X POST https://api.pushover.net/1/messages.json \
  --header \"Content-Type: application/x-www-form-urlencoded\" \
  --data-urlencode \"user=${INPUT_USER}\" \
  --data-urlencode \"token=${INPUT_TOKEN}\" \
  --data-urlencode \"message=${INPUT_MESSAGE}\""

# Add optional parameters if provided
if [ -n "${INPUT_TITLE}" ]; then
  CURL_CMD="${CURL_CMD} --data-urlencode \"title=${INPUT_TITLE}\""
fi

if [ -n "${INPUT_URL}" ]; then
  CURL_CMD="${CURL_CMD} --data-urlencode \"url=${INPUT_URL}\""
fi

if [ -n "${INPUT_PRIORITY}" ]; then
  CURL_CMD="${CURL_CMD} --data-urlencode \"priority=${INPUT_PRIORITY}\""
fi

if [ -n "${INPUT_DEVICE}" ]; then
  CURL_CMD="${CURL_CMD} --data-urlencode \"device=${INPUT_DEVICE}\""
fi

# Execute the curl command
eval ${CURL_CMD}

echo ""
echo "Pushover notification sent successfully"
