#!/usr/bin/env bash
#
# Unless explicitly stated otherwise all files in this repository are licensed under the Apache License Version 2.0.
# This product includes software developed at Datadog (https://www.datadoghq.com/).
# Copyright 2016-Present Datadog, Inc.
#

client_token=$DD_CLIENT_TOKEN
application_id=$DD_APPLICATION_ID

if [ "$1" = "--staging" ]; then
    client_token=$DD_CLIENT_TOKEN_STAGING
    application_id=$DD_APPLICATION_ID_STAGING
fi

tee ./.env > /dev/null << END
# Edit this file with your Datadog client token, environment and application id
DD_CLIENT_TOKEN=$client_token
DD_APPLICATION_ID=$application_id
DD_ENV=prod
SHOPIST_ENDPOINT=shopist.io
END