//
//  LocalStoryGenerator.swift
//  Atsparus
//
//  Created by Gytis Bečalis on 11/11/2026.
//


import Foundation
import HuggingFace
import MLXHuggingFace
import MLXLLM
import MLXLMCommon
import Tokenizers

nonisolated enum OfflineModelStatus: Sendable {
    case missing
    case incomplete
    case ready
}

actor LocalStoryGenerator {
    static let shared = LocalStoryGenerator()
    private var model: ModelContainer?
    private var isBusy = false

    func generate(
        prompt: String,
        maxTokens: Int = 640
    ) async throws -> LocalStoryResult {
        #if targetEnvironment(simulator)
        throw GeneratorError.simulator
        #else
        try Task.checkCancellation()
        guard !isBusy else {
            throw GeneratorError.busy
        }

        isBusy = true
        defer { isBusy = false }

        if model == nil {
            let directory = try cachedModelDirectory()
            guard FileManager.default.fileExists(atPath: completionMarker(in: directory).path) else {
                throw GeneratorError.notDownloaded
            }

            model = try await LLMModelFactory.shared.loadContainer(
                from: directory,
                using: #huggingFaceTokenizerLoader()
            )
        }

        try Task.checkCancellation()

        guard let model else {
            throw GeneratorError.notLoaded
        }

        let session = ChatSession(
            model,
            instructions: """
            You write fictional messages for an educational game.
            Follow the supplied scenario and output language exactly.
            """,
            generateParameters: GenerateParameters(
                maxTokens: maxTokens,
                temperature: 0.7,
                topP: 0.9,
                topK: 20
            ),
            additionalContext: [
                "enable_thinking": false
            ]
        )

        let started = Date()

        let response = try await session.respond(to: prompt)

        try Task.checkCancellation()

        let text = response.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        guard !text.isEmpty else {
            throw GeneratorError.emptyResponse
        }

        return LocalStoryResult(
            text: text,
            generationSeconds: Date().timeIntervalSince(started)
        )
        #endif
    }

    func offlineModelStatus() -> OfflineModelStatus {
        guard let directory = try? cachedModelDirectory(),
              FileManager.default.fileExists(atPath: directory.path) else {
            return .missing
        }
        return FileManager.default.fileExists(atPath: completionMarker(in: directory).path)
            ? .ready
            : .incomplete
    }

    func removeDownloadedModel() throws {
        guard !isBusy else { throw GeneratorError.busy }
        let directory = try cachedModelDirectory()
        let files = FileManager.default
        model = nil
        if files.fileExists(atPath: directory.path) {
            try files.removeItem(at: directory)
        }
    }

    private func cachedModelDirectory() throws -> URL {
        try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        .appendingPathComponent(
            "AIModels/Qwen3.5-2B-4bit",
            isDirectory: true
        )
    }

    private func completionMarker(in directory: URL) -> URL {
        directory.appendingPathComponent("download-complete")
    }

    func downloadModel(progress: @escaping @Sendable (Double) -> Void) async throws {
        #if targetEnvironment(simulator)
        throw GeneratorError.simulator
        #else
        try Task.checkCancellation()
        guard !isBusy else { throw GeneratorError.busy }
        isBusy = true
        defer { isBusy = false }

        let files = FileManager.default
        var directory = try cachedModelDirectory()
        let marker = completionMarker(in: directory)

        if !files.fileExists(atPath: marker.path) {
            try files.createDirectory(at: directory, withIntermediateDirectories: true)

            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            try directory.setResourceValues(values)
            _ = try await HubClient().downloadSnapshot(
                of: "mlx-community/Qwen3.5-2B-4bit",
                to: directory,
                matching: [
                    "*.json",
                    "*.jinja",
                    "*.safetensors"
                ],
                progressHandler: { value in
                    progress(value.fractionCompleted)
                }
            )

            try Task.checkCancellation()

            try Data().write(
                to: marker,
                options: .atomic
            )
        }

        progress(1)
        #endif
    }
}

nonisolated enum GeneratorError: LocalizedError {
    case simulator
    case busy
    case notLoaded
    case notDownloaded
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .simulator:
            "Simulatoriuje naudok paruoštą istoriją."

        case .busy:
            "Modelis jau vykdo užduotį."

        case .notLoaded:
            "Nepavyko įkelti modelio."

        case .notDownloaded:
            "Vietinis modelis dar neatsiųstas."

        case .emptyResponse:
            "Modelis negrąžino teksto. Bandyk dar kartą."
        }
    }
}
