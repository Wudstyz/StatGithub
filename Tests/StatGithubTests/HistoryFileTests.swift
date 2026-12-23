import XCTest
@testable import StatGithub

final class HistoryFileTests: XCTestCase {
    private var dir: URL!
    private var url: URL { dir.appendingPathComponent("historique.json") }
    override func setUpWithError() throws {
        dir = FileManager.default.temporaryDirectory.appendingPathComponent("statgithub-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }
    override func tearDown() { try? FileManager.default.removeItem(at: dir) }

    private func sample() -> AppData {
        var r = RepoRecord(fullName: "moi/depot", name: "depot", description: nil, language: "Swift", isPrivate: false,
                           htmlURL: "https://github.com/moi/depot", stars: 1, forks: 0, openIssues: 0)
        var s = DayStat(); s.views = 7; s.uniqueViews = 3
        r.daily["2026-01-02"] = s
        var d = AppData(); d.login = "moi"; d.repos[r.fullName] = r; d.lastRefresh = Date(timeIntervalSince1970: 1_780_000_000)
        return d
    }

    func testHistoryIsReadBack() throws {
        try HistoryFile.write(sample(), to: url)
        let d = try XCTUnwrap(HistoryFile.readOrSetAside(url))
        XCTAssertEqual(d.login, "moi")
        XCTAssertEqual(d.lastRefresh, sample().lastRefresh)
        XCTAssertEqual(d.repos["moi/depot"]?.daily["2026-01-02"]?.views, 7)
    }

    func testUnreadableFileIsKept() throws {
        try Data("abîmé".utf8).write(to: url)
        XCTAssertNil(HistoryFile.readOrSetAside(url))
        let files = try FileManager.default.contentsOfDirectory(atPath: dir.path)
        XCTAssertEqual(files.count, 1)
        XCTAssertTrue(files[0].hasPrefix("historique-illisible-"))
    }

    func testMissingFile() { XCTAssertNil(HistoryFile.readOrSetAside(url)) }

    /// STATGITHUB_HISTORIQUE=chemin : relit la copie d'un vrai historique.
    func testRealCopy() throws {
        guard let p = ProcessInfo.processInfo.environment["STATGITHUB_HISTORIQUE"] else { throw XCTSkip("aucune copie fournie") }
        let d = try XCTUnwrap(HistoryFile.read(URL(fileURLWithPath: p)))
        let days = d.repos.values.flatMap(\.daily.keys)
        print("RELU", d.repos.count, "dépôts, du", days.min() ?? "-", "au", days.max() ?? "-")
        XCTAssertFalse(d.repos.isEmpty)
    }
}
