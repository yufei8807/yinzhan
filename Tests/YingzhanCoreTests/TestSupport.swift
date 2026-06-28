enum TestSupport {
    static func expectEqual<T: Equatable>(_ actual: T, _ expected: T, _ name: String) {
        if actual != expected {
            fatalError("Expectation failed for \(name): \(actual) != \(expected)")
        }
    }
}
