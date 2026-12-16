//
//  WindowGeometry.swift
//  MacOSHoliday
//
//  Created by Sam Lazarus on 12/15/26.
//

import CoreGraphics
import Observation

@MainActor @Observable class WindowGeometry {
    /// The polling frequency in hertz.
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

    private struct PartialBounds {
        var windowID: CGWindowID
        var bounds: CGRect
    }

    /// The geometry information for an open window.
    struct WindowBounds {
        /// The ID of the window this represents the geometry for.
        var windowID: CGWindowID
        /// The bounds of the window in screen-space coordinates
        var bounds: CGRect
        /// The part of the window which is currently visible.
        var visibleRegions: [CGRect]
    }

    private func startPolling() {
        let interval = Duration.seconds(1.0 / pollingFrequency)

        let _ = Task {
            let clock = ContinuousClock()
            var nextDeadline = clock.now

            while !Task.isCancelled {
                nextDeadline += interval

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

        let update: [PartialBounds] = rawList.compactMap { info in
            let layer = info[kCGWindowLayer as String] as? Int ?? -1
            guard layer == 0 else { return nil } // Normal app windows

            guard let pid = info[kCGWindowOwnerPID as String] as? pid_t,
                  !excludedPIDs.contains(pid) else { return nil }

            guard let boundsDict = info[kCGWindowBounds as String] as? [String: Any],
                  let rect = CGRect(dictionaryRepresentation: boundsDict as CFDictionary) else {
                return nil
            }

            let windowID = info[kCGWindowNumber as String] as? CGWindowID ?? 0
            return PartialBounds(windowID: windowID, bounds: rect)
        }
        bounds = computeVisibleRegions(update)
    }

    /// Remove windows that are hidden behind other windows.
    private func computeVisibleRegions(_ partialBounds: [PartialBounds]) -> [WindowBounds] {
        // The first window in the array is always the top one, so we filter anything occluded.
        var bounds: [WindowBounds] = []
        for i in 0..<partialBounds.count {
            var visibleRegions = [partialBounds[i].bounds]
            for j in 0..<i {
                visibleRegions = visibleRegions.subtracting(partialBounds[j].bounds)
            }
            bounds.append(WindowBounds(
                windowID: partialBounds[i].windowID,
                bounds: partialBounds[i].bounds,
                visibleRegions: visibleRegions))
        }

        return bounds
    }
}

extension [CGRect] {
    func subtracting(_ other: CGRect) -> [CGRect] {
        flatMap { $0.subtracting(other) }
    }
}

extension CGRect {
    /// The parts of self that do not intersect with other.
    func subtracting(_ other: CGRect) -> [CGRect] {
        let rect = standardized
        let overlap = rect.intersection(other)
        guard !overlap.isNull, !overlap.isEmpty else { return [rect] }

        var pieces: [CGRect] = []
        if overlap.minY > rect.minY {
            pieces.append(CGRect(x: rect.minX, y: rect.minY,
                                 width: rect.width, height: overlap.minY - rect.minY))
        }
        if overlap.maxY < rect.maxY {
            pieces.append(CGRect(x: rect.minX, y: overlap.maxY,
                                 width: rect.width, height: rect.maxY - overlap.maxY))
        }

        if overlap.minX > rect.minX {
            pieces.append(CGRect(x: rect.minX, y: overlap.minY,
                                 width: overlap.minX - rect.minX, height: overlap.height))
        }
        if overlap.maxX < rect.maxX {
            pieces.append(CGRect(x: overlap.maxX, y: overlap.minY,
                                 width: rect.maxX - overlap.maxX, height: overlap.height))
        }

        return pieces
    }
}
