import Foundation
import Shook
import XCTest

/// Stands in for Substrate, which macOS doesn't have.
private func MSHookMessageEx(_ cls: AnyClass?, _ selector: Selector, _ imp: IMP, _ original: inout IMP?) {
    guard let method = class_getInstanceMethod(cls, selector) else { return }
    original = method_getImplementation(method)
    method_setImplementation(method, imp)
}

@objc(ShookTestTarget)
private class Target: NSObject {
    @objc dynamic func name() -> String { "instance" }
    @objc dynamic class func name() -> String { "class \(self)" }
}

@objc(ShookTestSubclass)
private final class Subclass: Target {}

@HookGroup
private enum Hooks {

    @ClassHook("ShookTestTarget", type: NSObject.self)
    final class InstanceHook {
        @Hook("name")
        func name() -> String { "hooked " + orig.name() }
    }

    @ClassHook("ShookTestTarget", type: NSObject.Type.self)
    final class ClassMethodHook {
        @Property var calls: Int = 0

        @Hook("name")
        func name() -> String {
            calls += 1
            return "hooked \(target) \(calls) " + orig.name()
        }

        @New("added")
        @objc func added() -> String { "added" }
    }
}

final class ShookTests: XCTestCase {
    private static let activate: Void = Hooks.activate()

    override func setUp() { Self.activate }

    func testInstanceMethod() {
        XCTAssertEqual(Target().name(), "hooked instance")
    }

    func testClassMethod() {
        XCTAssertEqual(Target.name(), "hooked Target 1 class Target")
    }

    func testClassMethodOnSubclass() {
        XCTAssertEqual(Subclass.name(), "hooked Subclass 1 class Subclass")
        XCTAssertEqual(Subclass.name(), "hooked Subclass 2 class Subclass")
    }

    func testNewClassMethod() {
        XCTAssertTrue((Target.self as AnyObject).responds(to: NSSelectorFromString("added")))
        XCTAssertFalse(Target().responds(to: NSSelectorFromString("added")))
    }
}
