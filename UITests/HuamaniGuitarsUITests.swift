import XCTest

final class HuamaniGuitarsUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    func testLiveSiteLoadsAndRendersCleanlyInWKWebView() throws {
        let app = XCUIApplication()
        app.launch()

        let webView = app.webViews["huamaniWebView"]
        XCTAssertTrue(webView.waitForExistence(timeout: 10), "WKWebView should exist")

        // Wait for live https://www.huamaniguitars.com/ React hero button to render
        let inspectFlagship = webView.buttons["Ver Serie HG PSM"]
        let exploreCatalog = webView.links["Explorar Catálogo"]
        let loadedHero = inspectFlagship.waitForExistence(timeout: 25) || exploreCatalog.waitForExistence(timeout: 5)
        XCTAssertTrue(loadedHero, "Live HuamaniGuitars site must render hero CTA in WKWebView")
        XCTAssertFalse(app.staticTexts["huamaniErrorTitle"].exists, "Error overlay must not be displayed")
        captureScreenshot(app: app, name: "01_LiveSite_Hero")

        // Open flagship instrument modal ("Ver Serie HG PSM")
        if inspectFlagship.exists && inspectFlagship.isHittable {
            inspectFlagship.tap()
            sleep(2)
            captureScreenshot(app: app, name: "02_InstrumentModal")

            let closeModal = webView.buttons["Cerrar ficha"]
            if closeModal.waitForExistence(timeout: 5) && closeModal.isHittable {
                closeModal.tap()
                sleep(1)
            }
        }

        // Scroll to showcase catalog
        webView.swipeUp()
        webView.swipeUp()
        sleep(2)
        captureScreenshot(app: app, name: "03_Showcase_Catalog")
    }

    private func captureScreenshot(app: XCUIApplication, name: String) {
        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
