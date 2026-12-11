#!/usr/bin/env bash

API_BASE_URL="${BASE_URL:-http://localhost:8000}/api"

failed=0

CREATED_VENUE_ID=""
EVENT_VENUE_ID=""
CREATED_EVENT_ID=""

fail() {
    echo "$1" >&2
    failed=1
}

#login
echo "Testing invalid login"

response=$(curl -s -H "Accept: application/json" \
    -w "\n%{http_code}" -X POST \
    -H "Content-Type: application/json" \
    -d '{"email":"demo@example.com","password":"wrong-password"}' \
    "$API_BASE_URL/login")

http_code=$(echo "$response" | tail -n1)

if [[ "$http_code" == "401" ]]; then
    echo "PASS: Invalid login"
else
    fail "FAIL: Invalid login"
    echo "HTTP Status: $http_code"
    exit 1
fi

echo "Testing valid login"

response=$(curl -s -H "Accept: application/json" \
    -w "\n%{http_code}" -X POST \
    -H "Content-Type: application/json" \
    -d '{"email":"demo@example.com","password":"demo1234"}' \
    "$API_BASE_URL/login")

http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')

TOKEN=$(echo "$body" | grep -o '"token":"[^"]*"' | cut -d '"' -f4)

if [[ "$http_code" == "200" ]] && [[ -n "$TOKEN" ]]; then
    echo "PASS: Valid login"
else
    fail "FAIL: Valid login"
    echo "HTTP Status: $http_code"
    exit 1
fi


#Create and revoke a second token
#Keep other TOKEN active
echo "Testing login for token revocation"

response=$(curl -s -H "Accept: application/json" \
    -w "\n%{http_code}" -X POST \
    -H "Content-Type: application/json" \
    -d '{"email":"demo@example.com","password":"demo1234"}' \
    "$API_BASE_URL/login")

http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')

REVOKED_TOKEN=$(echo "$body" | grep -o '"token":"[^"]*"' | cut -d '"' -f4)

if [[ "$http_code" == "200" ]] && [[ -n "$REVOKED_TOKEN" ]] && [[ "$REVOKED_TOKEN" != "$TOKEN" ]]; then
    echo "PASS: Login for token revocation"
else
    fail "FAIL: Login for token revocation"
    echo "HTTP Status: $http_code"
    exit 1
fi

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X POST \
    -H "Authorization: Bearer $REVOKED_TOKEN" \
    "$API_BASE_URL/logout")

http_code=$(echo "$response" | tail -n1)

if [[ "$http_code" == "200" ]]; then
    echo "PASS: Logout for token revocation"
else
    fail "FAIL: Logout for token revocation"
    echo "HTTP Status: $http_code"
    exit 1
fi


#GET /venues
echo "Testing GET /venues"

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" "$API_BASE_URL/venues")

http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')

if [[ "$http_code" == "200" ]] && echo "$body" | grep -q '^\['; then
    echo "PASS: GET /venues"
else
    fail "FAIL: GET /venues"
    echo "HTTP Status: $http_code"
    echo "Response: $body"
fi



#POST /venues
echo "Testing POST /venues"

new_venue_json='{
    "name": "CURL Test Venue",
    "address": "123 Testing Street",
    "capacity": 100
}'

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X POST \
    -H "Content-Type: application/json" \
    -d "$new_venue_json" \
    "$API_BASE_URL/venues")

http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')

if [[ "$http_code" == "201" ]] && echo "$body" | grep -q '"id":[0-9][0-9]*'; then

    CREATED_VENUE_ID=$(echo "$body" | grep -o '"id":[0-9][0-9]*' | grep -o '[0-9][0-9]*')

    echo "PASS: POST /venues"
    echo "Created venue ID: $CREATED_VENUE_ID"
else
    fail "FAIL: POST /venues"
    echo "HTTP Status: $http_code"
    echo "Response: $body"
fi


