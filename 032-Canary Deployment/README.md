# Canary Deployment

A practical Flutter demonstration of progressive **feature rollout** using stable company-based cohorts. This is complementary to Canary Deployment, not a replacement for infrastructure or store-level version routing.

## Run the example

1. Create a Flutter project: `flutter create canary_demo`.
2. In that project, run `flutter pub add crypto`.
3. Replace `lib/main.dart` with [canary_deployment.dart](canary_deployment.dart).
4. Run `flutter run`.

Change the rollout percentage or company ID. The same company remains in the same bucket for the same rollout key; increasing the percentage retains earlier cohorts. Enable the kill switch to return to the stable feature. Both implementations must already exist in the installed binary.

## Production considerations

- Android: Google Play Staged Rollout for app updates. Halting does not downgrade installed apps.
- iOS: Apple Phased Release for automatic updates. Manual updates remain available.
- Web: route users to versioned builds consistently; keep assets and API schemas compatible.
- ERP: use a trusted company identifier from authenticated server context. Feature flags are not authorization. Enforce access on the server.
- Remote Config: supply validated rollout settings, safe defaults, a kill switch, and monitoring. This demo uses local controls rather than a live service.
- Monitor crash/error rates, latency, and business KPIs; halt or roll back when agreed thresholds are exceeded. Avoid changing features in the middle of critical transactions.

## References

- [Google Play Staged Rollout](https://support.google.com/googleplay/android-developer/answer/6346149)
- [Apple Phased Release](https://developer.apple.com/help/app-store-connect/update-your-app/release-a-version-update-in-phases/)
- [Firebase Remote Config for Flutter](https://firebase.google.com/docs/remote-config/flutter/get-started)
- [Cloudflare Gradual Deployments](https://developers.cloudflare.com/workers/versions-and-deployments/gradual-deployments/)

By Ahmed Hussein — Senior Flutter Developer.
