import Foundation
import UIKit

enum ProjectStoreError: LocalizedError {
    case invalidImageData
    case projectNotFound

    var errorDescription: String? {
        switch self {
        case .invalidImageData:
            "Unable to save image data."
        case .projectNotFound:
            "Project not found."
        }
    }
}

actor ProjectStore {
    private let fileManager = FileManager.default
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private let projectsDirectory: URL

    init() {
        encoder = JSONEncoder()
        decoder = JSONDecoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601

        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        projectsDirectory = appSupport.appendingPathComponent("Projects", isDirectory: true)

        try? fileManager.createDirectory(at: projectsDirectory, withIntermediateDirectories: true)
    }

    func fetchRecentProjects(limit: Int = 20) throws -> [RetouchProjectSummary] {
        try fileManager.createDirectory(at: projectsDirectory, withIntermediateDirectories: true)

        let folders = try fileManager.contentsOfDirectory(
            at: projectsDirectory,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        )

        var summaries: [RetouchProjectSummary] = []

        for folder in folders {
            let manifestURL = folder.appendingPathComponent("project.json")
            guard fileManager.fileExists(atPath: manifestURL.path) else {
                continue
            }

            let manifestData = try Data(contentsOf: manifestURL)
            let manifest = try decoder.decode(RetouchProjectManifest.self, from: manifestData)

            let previewURL = folder.appendingPathComponent(manifest.previewFilename)
            let previewExists = fileManager.fileExists(atPath: previewURL.path)

            summaries.append(
                RetouchProjectSummary(
                    id: manifest.id,
                    title: manifest.title,
                    updatedAt: manifest.updatedAt,
                    previewURL: previewExists ? previewURL : nil
                )
            )
        }

        return summaries
            .sorted(by: { $0.updatedAt > $1.updatedAt })
            .prefix(limit)
            .map { $0 }
    }

    func saveProject(
        id: UUID?,
        title: String,
        originalImage: UIImage,
        previewImage: UIImage,
        settings: EditorAdjustments,
        strokes: [Stroke],
        textElements: [TextElement],
        shapeElements: [ShapeElement]
    ) throws -> UUID {
        let projectID = id ?? UUID()
        let projectFolder = folderURL(for: projectID)

        try fileManager.createDirectory(at: projectFolder, withIntermediateDirectories: true)

        let manifestURL = projectFolder.appendingPathComponent("project.json")
        let originalFilename = "original.jpg"
        let previewFilename = "preview.jpg"
        let drawingFilename = "draw.strokes.json"

        let originalURL = projectFolder.appendingPathComponent(originalFilename)
        let previewURL = projectFolder.appendingPathComponent(previewFilename)
        let drawingURL = projectFolder.appendingPathComponent(drawingFilename)

        guard let originalData = originalImage.jpegData(compressionQuality: 0.95),
              let previewData = previewImage.jpegData(compressionQuality: 0.82) else {
            throw ProjectStoreError.invalidImageData
        }

        try originalData.write(to: originalURL, options: .atomic)
        try previewData.write(to: previewURL, options: .atomic)

        let drawing = DrawingPayload(strokes: strokes)
        let drawingData = try encoder.encode(drawing)
        try drawingData.write(to: drawingURL, options: .atomic)

        let existingCreatedAt: Date
        if let existingData = try? Data(contentsOf: manifestURL),
           let existingManifest = try? decoder.decode(RetouchProjectManifest.self, from: existingData) {
            existingCreatedAt = existingManifest.createdAt
        } else {
            existingCreatedAt = Date()
        }

        let safeTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let manifest = RetouchProjectManifest(
            id: projectID,
            title: safeTitle.isEmpty ? "Untitled" : safeTitle,
            createdAt: existingCreatedAt,
            updatedAt: Date(),
            originalFilename: originalFilename,
            previewFilename: previewFilename,
            drawingFilename: drawingFilename,
            settings: settings,
            textElements: textElements,
            shapeElements: shapeElements
        )

        let manifestData = try encoder.encode(manifest)
        try manifestData.write(to: manifestURL, options: .atomic)

        return projectID
    }

    func loadProject(id: UUID) throws -> LoadedRetouchProject {
        let folder = folderURL(for: id)
        let manifestURL = folder.appendingPathComponent("project.json")

        guard fileManager.fileExists(atPath: manifestURL.path) else {
            throw ProjectStoreError.projectNotFound
        }

        let manifestData = try Data(contentsOf: manifestURL)
        let manifest = try decoder.decode(RetouchProjectManifest.self, from: manifestData)

        let originalURL = folder.appendingPathComponent(manifest.originalFilename)
        let previewURL = folder.appendingPathComponent(manifest.previewFilename)
        let drawingURL = folder.appendingPathComponent(manifest.drawingFilename)

        let originalData = try Data(contentsOf: originalURL)
        let previewData = try? Data(contentsOf: previewURL)

        let drawing: DrawingPayload
        if let drawingData = try? Data(contentsOf: drawingURL),
           let payload = try? decoder.decode(DrawingPayload.self, from: drawingData) {
            drawing = payload
        } else {
            drawing = DrawingPayload(strokes: [])
        }

        return LoadedRetouchProject(
            manifest: manifest,
            originalImageData: originalData,
            previewImageData: previewData,
            drawing: drawing
        )
    }

    private func folderURL(for id: UUID) -> URL {
        projectsDirectory.appendingPathComponent(id.uuidString, isDirectory: true)
    }
}
