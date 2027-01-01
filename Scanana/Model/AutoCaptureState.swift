//
//  AutoCaptureState.swift
//  Scanana
//
//  Created by Kai Quan Tay on 1/1/27.
//

import Foundation
import Collections

struct AutoCaptureState {
    var recentFrames: Deque<CapturedFrame>
    var meetsMinimumDuration: Bool
    var percentDone: CGFloat
    var currentStdev: CGFloat

    static let zero = AutoCaptureState(recentFrames: [], meetsMinimumDuration: false, percentDone: 0, currentStdev: 1)

    mutating func add(newFrame: CapturedFrame) {
        recentFrames.append(newFrame)
        let removedCount = recentFrames.removeFirst(where: { Date.now.timeIntervalSince($0.captureDate) > recentFrameDuration })
        if removedCount > 0 { meetsMinimumDuration = true }
    }
}

extension Deque {
    @discardableResult
    mutating func removeFirst<E: Error>(where shouldBeRemoved: (Element) throws(E) -> Bool) throws(E) -> Int {
        var cursor = 0
        while cursor < self.count, try shouldBeRemoved(self[cursor]) {
            cursor += 1
        }
        self.removeFirst(cursor)
        return cursor
    }
}
