import SwiftUI

struct Choice<Value: Hashable> {
    let value: Value
    let title: Text
    var needsWaftPlus = false
}
