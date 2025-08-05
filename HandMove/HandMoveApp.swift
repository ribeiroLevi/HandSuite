//
//  HandMoveApp.swift
//  HandMove
//
//  Created by Levi Ribeiro on 04/08/25.
//

import SwiftUI
import HandSuite

@main
struct HandMoveApp: App {
    
    @State private var appModel = AppModel()
    @State private var avPlayerViewModel = AVPlayerViewModel()
    @State private var gestureModel: GestureModel
    
    private var tracker = HandSuiteTool.tracker
    
    init (){
        let fire = GestureModel(gestureModel: [
            HandSuiteTool.HandGesture(
                id: "fogo",
                chirality: .left,
                direction: .front,
                [
                    .init(name: .thumb, state: .straight, direction: .front),
                    .init(name: .index, state: .straight, direction: .front),
                    .init(name: .middle, state: .straight, direction: .front),
                    .init(name: .ring, state: .straight, direction: .front),
                    .init(name: .little, state: .straight, direction: .front)
                ]
            )
        )
        ])
    }
    
    var body: some Scene {
        WindowGroup {
            if avPlayerViewModel.isPlaying {
                AVPlayerView(viewModel: avPlayerViewModel)
            } else {
                ContentView()
                    .environment(appModel)
            }
        }
        
        ImmersiveSpace(id: appModel.immersiveSpaceID) {
            ImmersiveView()
                .environment(appModel)
                .onAppear {
                    appModel.immersiveSpaceState = .open
                    avPlayerViewModel.play()
                }
                .onDisappear {
                    appModel.immersiveSpaceState = .closed
                    avPlayerViewModel.reset()
                }
        }
        .immersionStyle(selection: .constant(.full), in: .full)
    }
}
