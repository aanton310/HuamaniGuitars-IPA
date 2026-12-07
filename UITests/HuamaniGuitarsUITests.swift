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

        let flagshipPredicate = NSPredicate(format: "label CONTAINS[c] 'Ver Serie HG PSM'")
        let catalogPredicate = NSPredicate(format: "label CONTAINS[c] 'Explorar Catálogo'")
        let inspectFlagship = webView.buttons.matching(flagshipPredicate).firstMatch
        let exploreCatalog = webView.links.matching(catalogPredicate).firstMatch

        let loadedHero = inspectFlagship.waitForExistence(timeout: 25) || exploreCatalog.waitForExistence(timeout: 5)
        XCTAssertTrue(loadedHero, "Live HuamaniGuitars site must render hero CTA in WKWebView")
        XCTAssertFalse(app.staticTexts["huamaniErrorTitle"].exists, "Error overlay must not be displayed")
        captureScreenshot(app: app, name: "01_LiveSite_Hero")

        // Open flagship instrument modal
        if inspectFlagship.exists && inspectFlagship.isHittable {
            inspectFlagship.tap()
            let closePredicate = NSPredicate(format: "label CONTAINS[c] 'Cerrar ficha'")
            let closeModal = webView.buttons.matching(closePredicate).firstMatch
            XCTAssertTrue(closeModal.waitForExistence(timeout: 8), "Instrument modal should open with close button")
            sleep(2)
            captureScreenshot(app: app, name: "02_InstrumentModal")

            if closeModal.isHittable {
                closeModal.tap()
                sleep(1)
            }
        }

        // Scroll down to Showcase catalog and capture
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
