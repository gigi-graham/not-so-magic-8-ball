//
//  ContentView.swift
//  Challenge 1
//
//  Created by Agnetta Indira Revata on 17/03/26.
//

// MARK: - UI KIT

import UIKit

struct SimpleShakeDetector: UIViewControllerRepresentable {

    var onShake: () -> Void

    func makeUIViewController(context: Context) -> UIViewController {
        let vc = ShakeVC()
        vc.onShake = onShake
        return vc
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

class ShakeVC: UIViewController {

    var onShake: (() -> Void)?

    override var canBecomeFirstResponder: Bool { true }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        becomeFirstResponder()
    }

    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            onShake?()
        }
    }
}

// MARK: - SWIFTUI

import SwiftUI
import AVFoundation
import AVKit

struct Result {
    let text: String
    let duration: Double
}

struct Magic8BallView: View {
    // ball kerangka
    @State var response = ""
    @State var ballState = "BallOff"
    @State var shakePls = ""
    @State var idleTimer: Timer?

    @State var isShaking = false
    @State var isTorchOn = false
    @State var isBusy = false
    @State var isHeartbeatActive = false
    
    // skull pic
    @State var showSkull = false
    @State var boomOpacity = 0.0
    
    // skeleton run
    @State var showGif = false
    @State var gifOffset = 0.0
    
    // possession
    @State var showDark = false
    @State var showEye = false
    
    // dream
    @State var showBright = false
    @State var showBeach = false
    @State var beachOpacity = 0.0
    @State var beachPlayer: AVPlayer? = nil
    
    // [both]
    @State var bgOpacity = 0.0
    @State var dialogue = ""
    
    // front flash
    @State var showFlash = false
    @State var flashOpacity = 0.0
    
    // water overlay
    @State var showWater = false
    @State var waterOffset = 0.0
    
    // camera
    @StateObject var camera = CameraManager()
    @State var showCamera = false
    @State var showCircle = false
    
    // launch
    @State var ballOffset = 0.0
    @State var spaceOpacity = 0.0
    @State var showSpace = false
   
    let bgColor = Color(red: 0.553, green: 0.647, blue: 0.929) // #8da5ed -> rainbow color [TO CHANGE]
        
    let defaultResponses = [
        "It is certain.",
        "It is decidedly so.",
        "Without a doubt.",
        "Yes, definitely.",
        "You may rely on it.",
        "As I see it, yes.",
        "Most likely.",
        "Outlook good.",
        "Yes.",
        "Signs point to yes.",
        "Reply hazy, try again.",
        "Ask again later.",
        "Better not tell you now.",
        "Cannot predict now.",
        "Concentrate and ask again.",
        "Don't count on it.",
        "My reply is no.",
        "My sources say no.",
        "Outlook not so good.",
        "Very doublful."
    ]

    // MARK: - BODY
    var body: some View {
        
        ZStack {
            // shake detector
            SimpleShakeDetector {
                if isBusy { return }
                
                onShakeStart()

                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    onShakeEnd()
                }
            }
            
            // background
//            Image("background")
//                .resizable()
//                .scaledToFit()
//                .position(x: 510, y: 450)
            
            RadialGradient(
                colors: [bgColor, Color.black],
//                colors: [.black, .white],
                center: .center,
                startRadius: 35,
                endRadius: 300
            ).opacity(1).ignoresSafeArea()
            
            //text
            VStack(spacing: 400){
                Text(shakePls)
                    .opacity(shakePls.isEmpty ? 0 : 0.75)
                    .foregroundColor(.white)
                    .font(.system(size: 35, design: .serif)).italic()
                    .padding()
                    .animation(.easeIn(duration: 2.0), value: shakePls)
                
                Text(shakePls)
                    .opacity(shakePls.isEmpty ? 0 : 0.75)
                    .foregroundColor(.white)
                    .font(.system(size: 35, design: .serif)).italic()
                    .padding()
                    .animation(.easeIn(duration: 2.0), value: shakePls)
            }
            
            // dark screen
            if showDark {
                Rectangle()
                    .fill(.black)
                    .opacity(bgOpacity)
                    .frame(width: 2500, height: 2500)
            }
            
            // bright screen
            if showBright {
                Rectangle()
                    .fill(.white)
                    .opacity(bgOpacity)
                    .frame(width: 2500, height: 3000)
            }

            if showBeach {
                VideoPlayer(player: beachPlayer)
                    .frame(height: 4500)
                    .opacity(beachOpacity)
                    .disabled(true)
            }
            
            //ball
            Image(ballState)
                .scaleEffect(0.3)
                .offset(x: isShaking ? 10 : 0, y: ballOffset)
                .animation(
                    isShaking
                    ? .easeInOut(duration: 0.08).repeatForever(autoreverses: true)
                    : .easeOut(duration: 0.2),
                    value: isShaking
                )
            
            //ball responses
            Text(response)
                .foregroundColor(.white)
                .font(.system(size:16, design: .serif))
                .frame(width: 80, height: 115, alignment: .center)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .offset(y:10)
                .minimumScaleFactor(0.5)
            
            // ball dialogue
            Text(dialogue)
                .foregroundColor(.white)
                .font(.system(size:16, design: .monospaced))
                .frame(width: 120, height: 120, alignment: .center)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .offset(y:5)
                .minimumScaleFactor(0.5)
            
            // water overlay
            if showWater {
                Image("waterPIC")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 1000)
                    .offset(y: waterOffset)
            }
            
