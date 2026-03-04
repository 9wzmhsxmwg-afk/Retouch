import Foundation

actor LookRecipeStore {
    private let fileManager = FileManager.default
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private let recipesFileURL: URL

    init() {
        encoder = JSONEncoder()
        decoder = JSONDecoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        decoder.dateDecodingStrategy = .iso8601

        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        let directory = appSupport.appendingPathComponent("LookRecipes", isDirectory: true)
        recipesFileURL = directory.appendingPathComponent("recipes.json")

        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    func fetchRecipes(limit: Int? = nil) throws -> [LookRecipe] {
        var recipes = try loadRecipes()
            .sorted(by: { $0.createdAt > $1.createdAt })

        if let limit {
            recipes = Array(recipes.prefix(max(0, limit)))
        }

        return recipes
    }

    func saveRecipe(name: String, settings: EditorAdjustments) throws -> [LookRecipe] {
        var recipes = try loadRecipes()
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let safeName = trimmed.isEmpty ? nextDefaultName(from: recipes) : trimmed

        let recipe = LookRecipe(name: safeName, settings: settings, createdAt: Date())
        recipes.insert(recipe, at: 0)

        try persist(recipes)
        return recipes.sorted(by: { $0.createdAt > $1.createdAt })
    }

    func deleteRecipe(id: UUID) throws -> [LookRecipe] {
        var recipes = try loadRecipes()
        recipes.removeAll(where: { $0.id == id })

        try persist(recipes)
        return recipes.sorted(by: { $0.createdAt > $1.createdAt })
    }

    private func loadRecipes() throws -> [LookRecipe] {
        guard fileManager.fileExists(atPath: recipesFileURL.path) else {
            return []
        }

        let data = try Data(contentsOf: recipesFileURL)
        return try decoder.decode([LookRecipe].self, from: data)
    }

    private func persist(_ recipes: [LookRecipe]) throws {
        let data = try encoder.encode(recipes)
        try data.write(to: recipesFileURL, options: .atomic)
    }

    private func nextDefaultName(from recipes: [LookRecipe]) -> String {
        let existing = Set(recipes.map { $0.name.lowercased() })
        var index = 1

        while existing.contains("my look \(index)") {
            index += 1
        }

        return "My Look \(index)"
    }
}
