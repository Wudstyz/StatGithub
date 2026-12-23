import Foundation

/// Lecture et écriture de l'historique, avec un seul et même format de date.
enum HistoryFile {
    static func read(_ url: URL) -> AppData? {
        guard let d = try? Data(contentsOf: url) else { return nil }
        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        return try? dec.decode(AppData.self, from: d)
    }

    /// Un fichier présent mais illisible est mis de côté : la prochaine actualisation ne doit pas l'écraser.
    static func readOrSetAside(_ url: URL) -> AppData? {
        if let data = read(url) { return data }
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        let name = "historique-illisible-\(Int(Date().timeIntervalSince1970)).json"
        try? FileManager.default.moveItem(at: url, to: url.deletingLastPathComponent().appendingPathComponent(name))
        return nil
    }

    static func write(_ data: AppData, to url: URL) throws {
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        try enc.encode(data).write(to: url, options: .atomic)
    }
}
