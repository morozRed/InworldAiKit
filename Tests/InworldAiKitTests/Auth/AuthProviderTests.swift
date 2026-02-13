import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import Testing
@testable import InworldAiKit

@Test func basicAuthProviderSetsAuthorizationHeader() {
    var request = URLRequest(url: URL(string: "https://api.inworld.ai")!)

    BasicAuthProvider(base64Credentials: "abc123").apply(to: &request)

    #expect(request.value(forHTTPHeaderField: "Authorization") == "Basic abc123")
}

@Test func bearerAuthProviderSetsAuthorizationHeader() {
    var request = URLRequest(url: URL(string: "https://api.inworld.ai")!)

    BearerAuthProvider(token: "jwt-token").apply(to: &request)

    #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer jwt-token")
}
