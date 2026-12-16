//
//  ContentView.swift
//  MacOSHoliday
//
//  Created by Sam Lazarus on 12/15/26.
//

import SwiftUI

struct ContentView: View {
    var windowGeometry: WindowGeometry
    
    var body: some View {
        Canvas { context, size in
            for (i, bounds) in windowGeometry.bounds.enumerated() {
                context.stroke(
                    Rectangle().path(in: bounds.bounds),
                    with: .color(.red),
                    lineWidth: 2)
                context.draw(Text("\(i)"), at: bounds.bounds.origin)
            }
            
        }
    }
}