#Invalid POST /venues
echo "Testing POST /venues with invalid data"

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X POST \
    -H "Content-Type: application/json" \
    -d '{}' \
    "$API_BASE_URL/venues")

http_code=$(echo "$response" | tail -n1)

if [[ "$http_code" == "422" ]]; then
    echo "PASS: POST /venues with invalid data"
else
    fail "FAIL: POST /venues with invalid data"
    echo "HTTP Status: $http_code"
fi


#GET /venues/{id}
echo "Testing GET /venues/{id}"

if [[ -n "$CREATED_VENUE_ID" ]]; then

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" \
        "$API_BASE_URL/venues/$CREATED_VENUE_ID")

    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | sed '$d')

    if [[ "$http_code" == "200" ]] &&
       echo "$body" | grep -q "\"id\": *$CREATED_VENUE_ID," &&
       echo "$body" | grep -q '"name": *"CURL Test Venue"'; then

        echo "PASS: GET /venues/$CREATED_VENUE_ID"
    else
        fail "FAIL: GET /venues/$CREATED_VENUE_ID"
        echo "HTTP Status: $http_code"
        echo "Response: $body"
    fi

else
    echo "SKIP: GET /venues/{id} - No venue ID available"
fi



#PUT /venues/{id}
echo "Testing PUT /venues/{id}"

if [[ -n "$CREATED_VENUE_ID" ]]; then

    updated_venue_json='{
        "name": "Updated CURL Test Venue",
        "address": "456 Updated Street",
        "capacity": 250
    }'

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X PUT \
        -H "Content-Type: application/json" \
        -d "$updated_venue_json" \
        "$API_BASE_URL/venues/$CREATED_VENUE_ID")

    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | sed '$d')

    if [[ "$http_code" == "200" ]] &&
       echo "$body" | grep -q '"name": *"Updated CURL Test Venue"'; then

        verify_response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" \
            "$API_BASE_URL/venues/$CREATED_VENUE_ID")

        verify_code=$(echo "$verify_response" | tail -n1)
        verify_body=$(echo "$verify_response" | sed '$d')

        if [[ "$verify_code" == "200" ]] &&
           echo "$verify_body" | grep -q '"name": *"Updated CURL Test Venue"' &&
           echo "$verify_body" | grep -q '"capacity": *250'; then

            echo "PASS: PUT /venues/$CREATED_VENUE_ID"
        else
            fail "FAIL: PUT /venues - Changes not saved"
        fi

    else
        fail "FAIL: PUT /venues/$CREATED_VENUE_ID"
        echo "HTTP Status: $http_code"
        echo "Response: $body"
    fi

else
    echo "SKIP: PUT /venues/{id} - No venue ID available"
fi


#Invalid PUT /venues/{id}
if [[ -n "$CREATED_VENUE_ID" ]]; then

    echo "Testing PUT /venues/{id} with invalid data"

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X PUT \
        -H "Content-Type: application/json" \
        -d '{}' \
        "$API_BASE_URL/venues/$CREATED_VENUE_ID")

    http_code=$(echo "$response" | tail -n1)

    if [[ "$http_code" == "422" ]]; then
        echo "PASS: PUT /venues/{id} with invalid data"
    else
        fail "FAIL: PUT /venues/{id} with invalid data"
        echo "HTTP Status: $http_code"
    fi

else
    echo "SKIP: Invalid PUT /venues/{id} - No ID available"
fi


#DELETE /venues/{id}
echo "Testing DELETE /venues/{id}"

