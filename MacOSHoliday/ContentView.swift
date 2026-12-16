//
//  ContentView.swift
//  MacOSHoliday
//
//  Created by Sam Lazarus on 12/15/26.
//

import SwiftUI

let debugOutlines = true

struct ContentView: View {
    var windowGeometry: WindowGeometry

    var body: some View {
        Canvas { context, size in
            if debugOutlines {
                for (i, bounds) in windowGeometry.bounds.enumerated() {
                    context.stroke(
                        Path(bounds.visibleRegions.outline),
                        with: .color(.red),
                        lineWidth: 2)
                    context.draw(Text("\(i)"), at: bounds.bounds.origin)
                }
            }
        }
    }
}


extension [CGRect] {
    var outline: CGPath {
        reduce(CGMutablePath() as CGPath) { outline, rect in
            outline.union(CGPath(rect: rect, transform: nil))
        }
    }
}
