# Release Checklist

## 1. Versioning
- Choose semantic version (`MAJOR.MINOR.PATCH`).
- Update changelog for user-facing changes.
- Confirm no unintended public API breakage for non-major releases.

## 2. Validation
- Run test suite:
  - `swift test`
- Verify package builds on supported platforms/toolchains.
- Re-run examples from `README.md` against a valid Inworld environment.

## 3. API and docs review
- Confirm endpoints and models still match current Inworld docs.
- Validate auth guidance (Basic vs JWT) is accurate.
- Ensure any new public symbol has usage documentation.

## 4. Quality checks
- Check retry/error behavior for new endpoints.
- Verify cancellation behavior for async and streaming paths.
- Ensure secrets are not hardcoded in examples/tests.

## 5. Release prep
- Tag release commit.
- Publish release notes with:
  - highlights
  - migration notes
  - known limitations
- Push package tag and verify package index/Xcode resolution.

## 6. Post-release
- Run smoke tests from a clean integration sample app.
- Monitor early adopter feedback and open issues.
- Plan next patch/minor updates.
