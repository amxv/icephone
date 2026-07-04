# Production readiness notes

## Before enabling outbound calls

Before setting `CALL_EXECUTION_ENABLED=true` in a shared or production environment:

1. Configure exactly one intended outbound provider for the team or assigned number.
2. Add provider credentials and confirm the integration shows as configured.
3. Assign and verify an active outbound phone number.
4. Configure the provider webhook URL to point at `/api/telephony/webhooks/[provider]`.
5. Keep webhook signature validation enabled and leave unsigned webhooks disabled.
6. Place one manual test call and confirm the `calls`, `telephony_calls`, and `telephony_events` rows are created.
7. Confirm recording behavior and retention expectations before enabling campaign queue processing.
8. Only then enable campaign or cron processing for real leads.

## Integration credentials

Team integration credentials are stored in the application database so background processors can run without user interaction. Treat database access as credential access. For shared or production deployments, restrict database access tightly and consider app-level encryption before onboarding real provider keys.

## Webhook replay protection

Provider webhook signatures are required outside local development. Telnyx webhooks are also checked against the signed timestamp to reduce replay risk. The default timestamp tolerance is 600 seconds.
