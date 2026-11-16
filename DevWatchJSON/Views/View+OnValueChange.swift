import SwiftUI

extension View {
    /// A variante de `onChange` com dois parâmetros existe a partir do watchOS 10.
    /// WeatherKit fixa o piso da API em watchOS 9, então as duas formas convivem.
    @ViewBuilder
    func onValueChange<Value: Equatable>(
        of value: Value,
        perform action: @escaping (Value) -> Void
    ) -> some View {
        if #available(watchOS 10.0, *) {
            onChange(of: value) { _, newValue in
                action(newValue)
            }
        } else {
            onChange(of: value, perform: action)
        }
    }
}