            // skull emoji
            if showSkull {
                Image("skullPIC")
                    .resizable()
                    .scaledToFit()
                    .opacity(boomOpacity)
                    .frame(width: 300)
                    .offset(x: 0)
            }
            
            // skeleton run
            if showGif {
                GIFView(name: "skeletonGIF")
                    .frame(width: 200, height: 200)
                    .offset(x: gifOffset)
            }
            
            // eye
            if showEye {
                GIFView(name: "eyeGIF")
                    .frame(width: 300, height: 300)
                    .clipShape(Circle())
            }
            
            // flash
            if showFlash {
                Rectangle()
                    .fill(.white)
                    .opacity(flashOpacity)
                    .frame(width: 2500, height: 2500)
                    .position(CGPoint(x: 200, y: 375))
            }
            
            // launch
            if showSpace {
                Image("spacePIC")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 2000)
                    .opacity(spaceOpacity)
                    .offset(x: 800, y: -200)
            }
            
            // camera + big red circle
            if showCamera {
                CameraPreview(session: camera.session)
                    .frame(width: 185, height: 185)
                    .offset(y:0)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                    )
            }
            
            if showCircle {
                Image("bigredcirclePIC")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 250)
                    .offset(x: 15, y: -80)
            }
            
            
        }.onAppear() {
            startTimer()
            camera.start()
        }
    
    }
    
    // MARK: - SHAKERS
    func onShakeStart() {
        isBusy = true
        SoundManager.shared.playSound(fileName: "diceSFX", fileExtension: "mp3")
        
        ballState = "BallOff"
        isShaking = true
        response = ""
        
        shakePls = ""
        startTimer()
    }
    
    func onShakeEnd() {
        isShaking = false
        
        ballState = "BallOn"
        let result = ask()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            response = result.text
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + result.duration) {
            response = ""
            ballState = "BallOff"
            isBusy = false
            startTimer()
        }
        
    }
    
    // MARK: - PLAYER
    
    // skeleton run
    func playSkeletonRun() {
        gifOffset = 100
        showGif = true

        withAnimation(.linear(duration: 1.5)) {
            gifOffset = -1200
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            showGif = false
        }
    }
    
    // skull emoji
    func playSkullEmoji() {
        showSkull = true
        boomOpacity = 1.0
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5){
            withAnimation(.easeOut(duration: 1.5)) {
                boomOpacity = 0.0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            showSkull = false
        }
    }
    
    // camera
    func playFrontFlash() {
        showFlash = true
        flashOpacity = 1.0
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            withAnimation(.easeOut(duration: 1)){
                flashOpacity = 0.0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            showFlash = false
        }
    }
    
    func playTakePicture() {
        toggleTorch(on: true)
        playFrontFlash()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            toggleTorch(on: false)
            SoundManager.shared.playSound(fileName: "cameraSFX", fileExtension: "mp3")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) { toggleTorch(on: true) }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.65) { toggleTorch(on: false) }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) { toggleTorch(on: true) }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.95) { toggleTorch(on: false) }
    }

    // dream
    func playBeach() {
        guard let url = Bundle.main.url(forResource: "beachVID", withExtension: "mp4") else {
            print("Could not find beachVID.mp4")
            return
        }

        beachPlayer = AVPlayer(url: url)
        beachPlayer?.isMuted = true
        beachPlayer?.play()
        showBeach = true
    }
    
    func playDream() {
        showBright = true
        showBeach = true
        ballState = "BallOff"
        playBeach()
        
        withAnimation(.easeIn(duration: 10)) {
            bgOpacity = 1.0
            ballState = "BallHalf"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            SoundManager.shared.playSound(fileName: "oceanSFX", fileExtension: "mp3")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.5) {
            dialogue = "hey there"
            withAnimation(.easeIn(duration: 5)) {
                beachOpacity = 1.0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 6.5) {
            dialogue = ""
            ballState = "BallOff"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 7.5) {
            ballState = "BallHalf"
            dialogue = "what's up"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 9.5) {
            dialogue = ""
            ballState = "BallOff"
            playBeach()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 11.5) {
            ballState = "BallHalf"
            dialogue = "about your question"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 13.5) {
            dialogue = ""
            ballState = "BallOff"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 15.5) {
            ballState = "BallHalf"
            dialogue = "i believe you already know"
            SoundManager.shared.playSound(fileName: "oceanSFX", fileExtension: "mp3")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 17.5) {
            dialogue = ""
            ballState = "BallOff"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 18) {
            ballState = "BallHalf"
            dialogue = "the answer, i mean"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 18.9) {
            dialogue = ""
            ballState = "BallOff"
            startTimer()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 20) {
            dialogue = "alright bye now"
            ballState = "BallHalf"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 22) {
            withAnimation(.easeOut(duration: 5)) {
                dialogue = ""
                ballState = "BallOff"
                bgOpacity = 0.0
                beachOpacity = 0.0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 28) {
            showBright = false
            showBeach = false
        }
    }
    
    // possession
    func playPossession() {
        showDark = true
        startTimer()
        ballState = "BallOff"
        
        withAnimation(.easeIn(duration: 8.5)) {
            bgOpacity = 1.0
            ballState = "BallOff"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 12) {
            ballState = "BallHalf"
            dialogue = "hello"
            isHeartbeatActive = true
            playHeartbeat()
            SoundManager.shared.playSound(fileName: "humSFX", fileExtension: "mp3")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 16.5) {
            ballState = "BallOff"
            dialogue = ""
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 19.5) {
            ballState = "BallHalf"
            dialogue = "about your question"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 22.5) {
            ballState = "BallOff"
            dialogue = ""
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 26) {
            showEye = true
            SoundManager.shared.playSound(fileName: "humSFX", fileExtension: "mp3")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 27) {
            showEye = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 30) {
            
            ballState = "BallHalf"
            dialogue = "meet me in your dreams tonight"
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 35) {
            withAnimation(.easeOut(duration: 5)) {
                bgOpacity = 0.0
                dialogue = ""
                ballState = "BallOff"
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 40) {
            showDark = false
            isHeartbeatActive = false
        }
    }
    
    // alarm
    func showSystemAlert(title: String, message: String, button: String) {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first?.rootViewController
        else { return }

        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: button, style: .default))
        root.present(alert, animated: true)
    }
    
    func playSystemAlarmSpam() {
        let pool: [(title: String, message: String, button: String)] = [
            ("Face ID Alert", "Unrecognized face attempted access.", "OK"),
            ("Face ID Alert", "Unrecognized face attempted access.", "OK"),
            ("Face ID Alert", "Unrecognized face attempted access.", "Stop"),
            ("SMS Message", "25GB cuma Rp10.000! Buruan aktifkan sekarang di https://respindo88.id. Promo terbatas.", "Buy"),
            ("SMS Message", "Siap nonton Piala Dunia? Beli Yamato bisa menangin tiket nonton Piala Dunia dan hadiah menarik lainnya! Yuk ikutan dmc.id/yamato48", "Join"),
            ("SMS Message", "BUY1GET1 Gotta Catch 'Em All! (27 Litre) Size. Berlaku sampai 32 April 2026.", "Borong"),
        ]

        SoundManager.shared.playSound(fileName: "alarmSFX", fileExtension: "mp3")

        let shuffled = pool.shuffled()
        let spacing = 1.0
        let totalDuration = Double(shuffled.count - 1) * spacing

        for (i, item) in shuffled.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * spacing) {
                showSystemAlert(title: item.title, message: item.message, button: item.button)
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + totalDuration + 1) {
            SoundManager.shared.playSound(fileName: "explodeSFX", fileExtension: "mp3")
            playFrontFlash()
        }
    }
    
    func playAlarmScare() {
        ballState = "BallOff"
        DispatchQueue.main.async {
            playSystemAlarmSpam()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 11.0) {
            ballState = "BallHalf"
            dialogue = "my bad. misclicked"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 14.0) {
            ballState = "BallOff"
            dialogue = ""
            response = ""
        }
    }
    
    // drown
    func playWater() {
        waterOffset = 800
        showWater = true
        response = defaultResponses.randomElement()!
        
        SoundManager.shared.playSound(fileName: "waterSFX", fileExtension: "mp3")

        withAnimation(.linear(duration: 16.5)) {
            waterOffset = 150
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            response = ""
            ballState = "BallHalf"
            dialogue = "uhm"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            ballState = "BallOff"
            dialogue = ""
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 9) {
            ballState = "BallHalf"
            dialogue = "i guess this is it"
            SoundManager.shared.playSound(fileName: "waterSFX", fileExtension: "mp3")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 13.5) {
            ballState = "BallOff"
            dialogue = ""
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 15) {
            ballState = "BallHalf"
            dialogue = "goodbye world"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 16) {
            dialogue = "tell everyone im sorry"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 18) {
            withAnimation(.linear(duration: 8)) {
                waterOffset = 900
            }
            ballState = "BallHalf"
            dialogue = "wait what"
            SoundManager.shared.playSound(fileName: "waterSFX", fileExtension: "mp3")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 19) {
            ballState = "BallOff"
            dialogue = ""
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 21.5) {
            ballState = "BallHalf"
            dialogue = "back to normal?"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 24) {
            ballState = "BallOff"
            dialogue = ""
            showWater = false
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 26) {
            ballState = "BallOn"
            response = defaultResponses.randomElement()!
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 28) {
            ballState = "BallOff"
            response = ""
        }
    }
    
    // take off
    func playLaunch() {
        ballState = "BallOff"
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            SoundManager.shared.playSound(fileName: "launchSFX", fileExtension: "mp3")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            ballState = "BallOn"
            response = "Ready for launch."
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            ballState = "BallOff"
            response = ""
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
            ballState = "BallOn"
            response = "Starting launch."
            showBright = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 6.5) {
            
            playScreenShake()
            withAnimation(.easeIn(duration: 6)){
                // add bright wallpaper -> done
                bgOpacity = 1.0
            }
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 7) {
            ballState = "BallOn"
            response = "5"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) {
            ballState = "BallOn"
            response = "4"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 9) {
            ballState = "BallOn"
            response = "3"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
            ballState = "BallOn"
            response = "2"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 11) {
            ballState = "BallOn"
            response = "1"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 12) {
            ballState = "BallOn"
            response = "Launching.."
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 13) {
            response = ""
            ballState = "BallOff"
            showSpace = true
            withAnimation(.easeIn(duration: 4)) {
                ballOffset = -1500
                spaceOpacity = 1.0
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 16) {
            showFlash = true
            flashOpacity = 1.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 17) {
            ballOffset = 0.0
            showBright = false
            bgOpacity = 0.0
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 18) {
            withAnimation(.easeOut(duration: 3)) {
                flashOpacity = 0.0
                spaceOpacity = 0.0
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 21) {
            showFlash = false
            ballState = "BallOff"
            showSpace = false
        }
    }
    
    func playScreenShake() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        var elapsed = 0.0
        let duration = 6.5

        Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { timer in
            generator.impactOccurred()
            elapsed += 0.15
            if elapsed >= duration { timer.invalidate() }
        }
    }
    
    func playCameraScare(){
        ballState = "BallOff"
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            ballState = "BallHalf"
            dialogue = "no way"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) {
            dialogue = "whos's that behind you"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 7.5) {
            dialogue = "right behind you"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 9) {
            ballState = "BallOff"
            dialogue = ""
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 11) {
            ballState = "BallHalf"
            dialogue = "wdym 'where'??"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 12.5) {
            dialogue = "here i'll show you"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 15.5) {
            dialogue = ""
            showCamera = true
            showCircle = true
            SoundManager.shared.playSound(fileName: "skeletonSFX", fileExtension: "mp3")
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 18) {
            showCamera = false
            showCircle = false
            ballState = "BallHalf"
            dialogue = "lol"
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 20) {
            ballState = "BallOff"
            dialogue = ""
        }
    }
    
    // MARK: - RESPONSE
    func ask() -> Result {
        let roll = Int.random(in: 1...100)
        
//        let roll = 1 // -> take a picture // -> camera depan [DONE]
//        let roll = 2 // -> dream sequence [DONE]
//        let roll = 5 // -> possession [i think its pretty good if i say so myself]
        
//        let roll = 6 // -> skeleton run [PERFECT]
//        let roll = 11 // -> drown [done]
//        let roll = 16 // -> alarm sound [DONE]
//        let roll = 21 // -> whos that [DONE]
//        let roll = 25 // -> launch [DONE]
//         ADD VOICE SCARE
//         crack jumpscare?
        
//        let roll = 26 // -> door knock [WORKS] -> add delay
//        let roll = 31 // -> vine boom [DONE]
//        let roll = 36 // -> huh [KINDA LET DOWN]
//        let roll = 41 // -> faahhh [SAME THING, BUT WORKS]
        
        // for the commons.. can set to ballOff, add delay, then go with effects to actually make it sound different
        
        /// RARE
        if roll < 6 {
            
            if roll == 1 || roll == 3 {
                // TAKE A PICTURE
                
                DispatchQueue.main.async {
                    playTakePicture()
                }
                
                return Result(text: "Say cheese :)", duration: 3.1)
                
            } else if roll == 2 || roll == 4{
                // DREAM SEQUENCE
                
                DispatchQueue.main.async {
                    playDream()
                }
                
                return Result(text: "", duration: 30.0)
                
            } else {
                // POSSESSION
                
                DispatchQueue.main.async {
                    playPossession()
                }
                
                return Result(text: "", duration: 42.0)
            }
        
        /// UNCOMMON -------->>> 5X 5%
        } else if roll < 31 {
            if roll > 5 && roll < 11 {
                // SKELETON RUN
                
                DispatchQueue.main.async {
                    playSkeletonRun()
                    SoundManager.shared.playSound(fileName: "skeletonSFX", fileExtension: "mp3")
                }
                
                return Result(text: "did you see that 👀", duration: 5.0)
                
            } else if roll > 10 && roll < 16 {
                // DROWN
                
                DispatchQueue.main.async {
                    playWater()
                }
                
                return Result(text: "", duration: 21.0)
            } else if roll > 15 && roll < 21 {
                // ALARM SOUND
                
                DispatchQueue.main.async {
                    playAlarmScare()
                }
                
                return Result(text: "", duration: 14.0)
                
            } else if roll > 20 && roll < 26 {
                // TAKE OFF
                
                DispatchQueue.main.async {
                    playLaunch()
                }
                
                return Result(text: "", duration: 25.0)
            } else {
                // CAMERA SCARE
                
                DispatchQueue.main.async {
                    playCameraScare()
                }
                
                return Result(text: "", duration: 21.0)
            }
        } else {
        /// COMMON
            if roll > 30 && roll < 36 {
                // door knocking
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8){
                    SoundManager.shared.playSound(fileName: "knockingSFX", fileExtension: "mp3")
                }
                
                return Result(text: defaultResponses.randomElement()!, duration: 5.0)
            } else if roll > 35 && roll < 41 {
                // vine boom + skeleton emoji -> DONE, HASNT TRIED
                SoundManager.shared.playSound(fileName: "boomSFX", fileExtension: "mp3")

                playSkullEmoji()
                
                return Result(text: defaultResponses.randomElement()! + ".💀", duration: 5.0)
            } else if roll > 40 && roll < 46 {
                // huh cat sfx
                SoundManager.shared.playSound(fileName: "huhSFX", fileExtension: "mp3")
                
                return Result(text: defaultResponses.randomElement()!, duration: 5.0)
            } else if roll > 45 && roll < 51 {
                // fah sfx
                SoundManager.shared.playSound(fileName: "fahSFX", fileExtension: "mp3")
                
                return Result(text: defaultResponses.randomElement()!, duration: 5.0)
            } else {
                // NOTHING HAPPENS
                
                return Result(text: defaultResponses.randomElement()!, duration: 5.0)
            }
        }
        
    }
    
    // MARK: - TIMER
    func startTimer(){
        idleTimer?.invalidate()

        idleTimer = Timer.scheduledTimer(withTimeInterval: 8.5, repeats: false) { _ in
            guard !isBusy else { return }
            shakePls = "Shake me" }
    }
    
    // MARK: - TORCH
    //https://levelup.gitconnected.com/how-to-create-a-simple-torch-light-app-with-swiftui-aa921124e65e
    func toggleTorch(on: Bool) {
        guard let device = AVCaptureDevice.default(for: .video) else { return }
        if device.hasTorch {
            do {
                try device.lockForConfiguration()

                device.torchMode = on ? .on : .off

                device.unlockForConfiguration()
            } catch {
                print("Where is ur torch bro")
            }
        } else {
            print("Where is your torch bro")
        }
    }
    
    // MARK: - HAPTIC
    let generator = UIImpactFeedbackGenerator(style: .medium)
    
    func playHeartbeat() {
        guard isHeartbeatActive else { return }

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()

        generator.impactOccurred()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            generator.impactOccurred()
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            generator.impactOccurred()
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            playHeartbeat()
        }
    
    }
    
}

#Preview {
    Magic8BallView()
}