if [[ -n "$CREATED_VENUE_ID" ]]; then

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X DELETE \
        "$API_BASE_URL/venues/$CREATED_VENUE_ID")

    http_code=$(echo "$response" | tail -n1)

    if [[ "$http_code" == "401" ]]; then
        echo "PASS: DELETE without token"
    else
        fail "FAIL: DELETE without token"
    fi

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X DELETE \
        -H "Authorization: Bearer wrong-token" \
        "$API_BASE_URL/venues/$CREATED_VENUE_ID")

    http_code=$(echo "$response" | tail -n1)

    if [[ "$http_code" == "401" ]]; then
        echo "PASS: DELETE with invalid token"
    else
        fail "FAIL: DELETE with invalid token"
    fi


    echo "Testing DELETE /venues/{id} with revoked token"

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X DELETE \
        -H "Authorization: Bearer $REVOKED_TOKEN" \
        "$API_BASE_URL/venues/$CREATED_VENUE_ID")

    http_code=$(echo "$response" | tail -n1)

    if [[ "$http_code" == "401" ]]; then
        echo "PASS: DELETE /venues/{id} with revoked token"
    else
        fail "FAIL: DELETE /venues/{id} with revoked token"
        echo "HTTP Status: $http_code"
    fi


    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X DELETE \
        -H "Authorization: Bearer $TOKEN" \
        "$API_BASE_URL/venues/$CREATED_VENUE_ID")

    http_code=$(echo "$response" | tail -n1)

    if [[ "$http_code" == "200" ]]; then

        verify_response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" \
            "$API_BASE_URL/venues/$CREATED_VENUE_ID")

        verify_code=$(echo "$verify_response" | tail -n1)

        if [[ "$verify_code" == "404" ]]; then
            echo "PASS: DELETE /venues/$CREATED_VENUE_ID"
        else
            fail "FAIL: Venue was not deleted"
        fi

    else
        fail "FAIL: DELETE with valid token"
        echo "HTTP Status: $http_code"
    fi

else
    echo "SKIP: DELETE /venues/{id} - No venue ID available"
fi




#Create venue for Events test
echo "Creating venue for Events tests"

event_venue_json='{
    "name": "Event Test Venue",
    "address": "789 Event Testing Street",
    "capacity": 100
}'

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X POST \
    -H "Content-Type: application/json" \
    -d "$event_venue_json" \
    "$API_BASE_URL/venues")

http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')

if [[ "$http_code" == "201" ]] && echo "$body" | grep -q '"id":[0-9][0-9]*'; then
    EVENT_VENUE_ID=$(echo "$body" | grep -o '"id":[0-9][0-9]*' | grep -o '[0-9][0-9]*')
    echo "Created venue for Events: $EVENT_VENUE_ID"
else
    fail "FAIL: Could not create venue for Events tests"
    echo "HTTP Status: $http_code"
    echo "Response: $body"
    exit 1
fi





#GET /events
echo "Testing GET /events"

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" "$API_BASE_URL/events")

http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')

if [[ "$http_code" == "200" ]] && echo "$body" | grep -q '^\['; then
    echo "PASS: GET /events"
else
    fail "FAIL: GET /events"
    echo "HTTP Status: $http_code"
    echo "Response: $body"
fi



#POST /events
echo "Testing POST /events"

new_event_json="{
    \"name\": \"CURL Test Event\",
    \"description\": \"Created by test_curl.sh\",
    \"event_date\": \"2026-12-10 10:00:00\",
    \"venue_id\": $EVENT_VENUE_ID
}"

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X POST \
    -H "Content-Type: application/json" \
    -d "$new_event_json" \
    "$API_BASE_URL/events")

http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | sed '$d')

if [[ "$http_code" == "201" ]] && echo "$body" | grep -q '"id":[0-9][0-9]*'; then

    CREATED_EVENT_ID=$(echo "$body" | grep -o '"id":[0-9][0-9]*' | grep -o '[0-9][0-9]*')

    echo "PASS: POST /events"
    echo "Created event ID: $CREATED_EVENT_ID"
else
    fail "FAIL: POST /events"
    echo "HTTP Status: $http_code"
    echo "Response: $body"
fi


#Invalid POST /events
echo "Testing POST /events with invalid data"

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X POST \
    -H "Content-Type: application/json" \
    -d '{}' \
    "$API_BASE_URL/events")

http_code=$(echo "$response" | tail -n1)

if [[ "$http_code" == "422" ]]; then
    echo "PASS: POST /events with invalid data"
