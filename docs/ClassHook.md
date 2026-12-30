# @ClassHook

Defines a Swift class as a hook container for an Objective-C target class. Generates all the boilerplate: the target reference, an `Orig` inner struct for calling original implementations, IMP storage, and an `activate()` entry point.

## Definition

```swift
@ClassHook("SBIconView", type: UIView.self)
class SBIconViewHook {
    @Hook("layoutSubviews")
    func hookLayoutSubviews() {
        orig.hookLayoutSubviews()
        target.alpha = 0.5
    }
}
```

## What Gets Generated

`@ClassHook` expands into:

```swift
class SBIconViewHook {
    public let target: UIView
    public var orig: Orig { Orig(target: target) }
    public required init(target: UIView) { self.target = target }

    public struct Orig {
        let target: UIView
        func hookLayoutSubviews() { ... }
    }

    nonisolated(unsafe) static var orig_hookLayoutSubviews_IMP: IMP?

    public static func activate() {
        guard let cls = NSClassFromString("SBIconView") else { return }
        // MSHookMessageEx for each @Hook method ...
    }
}
```

## Usage

Call `activate()` once during tweak initialization:

```swift
SBIconViewHook.activate()
```

Or wrap multiple hooks with [`@HookGroup`](HookGroup.md).

## Class Methods

To hook class (`+`) methods, add `.Type` to the target type:

```swift
@ClassHook("UIColor", type: UIColor.Type.self)
class UIColorClassHook {
    @Hook("redColor")
    func hookRedColor() -> UIColor {
        orig.hookRedColor().withAlphaComponent(0.5)
    }
}
```

- `target` is the class the method was called on, which may be a subclass.
- `@New` adds a class method, and `@Property` stores its value on the class.
- To hook both kinds of method on one class, use two hook containers.

> **Warning:** Write `.Type.self` directly. Shook only sees the text, so it doesn't recognise a `typealias` for a metatype.

