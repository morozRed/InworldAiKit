# InworldAiKit Architecture

## Status
- Date: February 13, 2026
- Stage: Pre-implementation architecture (v1)

## Goals
- Provide a Swift-native SDK for Inworld APIs using modern concurrency (`async/await`).
- Offer a strongly typed, testable, and extensible client architecture.
- Keep authentication secure and ergonomic for both server and client-side usage patterns.

## Non-Goals (v1)
- STT endpoints (explicitly excluded due to expected deprecation).
- Full cross-platform media abstraction beyond initial TTS handling.
- Automatic token minting backend for JWT (SDK accepts tokens; does not run auth server).

## v1 Scope
- LLM API
  - Chat completion endpoint (`completeChat`)
- Voice API
  - List voices
  - Get voice details
- TTS API
  - REST-based synthesis support in v1
  - WebSocket streaming support in phased follow-up (still part of v1 roadmap)

## High-Level Package Structure

```text
Sources/InworldAiKit/
  Core/
    InworldClient.swift
    InworldConfiguration.swift
  Auth/
    InworldAuthProvider.swift
    BasicAuthProvider.swift
    BearerAuthProvider.swift
  Transport/
    HTTPClient.swift
    URLSessionHTTPClient.swift
    RequestBuilder.swift
    RetryPolicy.swift
  Errors/
    InworldError.swift
  Models/
    Common/
    LLM/
    Voice/
    TTS/
  Services/
    LLMService.swift
    VoiceService.swift
    TTSService.swift
  Streaming/ (phase 2+ for v1)
    TTSWebSocketSession.swift
```

## Public API Design

### Client entry point
- `InworldClient` owns shared configuration and exposes grouped services:
  - `client.llm`
  - `client.voice`
  - `client.tts`

### Configuration
- `InworldConfiguration`
  - `baseURL` (default `https://api.inworld.ai`)
  - `authProvider` (basic or bearer)
  - `timeout`
  - `retryPolicy`
  - optional hooks (logging/telemetry)

### Authentication
- `InworldAuthProvider` protocol applies authorization headers.
- Built-in providers:
  - `BasicAuthProvider(base64Credentials:)`
  - `BearerAuthProvider(token:)`
- Security requirement:
  - Do not embed long-lived Basic credentials in distributed client apps.
  - Use backend-issued JWT for client-side builds.

### Concurrency model
- All service methods use `async throws`.
- Streaming APIs expose `AsyncThrowingStream` when added.
- Cancellation propagates to transport/session layer.

## Request/Response and Error Handling

### Modeling
- Strongly typed `Codable` request/response DTOs per API group.
- Shared common models for metadata and usage fields.

### Error normalization
- Map transport and API failures into `InworldError` with:
  - `kind` (network, decoding, server, unauthorized, rateLimited, etc.)
  - `httpStatus`
  - `code` (API error code when present)
  - `message`
  - `requestId` (if returned)
  - underlying error for diagnostics

### Retries
- Retry only idempotent/eligible requests.
- Use bounded exponential backoff with jitter.
- Respect explicit rate-limit signals when available.

## Service Boundaries

### LLMService
- Primary method for chat completion.
- Input models should support system/user/assistant role structures.
- Output model includes completion text and structured metadata where available.

### VoiceService
- `listVoices(...)`
- `getVoice(id: ...)`
- Write operations (clone/update/delete) can be added after read paths stabilize.

### TTSService
- Non-streaming synthesis first (REST).
- Add WebSocket streaming/session APIs in follow-up phase.
- Design for future output formats and chunked audio delivery.

## Phased Delivery Plan

### Phase 0: Foundation Spec
- Finalize architecture doc (this file).
- Define coding conventions and naming.
- Create endpoint/model inventory from docs.

### Phase 1: Core Infrastructure
- Implement configuration, auth providers, HTTP transport abstraction.
- Implement error normalization and retry policy.
- Add unit tests for auth headers, request building, retries, and error mapping.

### Phase 2: First Functional APIs
- Implement `VoiceService` read endpoints.
- Implement `LLMService` chat completion endpoint.
- Add fixture-driven decoding tests and mocked transport integration tests.

### Phase 3: TTS Baseline
- Implement REST TTS synthesis.
- Validate response/audio handling and content-type behavior.
- Add integration-style tests with canned responses.

### Phase 4: Streaming
- Implement TTS WebSocket streaming session API.
- Add cancellation, reconnection strategy (if needed), and lifecycle state tests.

### Phase 5: Release Readiness
- Add end-to-end examples.
- Add docs quickstart + authentication guidance.
- Finalize semantic versioning and release checklist.

## Testing Strategy
- Unit tests
  - Encoding/decoding
  - Auth provider header injection
  - Retry behavior and timeout propagation
  - Error normalization
- Integration-style tests (mocked transport)
  - Service contract behavior
  - Endpoint path/method/header correctness
- Optional live smoke tests
  - Guarded by env vars (e.g., `INWORLD_API_KEY`)
  - Excluded from default CI runs
- Streaming tests
  - Concurrency/cancellation and resource cleanup

## CI and Quality Gates
- Run `swift test` on supported targets.
- Add formatting/lint checks once tooling is selected.
- Ensure public API review before release tag.
- Require docs updates for public API changes.

## Documentation Plan
- `README.md`
  - Installation
  - Quickstart
  - Auth patterns (Basic vs JWT)
- Per-service docs
  - LLM examples
  - Voice examples
  - TTS examples (REST first, streaming later)
- Migration notes for breaking changes.

## Open Decisions
- Supported Swift toolchain and minimum platform versions.
- Final retry defaults (max attempts, backoff base/cap).
- Logging/telemetry hook API shape.
- Timing for Voice write endpoints in v1.x.

## Source References
- Inworld API introduction and authentication docs
- LLM chat completion reference
- Voice list/get references
- TTS synthesis (including WebSocket streaming reference)
