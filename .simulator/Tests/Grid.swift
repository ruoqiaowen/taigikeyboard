import XCTest
@MainActor final class Grid: XCTestCase {
    let pad = XCUIApplication()
    let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
    func snap(_ name:String, _ a:XCUIApplication, tree:Bool = false) {
        Thread.sleep(forTimeInterval: 0.55)
        let item = XCTAttachment(screenshot:XCUIScreen.main.screenshot())
        item.name = name
        item.lifetime = .keepAlways
        add(item)
        if tree {print("TREE",name,a.debugDescription.prefix(26000))}
    }
    func match(_ a:XCUIApplication,_ predicate:String) -> XCUIElement {
        a.descendants(matching:.any).matching(NSPredicate(format:predicate)).firstMatch
    }
    func go(_ s:String) -> Bool {
        let el = settings.cells.containing(NSPredicate(format:"label == %@",s)).firstMatch
        let other = settings.staticTexts[s].firstMatch
        for _ in 0..<4 {
            for e in [other,el] where e.exists && e.isHittable {
                e.tap(); Thread.sleep(forTimeInterval:0.8);return true
            }
            settings.swipeUp(velocity: .slow)
        }
        snap("missing-"+s,settings,tree:true);return false
    }
    func testEnable() {
        settings.launch()
        Thread.sleep(forTimeInterval:2)
        for key in ["General","Keyboard"] {
            guard go(key) else { XCTFail("Missing "+key);return }
        }
        settings.cells["KEYBOARDS"].firstMatch.tap();Thread.sleep(forTimeInterval:1)
        snap("settings",settings,tree:true)
        let addKey = match(settings,"label BEGINSWITH 'Add New Keyboard'")
        guard addKey.exists else { XCTFail("No Add");return }
        addKey.tap()
        Thread.sleep(forTimeInterval: 1)
        snap("add",settings,tree:true)
        let taigi = match(settings,"label CONTAINS[c] 'Taigi' OR label CONTAINS '台語'")
        guard taigi.exists else {XCTFail("No Taigi");return}
        taigi.tap()
        Thread.sleep(forTimeInterval: 1)
        if settings.buttons["Done"].isHittable {settings.buttons["Done"].tap()}
        snap("enabled",settings,tree:true)
    }
    func testInput() throws {
        pad.launch()
        let field = pad.textViews.firstMatch
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        field.tap()
        let welcome = match(pad,"label == 'Continue'")
        if welcome.waitForExistence(timeout:2) { welcome.tap() }
        let grid = match(pad,"identifier == 'GoodTaigiGridTouch'")
        for i in 0..<4 {
            if grid.waitForExistence(timeout:2) {break}
            snap("switch-\(i)",pad,tree:true)
            let globe = match(pad,"label CONTAINS[c] 'next keyboard' OR label CONTAINS[c] 'switch keyboard' OR identifier == 'NextKeyboard'")
            if globe.exists { globe.tap() } else { pad.coordinate(withNormalizedOffset:CGVector(dx:0.084,dy:0.943)).tap() }
        }
        snap("01-grid",pad,tree:true)
        try XCTSkipUnless(grid.exists,"Keyboard unavailable")
        let f=grid.frame
        print("Grid", f, field.frame)
        let w=f.width/5, h=f.height/4
        func key(_ i:Int) -> XCUICoordinate {
            let base = f.minY < 300 ? field.frame.maxY + 20 : 0
            return pad.coordinate(withNormalizedOffset:.zero).withOffset(CGVector(dx:f.minX + (CGFloat(i%5)+0.5)*w, dy:base+f.minY+(CGFloat(i/5)+0.5)*h))
        }
        func flick(_ i:Int,_ x:CGFloat,_ y:CGFloat,hold:Double=0.05,rest:Double=0.03) {
            let k=key(i)
            k.press(forDuration:hold,thenDragTo:k.withOffset(CGVector(dx:w*x,dy:h*y)),withVelocity: .fast,thenHoldForDuration:rest)
        }
        func shot(_ name:String) {
            snap(name,pad)
            print("EDITOR", name, field.value ?? "nil")
        }
        func clear() {
            for _ in 0..<12 {
                if field.value as? String == "" {break}
                key(4).tap()
            }
        }
        flick(2,-0.65,0)
        key(12).tap()
        shot("02-li")
        key(3).tap()
        key(7).tap()
        flick(1,0,0.7)
        shot("03-likam")
        key(6).tap()
        flick(7,0,0.65)
        shot("04-likamtsai")
        flick(18,0,-0.65)
        shot("05-question")
        XCTAssertEqual(field.value as? String,"你敢知？")
        flick(18,0,-0.65,hold:0.42)
        shot("06-pair")
        key(4).tap()
        shot("07-undo")
        XCTAssertEqual(field.value as? String,"你敢知？")
        clear()
        key(3).tap()
        key(7).tap()
        shot("08-ka")
        flick(14,-1.1,-0.5,hold:1.6,rest:1.6)
        shot("09-selected")
        clear()
        flick(2,0,-0.72,rest:1.8)
        shot("10-th")
        key(4).tap()
        key(9).tap()
        key(3).tap()
        key(7).tap()
        shot("11-roman")
        key(19).tap()
        shot("12-commit")
        clear()
        key(9).tap()
        flick(3,0.65,0)
        flick(13,0,-0.65)
        flick(6,0,-0.65)
        flick(12,0,-0.65)
        key(6).tap()
        flick(12,0,-0.65)
        flick(1,0,0.7)
        shot("13-before-repeat")
        key(17).doubleTap()
        shot("14-after-repeat")
    }
}