else
    fail "FAIL: POST /events with invalid data"
    echo "HTTP Status: $http_code"
fi


#GET /events/{id}
echo "Testing GET /events/{id}"

if [[ -n "$CREATED_EVENT_ID" ]]; then

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" \
        "$API_BASE_URL/events/$CREATED_EVENT_ID")

    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | sed '$d')

    if [[ "$http_code" == "200" ]] &&
       echo "$body" | grep -q "\"id\": *$CREATED_EVENT_ID," &&
       echo "$body" | grep -q '"name": *"CURL Test Event"'; then

        echo "PASS: GET /events/$CREATED_EVENT_ID"
    else
        fail "FAIL: GET /events/$CREATED_EVENT_ID"
        echo "HTTP Status: $http_code"
        echo "Response: $body"
    fi

else
    echo "SKIP: GET /events/{id} - No event ID available"
fi



#PUT /events/{id}
echo "Testing PUT /events/{id}"

if [[ -n "$CREATED_EVENT_ID" ]]; then

    updated_event_json="{
        \"name\": \"Updated CURL Test Event\",
        \"description\": \"Updated by test_curl.sh\",
        \"event_date\": \"2026-12-15 14:00:00\",
        \"venue_id\": $EVENT_VENUE_ID
    }"

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X PUT \
        -H "Content-Type: application/json" \
        -d "$updated_event_json" \
        "$API_BASE_URL/events/$CREATED_EVENT_ID")

    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | sed '$d')

    if [[ "$http_code" == "200" ]] &&
       echo "$body" | grep -q '"name": *"Updated CURL Test Event"'; then

        verify_response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" \
            "$API_BASE_URL/events/$CREATED_EVENT_ID")

        verify_code=$(echo "$verify_response" | tail -n1)
        verify_body=$(echo "$verify_response" | sed '$d')

        if [[ "$verify_code" == "200" ]] &&
           echo "$verify_body" | grep -q '"name": *"Updated CURL Test Event"'; then
            echo "PASS: PUT /events/$CREATED_EVENT_ID"
        else
            fail "FAIL: PUT /events - Changes not saved"
        fi

    else
        fail "FAIL: PUT /events/$CREATED_EVENT_ID"
        echo "HTTP Status: $http_code"
        echo "Response: $body"
    fi

else
    echo "SKIP: PUT /events/{id} - No event ID available"
fi


#Invalid PUT /events/{id}
if [[ -n "$CREATED_EVENT_ID" ]]; then

    echo "Testing PUT /events/{id} with invalid data"

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X PUT \
        -H "Content-Type: application/json" \
        -d '{}' \
        "$API_BASE_URL/events/$CREATED_EVENT_ID")

    http_code=$(echo "$response" | tail -n1)

    if [[ "$http_code" == "422" ]]; then
        echo "PASS: PUT /events/{id} with invalid data"
    else
        fail "FAIL: PUT /events/{id} with invalid data"
        echo "HTTP Status: $http_code"
    fi

else
    echo "SKIP: Invalid PUT /events/{id} - No ID available"
fi


#DELETE /events/{id}
echo "Testing DELETE /events/{id}"

