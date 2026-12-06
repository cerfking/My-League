//
//  VideoViewRepresented.swift
//  MyLeague
//
//  Created by Sebastian on 2024/1/28.
//

import SwiftUI
import MobileVLCKit
import AVFoundation

struct VideoViewRepresented: UIViewRepresentable {
        //public var url: String
    @Binding var mediaUrl: URL?
    @State var mediaPlayer = VLCMediaPlayer()
   // @Binding var text: String
      
      func makeUIView(context: Context) -> UIView {
          let uiView = UIView()
        mediaPlayer.drawable = uiView
          mediaPlayer.scaleFactor = 1.12
         
         // uiView.contentMode = .scaleAspectFill
          return uiView

      }

    func updateUIView(_ uiView: UIView, context: Context) {
    
        mediaPlayer.media = VLCMedia(url: mediaUrl!)
        
        mediaPlayer.play()
        mediaPlayer.audio?.isMuted = true
       
        
    
    }
    
}



#Preview {
    VideoViewRepresented(mediaUrl: .constant(URL(string: "https://d28xe8vt774jo5.cloudfront.net/champion-abilities/0103/ability_0103_R1.webm")!))
}
