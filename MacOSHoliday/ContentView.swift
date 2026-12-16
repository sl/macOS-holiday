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
                for bounds in windowGeometry.bounds {
                    context.stroke(
                        Path(bounds.visibleRegions.outline),
                        with: .color(.red),
                        lineWidth: 2)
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
