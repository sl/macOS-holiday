//
//  Untitled.swift
//  MacOSHoliday
//
//  Created by Sam Lazarus on 12/15/26.
//

import CoreGraphics
import Observation

@Observable class WindowGeometry {
    /// The polling frequency in heartz.
    @ObservationIgnored let pollingFrequency: Double
    @ObservationIgnored let excludedPIDs: Set<pid_t>
    
    /// The bounds of all windows on the system updated at the selected polling frequency.
    public var bounds: [WindowBounds] = []
    
    /// The frequency at which to poll for new window geometry information.
    init(pollingFrequency: Double, excludedPIDs: Set<pid_t> = []) {
        self.pollingFrequency = pollingFrequency
        self.excludedPIDs = excludedPIDs
        self.startPolling()
    }
    
    /// The geometry information for an open window.
    struct WindowBounds {
        /// The ID of the window this represents the geometry for.
        let windowID: CGWindowID
        /// The bounds of the window in screen-space coordinates
        let bounds: CGRect
        /// The part of the window which is currently visible.
        let visibleRegion: CGRect
    }
    
    private func startPolling() {
        let interval = Duration.seconds(1.0 / pollingFrequency)
        
        let _ = Task {
            let clock = ContinuousClock()
            var nextDeadline = clock.now
            
            while !Task.isCancelled {
                nextDeadline += interval
                
                // Perform your work here
                updateWindowFrames()
                
                try await clock.sleep(until: nextDeadline, tolerance: .zero)
            }
        }
    }
    
    private func updateWindowFrames() {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let rawList = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
            bounds = []; return
        }

        var update: [WindowBounds] = rawList.compactMap { info in
            let layer = info[kCGWindowLayer as String] as? Int ?? -1
            guard layer == 0 else { return nil } // Normal app windows

            guard let pid = info[kCGWindowOwnerPID as String] as? pid_t,
                  !excludedPIDs.contains(pid) else { return nil }

            guard let boundsDict = info[kCGWindowBounds as String] as? [String: Any],
                  let rect = CGRect(dictionaryRepresentation: boundsDict as CFDictionary) else {
                return nil
            }
            
            let windowID = info[kCGWindowNumber as String] as? CGWindowID ?? 0
            return WindowBounds(windowID: windowID, bounds: rect)
        }
        bounds = computeVisibleRegions(update)
        bounds = update
    }
    
    /// Remove windows that are hidden behind other windows.
    private func computeVisibleRegions(_ bounds: [WindowBounds]) -> [WindowBounds] {
        var bounds = bounds
        
        // The first window in the array is always the top one, so we filter anything occluded.
        for bound in bounds {
            
        }
        
        
        return bounds
    }
}





