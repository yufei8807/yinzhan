@main
enum TestRunner {
    static func main() {
        PackageSmokeTests.run()
        FilenameParserTests.run()
        print("All YingzhanCore tests passed")
    }
}
