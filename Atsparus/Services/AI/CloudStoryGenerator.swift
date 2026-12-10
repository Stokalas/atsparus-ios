import FirebaseAuth
import FirebaseFunctions

@MainActor
enum CloudStoryGenerator {
    private struct Request: Encodable {
        let pattern: String
    }

    private struct Response: Decodable {
        let text: String
    }

    static func generate(for pattern: PracticePattern) async throws -> String? {
        guard let user = Auth.auth().currentUser, !user.isAnonymous else { return nil }

        var callable = Functions.functions(region: "europe-west1").httpsCallable(
            "generatePracticeStory",
            requestAs: Request.self,
            responseAs: Response.self
        )
        callable.timeoutInterval = 22
        return try await callable.call(Request(pattern: pattern.rawValue)).text
    }
}
