@main
enum TestRunner {
    static func main() {
        PackageSmokeTests.run()
        FilenameParserTests.run()
        CachePlannerTests.run()
        print("All YingzhanCore tests passed")
    }
}
