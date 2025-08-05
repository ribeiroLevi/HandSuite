//
//  GestureModel.swift
//  HandSuite
//
//  Created by Narely Lima de Oliveira on 08/05/25.
//
import Foundation
import HandSuite
import Combine

@MainActor
@Observable
class GestureModel {
    private var tracker: HandSuiteTools.Tracker
    private var cancellable: AnyCancellable?
    
    weak var delegate: DelegateGesture?
    
    private var id: String
    
    private var currentIndex = 0
    private(set) var gestureSequence: [HandSuiteTools.HandGesture] = []
    
    var sequenceCompleted = false
    
    var currentGesture: HandSuiteTools.HandGesture? {
        guard gestureSequence.indices.contains(currentIndex) else { return nil }
        return gestureSequence[currentIndex]
    }
    
    init(gestureSequence: [HandSuiteTools.HandGesture], tracker: HandSuiteTools.Tracker) {
        self.id = id
        self.tracker = tracker
        self.gestureSequence = gestureSequence
        installCurrentGesture()
        startRecognitionWatcher()
    }
    
    private func installCurrentGesture() {
        guard let gesture = currentGesture else { return }
        tracker.install(gesture: gesture)
    }
    
    private func removeCurrentGesture() {
        guard let gesture = currentGesture else { return }
        tracker.remove(gesture: gesture)
    }
    
    private func startRecognitionWatcher() {
        cancellable = Timer
            .publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                guard let currentGesture = self.currentGesture else { return }
                
                if currentGesture.wasRecognized {
                    
                    self.removeCurrentGesture()
                    self.currentIndex += 1
                    print("Gesto Reconhecido")
                    
                    if self.currentIndex < self.gestureSequence.count {
                        self.installCurrentGesture()
                    } else {
                        self.sequenceCompleted = true
                        self.delegate?.didRecognizeGesture(_gesture: currentGesture)
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            self.sequenceCompleted = false
                            self.resetSequence()
                        }
                    }
                }
            }
    }
    
    func resetSequence() {
        for gesture in gestureSequence {
            tracker.remove(gesture: gesture)
        }
        currentIndex = 0
        installCurrentGesture()
    }
}
