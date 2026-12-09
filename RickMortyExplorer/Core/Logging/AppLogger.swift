import OSLog

enum AppLogger {
    static let network = Logger(subsystem: "com.example.rickmortyexplorer", category: "network")
    static let persistence = Logger(subsystem: "com.example.rickmortyexplorer", category: "persistence")
    static let presentation = Logger(subsystem: "com.example.rickmortyexplorer", category: "presentation")
}