if [[ -n "$CREATED_EVENT_ID" ]]; then

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X DELETE \
        "$API_BASE_URL/events/$CREATED_EVENT_ID")

    http_code=$(echo "$response" | tail -n1)

    if [[ "$http_code" == "401" ]]; then
        echo "PASS: DELETE without token"
    else
        fail "FAIL: DELETE without token"
    fi

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X DELETE \
        -H "Authorization: Bearer wrong-token" \
        "$API_BASE_URL/events/$CREATED_EVENT_ID")

    http_code=$(echo "$response" | tail -n1)

    if [[ "$http_code" == "401" ]]; then
        echo "PASS: DELETE with invalid token"
    else
        fail "FAIL: DELETE with invalid token"
    fi


    echo "Testing DELETE /events/{id} with revoked token"

    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X DELETE \
        -H "Authorization: Bearer $REVOKED_TOKEN" \
        "$API_BASE_URL/events/$CREATED_EVENT_ID")

    http_code=$(echo "$response" | tail -n1)

    if [[ "$http_code" == "401" ]]; then
        echo "PASS: DELETE /events/{id} with revoked token"
    else
        fail "FAIL: DELETE /events/{id} with revoked token"
        echo "HTTP Status: $http_code"
    fi


    response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X DELETE \
        -H "Authorization: Bearer $TOKEN" \
        "$API_BASE_URL/events/$CREATED_EVENT_ID")

    http_code=$(echo "$response" | tail -n1)

    if [[ "$http_code" == "200" ]]; then

        verify_response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" \
            "$API_BASE_URL/events/$CREATED_EVENT_ID")

        verify_code=$(echo "$verify_response" | tail -n1)

        if [[ "$verify_code" == "404" ]]; then
            echo "PASS: DELETE /events/$CREATED_EVENT_ID"
        else
            fail "FAIL: Event was not deleted"
        fi

    else
        fail "FAIL: DELETE with valid token"
        echo "HTTP Status: $http_code"
    fi

else
    echo "SKIP: DELETE /events/{id} - No event ID available"
fi



# Delete new venue
echo "Cleaning up Events test venue"

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X DELETE \
    -H "Authorization: Bearer $TOKEN" \
    "$API_BASE_URL/venues/$EVENT_VENUE_ID")

http_code=$(echo "$response" | tail -n1)

if [[ "$http_code" == "200" ]]; then
    echo "Cleanup complete: Deleted venue $EVENT_VENUE_ID"
    verify_response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" \
        "$API_BASE_URL/venues/$EVENT_VENUE_ID")

    verify_code=$(echo "$verify_response" | tail -n1)

    if [[ "$verify_code" == "404" ]]; then
        echo "PASS: Events test venue cleanup"
    else
        fail "FAIL: Events test venue cleanup"
        echo "HTTP Status: $verify_code"
    fi
else
    fail "FAIL: Could not delete Events test venue"
    echo "HTTP Status: $http_code"
fi


#logout without token
echo "Testing POST /logout without token"

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X POST \
    "$API_BASE_URL/logout")

http_code=$(echo "$response" | tail -n1)

if [[ "$http_code" == "401" ]]; then
    echo "PASS: POST /logout without token"
else
    fail "FAIL: POST /logout without token"
    echo "HTTP Status: $http_code"
fi


#logout with invalid token
echo "Testing POST /logout with invalid token"

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X POST \
    -H "Authorization: Bearer wrong-token" \
    "$API_BASE_URL/logout")

http_code=$(echo "$response" | tail -n1)

if [[ "$http_code" == "401" ]]; then
    echo "PASS: POST /logout with invalid token"
else
    fail "FAIL: POST /logout with invalid token"
    echo "HTTP Status: $http_code"
fi


#logout
echo "Testing logout"

response=$(curl -s -H "Accept: application/json" \
    -w "\n%{http_code}" -X POST \
    -H "Authorization: Bearer $TOKEN" \
    "$API_BASE_URL/logout")

http_code=$(echo "$response" | tail -n1)

if [[ "$http_code" == "200" ]]; then
    echo "PASS: Logout"
else
    fail "FAIL: Logout"
    echo "HTTP Status: $http_code"
    exit 1
fi


#logout with revoked token
echo "Testing POST /logout with revoked token"

response=$(curl -s -H "Accept: application/json" -w "\n%{http_code}" -X POST \
    -H "Authorization: Bearer $TOKEN" \
    "$API_BASE_URL/logout")

http_code=$(echo "$response" | tail -n1)

if [[ "$http_code" == "401" ]]; then
    echo "PASS: POST /logout with revoked token"
else
    fail "FAIL: POST /logout with revoked token"
    echo "HTTP Status: $http_code"
fi


exit "$failed"