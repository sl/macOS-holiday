import Charts
import SwiftUI

struct Frost: ViewModifier {
    func body(content: Content) -> some View {
        content
            .overlay {
                FrostChart()
            }
    }
}

extension View {
    func frost() -> some View {
        modifier(Frost())
    }
}

private struct FrostChart: View {
    let data: [(Int, Int)] = {
        [(1,1)]
    }()

    var body: some View {
        Chart {
            ForEach(data, id: \.0) { data in
                BarMark(x: .value("", data.0), y: .value("", data.1))
            }
        }
    }
}
