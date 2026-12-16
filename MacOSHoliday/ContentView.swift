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


//            ForEach(windowGeometry.bounds.enumerated(), id: \.offset) { bounds in
//                ForEach(bounds.element.visibleRegions.enumerated(), id: \.offset) { region in
//                    Rectangle()
//                        .fill(Color.orange.opacity(min(0.7, 1 - (Double(bounds.offset) / Double(windowGeometry.bounds.count)))))
//                        .frame(width: region.element.width, height: region.element.height)
//                        .position(x: region.element.minX + ((region.element.maxX - region.element.minX) / 2), y: region.element.minY + ((region.element.maxY - region.element.minY) / 2))
//    //                    .frost()
//                }
//            }
    }
}


extension [CGRect] {
    var outline: CGPath {
        reduce(CGMutablePath() as CGPath) { outline, rect in
            outline.union(CGPath(rect: rect, transform: nil))
        }
    }
}
