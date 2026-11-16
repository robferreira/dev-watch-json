import SwiftUI

/// Tamanhos em pontos. `ViewThatFits` escolhe o maior que couber na tela.
/// O relógio de referência é o Apple Watch SE 3 de 40 mm (162×197 pt).
struct JSONMetrics {
    var code: CGFloat
    var time: CGFloat
    var lineNumber: CGFloat
    var gutter: CGFloat
    var codeGap: CGFloat

    static let large = JSONMetrics(code: 11, time: 13, lineNumber: 9, gutter: 10, codeGap: 6)
    static let medium = JSONMetrics(code: 10, time: 12, lineNumber: 8, gutter: 9, codeGap: 5)
    static let compact = JSONMetrics(code: 9, time: 11, lineNumber: 8, gutter: 9, codeGap: 4)
}
