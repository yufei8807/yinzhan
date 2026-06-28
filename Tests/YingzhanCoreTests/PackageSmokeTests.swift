import YingzhanCore

enum PackageSmokeTests {
    static func run() {
        TestSupport.expectEqual(MediaCategory.home.displayName, "首页", "home category label")
    }
}
