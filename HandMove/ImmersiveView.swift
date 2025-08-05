//
//  ImmersiveView.swift
//  VisionTeste
//
//  Created by Narely Lima de Oliveira on 24/04/25.
//

import SwiftUI
import RealityKit
import RealityKitContent
import HandSuite
import ARKit

struct ImmersiveView: View {
    
    @State var tracker: HandSuiteTools.Tracker
    @Bindable var gestureModel: GestureModel
    @State var ifAnimation: Bool = false
    @State private var animationEntity: Entity?
    @State private var animationAnchor: AnchorEntity?
    @State private var alreadyAnimation: Bool = false
    
    var body: some View {
        RealityView { content in
            tracker.addToContent(content)
        } update: { content in
            tracker.processGestures()
            if let currentGesture = gestureModel.currentGesture, currentGesture.wasRecognized {
                guard let event = currentGesture.leftEvent, event.wasRecognized else { return }
                guard let event = currentGesture.rightEvent, event.wasRecognized else { return }
            }
            if gestureModel.sequenceCompleted {
                DispatchQueue.main.async {
                    ifAnimation = true
                }
                if ifAnimation && animationAnchor == nil && !alreadyAnimation {
                    createOrRemoveAnimation(to: content, create: true, remove: false)
                } else if !ifAnimation && animationAnchor != nil {
                    createOrRemoveAnimation(to: content, create: false, remove: true)
                }
            }
        }
        .task {
            await tracker.track()
            if let first = gestureModel.currentGesture {
                tracker.install(gesture: first)
            }
        }
    }
    
    private func animationDuration(for entity: Entity) -> TimeInterval? {
        entity.availableAnimations.first?.definition.duration
    }

    private func createOrRemoveAnimation(to content: RealityViewContent, create: Bool, remove: Bool) {
        Task {
            do {
                if create {
                    let entity = try await Entity(named: "FINALheartsAnimation", in: realityKitContentBundle)
                    let anchor = AnchorEntity(.hand(.right, location: .palm))

//                    entity.transform = Transform(rotation: simd_quatf(angle: .pi / 4, axis: SIMD3<Float>(0.0, -1.5, 0.0)))
                    entity.scale = SIMD3<Float>(repeating: 0.05)
                    anchor.addChild(entity)
                    
                    await MainActor.run {
                        content.add(anchor)
                    }

                    if let animation = entity.availableAnimations.first {
                        entity.playAnimation(animation, transitionDuration: 0.2)
                    }

                    self.animationEntity = entity
                    self.animationAnchor = anchor
                    self.alreadyAnimation = true
                    self.ifAnimation = false

                } else if remove {
                    if let previousEntity = self.animationEntity,
                       let animDuration = animationDuration(for: previousEntity) {
                        try? await Task.sleep(nanoseconds: UInt64(animDuration * 1_000_000_000))
                    }

                    await MainActor.run {
                        if let anchor = self.animationAnchor {
                            content.remove(anchor)
                            anchor.removeFromParent()
                        }
                    }

                    self.animationEntity = nil
                    self.animationAnchor = nil
                    self.alreadyAnimation = false
                    self.ifAnimation = false
                }
            } catch {
                print("Erro ao carregar ou manipular animação: \(error)")
            }
        }
    }

}
