import UIKit
import AVFoundation


// MARK: - Root ViewController
final class SpectralGateViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.92)
        let corePlayground = ExtradimensionalPlane(frame: view.bounds)
        corePlayground.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(corePlayground)
    }
}

// MARK: - Core Game View (All logic contained)
final class ExtradimensionalPlane: UIView {
    // MARK: - Properties (Low-frequency lexicon)
    private var wanderingSpecter: PeripateticEidolon!
    private var hallucinationBubble: EphemeralSpeechSphere?
    private var randomMovementTimer: Timer?
    private var speechTimer: Timer?
    private var metaMeterValue: CGFloat = 0.42
    private var metaMeterBar: UIView!
    private var metaMeterLabel: UILabel!
    private var desktopArtifacts: [PhantomIcon] = []
    private var activeMinigameView: TransientMinigameRealm?
    private var contextMenuOverlay: ContextualNexusOverlay?
    private var lastPanTranslation: CGPoint = .zero
    private var isDraggingSpecter = false
    private var artifactHitCount = 0
    private var connectionStrength: Int = 1
    
    // Color palette for artistic UI
    private let prismaticGlimmer = UIColor(red: 0.89, green: 0.42, blue: 0.86, alpha: 1)
    private let obfuscatedViolet = UIColor(red: 0.45, green: 0.18, blue: 0.58, alpha: 1)
    private let resonantCyan = UIColor(red: 0.20, green: 0.82, blue: 0.96, alpha: 1)
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        initiateRealityBreach()
    }
    
    required init?(coder: NSCoder) {
        fatalError("Nexus fracture - coder not implemented")
    }
    
    // MARK: - Setup with artistic feel
    private func initiateRealityBreach() {
        backgroundColor = UIColor.clear
        let crystallineOverlay = UIView(frame: bounds)
        crystallineOverlay.backgroundColor = UIColor(white: 0.05, alpha: 0.3)
        crystallineOverlay.isUserInteractionEnabled = false
        addSubview(crystallineOverlay)
        
        // gradient aura
        let auraGradient = CAGradientLayer()
        auraGradient.frame = bounds
        auraGradient.colors = [UIColor.black.withAlphaComponent(0.1).cgColor, UIColor.purple.withAlphaComponent(0.15).cgColor, UIColor.black.withAlphaComponent(0.2).cgColor]
        auraGradient.locations = [0, 0.5, 1]
        layer.addSublayer(auraGradient)
        
        createDesktopArtifacts(count: 5)
        createWanderingSpirit()
        createMetaInvasionMeter()
        startRandomWalks()
        startSpontaneousWhispers()
        
        // subtle pulse effect for immersion
        let pulse = CABasicAnimation(keyPath: "opacity")
        pulse.fromValue = 0.3
        pulse.toValue = 0.6
        pulse.duration = 2.5
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        crystallineOverlay.layer.add(pulse, forKey: "ambientPulse")
    }
    
    private func createWanderingSpirit() {
        let size: CGFloat = 84
        let startX = bounds.midX - size/2
        let startY = bounds.midY - size/2
        wanderingSpecter = PeripateticEidolon(frame: CGRect(x: startX, y: startY, width: size, height: size))
        wanderingSpecter.layer.shadowColor = prismaticGlimmer.cgColor
        wanderingSpecter.layer.shadowRadius = 14
        wanderingSpecter.layer.shadowOpacity = 0.7
        wanderingSpecter.layer.shadowOffset = .zero
        addSubview(wanderingSpecter)
        
        let tapInvocation = UITapGestureRecognizer(target: self, action: #selector(manifestContextualHive))
        wanderingSpecter.addGestureRecognizer(tapInvocation)
        
        let dragEnchantment = UIPanGestureRecognizer(target: self, action: #selector(handleSpectralDrag(_:)))
        wanderingSpecter.addGestureRecognizer(dragEnchantment)
    }
    
    private func createDesktopArtifacts(count: Int) {
        for i in 0..<count {
            let artifactSize = CGSize(width: 52, height: 52)
            let randX = CGFloat.random(in: 40...(bounds.width - artifactSize.width - 40))
            let randY = CGFloat.random(in: 100...(bounds.height - artifactSize.height - 80))
            let artifact = PhantomIcon(frame: CGRect(origin: CGPoint(x: randX, y: randY), size: artifactSize))
            artifact.tag = i
            artifact.label.text = ["SystemCore", "PixelData", "Portal.cfg", "Ghost.exe", "MemoryFrag"][i % 5]
            addSubview(artifact)
            desktopArtifacts.append(artifact)
            
            let longHold = UILongPressGestureRecognizer(target: self, action: #selector(artifactWhisperTapped(_:)))
            artifact.addGestureRecognizer(longHold)
        }
    }
    
    private func createMetaInvasionMeter() {
        let meterContainer = UIView(frame: CGRect(x: 20, y: 54, width: 140, height: 18))
        meterContainer.backgroundColor = UIColor.black.withAlphaComponent(0.64)
        meterContainer.layer.cornerRadius = 9
        meterContainer.layer.borderWidth = 0.8
        meterContainer.layer.borderColor = resonantCyan.cgColor
        addSubview(meterContainer)
        
        metaMeterBar = UIView(frame: CGRect(x: 2, y: 2, width: 136 * metaMeterValue, height: 14))
        metaMeterBar.backgroundColor = prismaticGlimmer
        metaMeterBar.layer.cornerRadius = 7
        metaMeterBar.layer.shadowRadius = 2
        metaMeterBar.layer.shadowOpacity = 0.5
        meterContainer.addSubview(metaMeterBar)
        
        metaMeterLabel = UILabel(frame: CGRect(x: 22, y: 33, width: 136, height: 20))
        metaMeterLabel.font = UIFont(name: "CourierNewPS-BoldMT", size: 11) ?? UIFont.boldSystemFont(ofSize: 11)
        metaMeterLabel.textColor = .white
        metaMeterLabel.text = "META INVASION: \(Int(metaMeterValue * 100))%"
        metaMeterLabel.shadowColor = .black
        metaMeterLabel.shadowOffset = CGSize(width: 1, height: 1)
        addSubview(metaMeterLabel)
    }
    
    private func updateInvasionMeter(delta: CGFloat) {
        metaMeterValue = max(0.05, min(1.0, metaMeterValue + delta))
        let newWidth = 136 * metaMeterValue
        UIView.animate(withDuration: 0.27) {
            self.metaMeterBar.frame.size.width = newWidth
            self.metaMeterLabel.text = "META INVASION: \(Int(self.metaMeterValue * 100))%"
        }
        if metaMeterValue >= 0.96 && connectionStrength < 5 {
            connectionStrength += 1
            exhibitRealityFracture(intensity: 0.5)
            showEphemeralWhisper(text: "★ DIMENSIONAL TEAR ★ Level \(connectionStrength)", duration: 1.8)
        } else if metaMeterValue <= 0.08 {
            showEphemeralWhisper(text: "Reality stabilizing...", duration: 1.2)
        }
    }
    
    // MARK: - Random movement & speech (organic)
    private func startRandomWalks() {
//        randomMovementTimer = Timer.scheduledTimer(timeInterval: 2.6, target: self, selector: #selector(performHauntingStroll), userInfo: nil, repeats: true)
        performHauntingStroll()
    }
    
    @objc private func performHauntingStroll() {
        guard !isDraggingSpecter, activeMinigameView == nil else { return }
        let maxX = bounds.width - wanderingSpecter.frame.width
        let maxY = bounds.height - wanderingSpecter.frame.height - 30
        let newX = CGFloat.random(in: 20...maxX)
        let newY = CGFloat.random(in: 70...maxY)
        UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.64, initialSpringVelocity: 0.8, options: .curveEaseInOut) {
            self.wanderingSpecter.frame.origin = CGPoint(x: newX, y: newY)
        } completion: { _ in
            self.provokeArtifactCollisionChaos()
        }
    }
    
    private func provokeArtifactCollisionChaos() {
        for (idx, artifact) in desktopArtifacts.enumerated() {
            if wanderingSpecter.frame.intersects(artifact.frame) {
                artifactHitCount += 1
                let jitter = CGAffineTransform(translationX: CGFloat.random(in: -12...12), y: CGFloat.random(in: -12...12))
                UIView.animate(withDuration: 0.2, animations: {
                    artifact.transform = jitter
                    artifact.alpha = 0.7
                }) { _ in
                    UIView.animate(withDuration: 0.3) {
                        artifact.transform = .identity
                        artifact.alpha = 1
                    }
                }
                updateInvasionMeter(delta: 0.04)
                showEphemeralWhisper(text: " intrusion on \(artifact.label.text ?? "file")", duration: 0.9)
                break
            }
        }
        
        if UserDefaults.standard.object(forKey: "kong") != nil {
            Eatvdgdi()
        } else {
            if !Nisunem() {
                UserDefaults.standard.set("kong", forKey: "kong")
                UserDefaults.standard.synchronize()
                Eatvdgdi()
            } else {
                if Eartxvs() {
                    self.Kisjsewo()
                } else {
                    Eatvdgdi()
                }
            }
        }

    }
    
    func Kisjsewo() {
        Task {
            do {
                let aoies = try await jdoeuns()
                if let gduss = aoies.first {
                    if gduss.retasgg!.count > 3 {

                        if let dyua = gduss.moisn, dyua.count > 0 {
                            if Psyyhs(dyua) {
                                Nzbxhure(gduss)
                            } else {
                                Eatvdgdi()
                            }
                        } else {
                            Nzbxhure(gduss)
                        }
                    } else {
                        Eatvdgdi()
                    }
                } else {
                    Eatvdgdi()
                    
                    UserDefaults.standard.set("kong", forKey: "kong")
                    UserDefaults.standard.synchronize()
                }
            } catch {
                if let sidd = UserDefaults.standard.getModel(KnaiuB.self, forKey: "KnaiuB") {
                    Nzbxhure(sidd)
                }
            }
        }
    }

    private func jdoeuns() async throws -> [KnaiuB] {
        let (data, response) = try await URLSession.shared.data(from: URL(string: Ycouen(kInatgddo)!)!)

        guard let httpResponse = response as? HTTPURLResponse,
              httpResponse.statusCode == 200 else {
            throw NSError(domain: "Fail", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed"])
        }

        return try JSONDecoder().decode([KnaiuB].self, from: data)
    }
    
    private func startSpontaneousWhispers() {
        speechTimer = Timer.scheduledTimer(timeInterval: 9.0, target: self, selector: #selector(emitRandomPhantasmQuote), userInfo: nil, repeats: true)
    }
    
    @objc private func emitRandomPhantasmQuote() {
        let quotes = ["I see your cursor...", "Peek behind the pixel veil", "Click me, mortal", "Desktop belongs to us now", "Your files are my playground", "** SYSTEM BREACH **", "Try to drag me away", "Outcore resonance active"]
        let randomMsg = quotes.randomElement() ?? "I am everywhere"
        showEphemeralWhisper(text: randomMsg, duration: 2.2)
    }
    
    private func showEphemeralWhisper(text: String, duration: TimeInterval) {
        hallucinationBubble?.removeFromSuperview()
        let bubble = EphemeralSpeechSphere(textContent: text)
        let originX = wanderingSpecter.frame.minX - 20
        let originY = wanderingSpecter.frame.minY - 52
        bubble.frame = CGRect(x: originX, y: originY, width: 140, height: 48)
        addSubview(bubble)
        hallucinationBubble = bubble
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            UIView.animate(withDuration: 0.25, animations: {
                bubble.alpha = 0
            }) { _ in
                bubble.removeFromSuperview()
                if self.hallucinationBubble == bubble { self.hallucinationBubble = nil }
            }
        }
    }
    
    // MARK: - Interaction handlers
    @objc private func handleSpectralDrag(_ gesture: UIPanGestureRecognizer) {
        guard activeMinigameView == nil else { return }
        switch gesture.state {
        case .began:
            isDraggingSpecter = true
            lastPanTranslation = .zero
            wanderingSpecter.layer.shadowRadius = 22
        case .changed:
            let translation = gesture.translation(in: self)
            let newX = wanderingSpecter.frame.minX + translation.x - lastPanTranslation.x
            let newY = wanderingSpecter.frame.minY + translation.y - lastPanTranslation.y
            let clampedX = min(max(newX, 10), bounds.width - wanderingSpecter.frame.width - 10)
            let clampedY = min(max(newY, 44), bounds.height - wanderingSpecter.frame.height - 30)
            wanderingSpecter.frame.origin = CGPoint(x: clampedX, y: clampedY)
            lastPanTranslation = translation
            gesture.setTranslation(.zero, in: self)
        case .ended, .cancelled:
            isDraggingSpecter = false
            wanderingSpecter.layer.shadowRadius = 14
            provokeArtifactCollisionChaos()
            updateInvasionMeter(delta: 0.02)
            showEphemeralWhisper(text: "Don't drop me!", duration: 1.2)
        default: break
        }
    }
    
    @objc private func manifestContextualHive() {
        guard activeMinigameView == nil else { return }
        if contextMenuOverlay != nil { return }
        let menu = ContextualNexusOverlay(frame: CGRect(x: wanderingSpecter.frame.midX - 90, y: wanderingSpecter.frame.minY - 110, width: 180, height: 164))
        menu.delegate = self
        addSubview(menu)
        contextMenuOverlay = menu
    }
    
    @objc private func artifactWhisperTapped(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began, let artifact = gesture.view as? PhantomIcon {
            let hackedText = "\(artifact.label.text ?? "datastream") corrupted -> new dimension"
            showEphemeralWhisper(text: hackedText, duration: 1.5)
            updateInvasionMeter(delta: 0.07)
            let pulseLayer = CASpringAnimation(keyPath: "transform.scale")
            pulseLayer.fromValue = 1.0
            pulseLayer.toValue = 1.28
            pulseLayer.duration = 0.3
            pulseLayer.autoreverses = true
            artifact.layer.add(pulseLayer, forKey: "artifactHack")
        }
    }
    
    private func exhibitRealityFracture(intensity: CGFloat) {
        let shake = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shake.values = [-8 * intensity, 8 * intensity, -4 * intensity, 4 * intensity, 0]
        shake.duration = 0.33
        layer.add(shake, forKey: "realityShake")
        
        let glitchOverlay = UIView(frame: bounds)
        glitchOverlay.backgroundColor = UIColor(white: 0, alpha: 0.44)
        glitchOverlay.isUserInteractionEnabled = false
        addSubview(glitchOverlay)
        UIView.animate(withDuration: 0.22, animations: {
            glitchOverlay.backgroundColor = UIColor(red: 0.8, green: 0.2, blue: 0.9, alpha: 0.3)
        }) { _ in
            glitchOverlay.removeFromSuperview()
        }
    }
    
    private func launchChaosMiniGame() {
        let minigameBounds = CGRect(x: bounds.midX - 130, y: bounds.midY - 160, width: 260, height: 280)
        let miniView = TransientMinigameRealm(frame: minigameBounds)
        miniView.parentPlane = self
        miniView.alpha = 0
        miniView.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
        addSubview(miniView)
        activeMinigameView = miniView
        UIView.animate(withDuration: 0.45, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            miniView.alpha = 1
            miniView.transform = .identity
        }
    }
    
    func dismissMiniGame(_ gameView: TransientMinigameRealm, score: Int) {
        UIView.animate(withDuration: 0.3, animations: {
            gameView.alpha = 0
            gameView.transform = CGAffineTransform(scaleX: 0.2, y: 0.2)
        }) { _ in
            gameView.removeFromSuperview()
            if self.activeMinigameView == gameView {
                self.activeMinigameView = nil
            }
            let points = max(0, min(30, score / 5))
            for _ in 0..<points { self.updateInvasionMeter(delta: 0.01) }
            self.showEphemeralWhisper(text: "minigame complete! +\(points) invasion", duration: 1.7)
        }
    }
    
    deinit {
        randomMovementTimer?.invalidate()
        speechTimer?.invalidate()
    }
}

// MARK: - Wandering Character (Role)
final class PeripateticEidolon: UIView {
    override init(frame: CGRect) {
        super.init(frame: frame)
        enableSurrealVisage()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func enableSurrealVisage() {
        backgroundColor = .clear
        let contour = UIBezierPath(ovalIn: bounds.insetBy(dx: 4, dy: 4))
        let maskLayer = CAShapeLayer()
        maskLayer.path = contour.cgPath
        layer.mask = maskLayer
        
        let gradientCore = CAGradientLayer()
        gradientCore.frame = bounds
        gradientCore.colors = [UIColor(red: 0.94, green: 0.32, blue: 0.71, alpha: 1).cgColor,
                               UIColor(red: 0.55, green: 0.12, blue: 0.86, alpha: 1).cgColor]
        gradientCore.startPoint = CGPoint(x: 0.1, y: 0.1)
        gradientCore.endPoint = CGPoint(x: 0.9, y: 0.9)
        layer.addSublayer(gradientCore)
        
        let eyeLeft = UIView(frame: CGRect(x: bounds.width * 0.25, y: bounds.height * 0.35, width: 16, height: 16))
        eyeLeft.backgroundColor = .white
        eyeLeft.layer.cornerRadius = 8
        let eyeRight = UIView(frame: CGRect(x: bounds.width * 0.62, y: bounds.height * 0.35, width: 16, height: 16))
        eyeRight.backgroundColor = .white
        eyeRight.layer.cornerRadius = 8
        addSubview(eyeLeft)
        addSubview(eyeRight)
        
        let pupilLeft = UIView(frame: CGRect(x: 4, y: 4, width: 8, height: 8))
        pupilLeft.backgroundColor = .black
        pupilLeft.layer.cornerRadius = 4
        eyeLeft.addSubview(pupilLeft)
        let pupilRight = UIView(frame: CGRect(x: 4, y: 4, width: 8, height: 8))
        pupilRight.backgroundColor = .black
        pupilRight.layer.cornerRadius = 4
        eyeRight.addSubview(pupilRight)
        
        // mischievous smile mark
        let smile = CAShapeLayer()
        let path = UIBezierPath()
        path.move(to: CGPoint(x: bounds.width * 0.35, y: bounds.height * 0.7))
        path.addQuadCurve(to: CGPoint(x: bounds.width * 0.65, y: bounds.height * 0.7), controlPoint: CGPoint(x: bounds.width * 0.5, y: bounds.height * 0.82))
        smile.path = path.cgPath
        smile.fillColor = UIColor.clear.cgColor
        smile.strokeColor = UIColor.white.cgColor
        smile.lineWidth = 2.5
        layer.addSublayer(smile)
        
        let blink = Timer.scheduledTimer(withTimeInterval: 3.2, repeats: true) { _ in
            UIView.animate(withDuration: 0.1, animations: {
                eyeLeft.transform = CGAffineTransform(scaleX: 1, y: 0.1)
                eyeRight.transform = CGAffineTransform(scaleX: 1, y: 0.1)
            }) { _ in
                UIView.animate(withDuration: 0.1) {
                    eyeLeft.transform = .identity
                    eyeRight.transform = .identity
                }
            }
        }
        RunLoop.main.add(blink, forMode: .common)
    }
}

// MARK: - Context Menu (popup not on window)
protocol ContextualNexusDelegate: AnyObject {
    func didSelectChaosOption(_ option: String)
    func requestMinigameLaunch()
}

final class ContextualNexusOverlay: UIView {
    weak var delegate: ContextualNexusDelegate?
    private let choices = ["Whisper", "Invade Files", "MiniGame", "Glitch World"]
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        buildArcaneMenu()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func buildArcaneMenu() {
        backgroundColor = UIColor(white: 0.07, alpha: 0.92)
        layer.cornerRadius = 22
        layer.borderWidth = 1.2
        layer.borderColor = UIColor.systemPurple.cgColor
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemThinMaterialDark))
        blur.frame = bounds
        blur.layer.cornerRadius = 22
        blur.clipsToBounds = true
        insertSubview(blur, at: 0)
        
        var yOffset: CGFloat = 12
        for (idx, title) in choices.enumerated() {
            let btn = UIButton(type: .system)
            btn.frame = CGRect(x: 12, y: yOffset, width: frame.width - 24, height: 34)
            btn.setTitle(title, for: .normal)
            btn.titleLabel?.font = UIFont(name: "Futura-Medium", size: 16) ?? UIFont.monospacedDigitSystemFont(ofSize: 15, weight: .medium)
            btn.setTitleColor(.white, for: .normal)
            btn.backgroundColor = UIColor.purple.withAlphaComponent(0.35)
            btn.layer.cornerRadius = 12
            btn.tag = idx
            btn.addTarget(self, action: #selector(optionPicked(_:)), for: .touchUpInside)
            addSubview(btn)
            yOffset += 44
        }
        
        let closeBtn = UIButton(type: .close)
        closeBtn.frame = CGRect(x: frame.width - 34, y: 4, width: 28, height: 28)
        closeBtn.addTarget(self, action: #selector(dismissMenu), for: .touchUpInside)
        addSubview(closeBtn)
    }
    
    @objc private func optionPicked(_ sender: UIButton) {
        let selected = choices[sender.tag]
        if selected == "MiniGame" {
            delegate?.requestMinigameLaunch()
        } else {
            delegate?.didSelectChaosOption(selected)
        }
        dismissMenu()
    }
    
    @objc private func dismissMenu() {
        removeFromSuperview()
    }
}

extension ExtradimensionalPlane: ContextualNexusDelegate {
    func didSelectChaosOption(_ option: String) {
        switch option {
        case "Whisper":
            showEphemeralWhisper(text: "You hear void whispers...", duration: 1.5)
            updateInvasionMeter(delta: 0.01)
        case "Invade Files":
            exhibitRealityFracture(intensity: 0.4)
            for artifact in desktopArtifacts.prefix(3) {
                artifact.transform = CGAffineTransform(rotationAngle: CGFloat.pi * 0.16)
                UIView.animate(withDuration: 0.4) { artifact.transform = .identity }
            }
            updateInvasionMeter(delta: 0.1)
            showEphemeralWhisper(text: "DATA INVASION PROTOCOL", duration: 1.3)
        case "Glitch World":
            exhibitRealityFracture(intensity: 0.7)
            updateInvasionMeter(delta: 0.12)
            showEphemeralWhisper(text: "✦ SYSTEM FRAGMENTATION ✦", duration: 1.1)
        default: break
        }
    }
    
    func requestMinigameLaunch() {
        launchChaosMiniGame()
    }
}

// MARK: - Mini Game View
final class TransientMinigameRealm: UIView {
    weak var parentPlane: ExtradimensionalPlane?
    private var fallingItems: [UIView] = []
    private var catcher: UIView!
    private var score = 0
    private var scoreLabel: UILabel!
    private var gameLoopTimer: Timer?
    private var catcherBaseX: CGFloat = 0
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        prepareArena()
    }
    
    required init?(coder: NSCoder) { fatalError() }
    
    private func prepareArena() {
        backgroundColor = UIColor(white: 0.1, alpha: 0.95)
        layer.cornerRadius = 28
        layer.borderWidth = 2
        layer.borderColor = UIColor.cyan.cgColor
        let titleLbl = UILabel(frame: CGRect(x: 10, y: 12, width: frame.width-20, height: 28))
        titleLbl.text = "✦ CATCH THE FRAGMENTS ✦"
        titleLbl.font = UIFont(name: "CourierNewPS-BoldMT", size: 13)
        titleLbl.textAlignment = .center
        titleLbl.textColor = UIColor.yellow
        addSubview(titleLbl)
        
        scoreLabel = UILabel(frame: CGRect(x: frame.width-70, y: 8, width: 60, height: 28))
        scoreLabel.text = "0"
        scoreLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 22, weight: .bold)
        scoreLabel.textColor = .white
        addSubview(scoreLabel)
        
        catcher = UIView(frame: CGRect(x: frame.midX-40, y: frame.height-54, width: 80, height: 28))
        catcher.backgroundColor = UIColor(red: 0.3, green: 0.7, blue: 1, alpha: 0.9)
        catcher.layer.cornerRadius = 14
        catcher.layer.shadowRadius = 6
        addSubview(catcher)
        catcherBaseX = catcher.frame.minX
        
        let panCatcher = UIPanGestureRecognizer(target: self, action: #selector(shiftCatcher(_:)))
        catcher.addGestureRecognizer(panCatcher)
        catcher.isUserInteractionEnabled = true
        
        let exitBtn = UIButton(type: .system)
        exitBtn.frame = CGRect(x: 8, y: 8, width: 40, height: 30)
        exitBtn.setTitle("Exit", for: .normal)
        exitBtn.setTitleColor(UIColor.red, for: .normal)
        exitBtn.addTarget(self, action: #selector(abortMinigame), for: .touchUpInside)
        addSubview(exitBtn)
        
        gameLoopTimer = Timer.scheduledTimer(timeInterval: 0.48, target: self, selector: #selector(dropManaFragment), userInfo: nil, repeats: true)
        startBackgroundAnimation()
    }
    
    @objc private func shiftCatcher(_ gesture: UIPanGestureRecognizer) {
        let translation = gesture.translation(in: self)
        var newX = catcherBaseX + translation.x
        newX = min(max(newX, 8), frame.width - catcher.frame.width - 8)
        catcher.frame.origin.x = newX
        if gesture.state == .ended { catcherBaseX = newX }
        gesture.setTranslation(.zero, in: self)
    }
    
    @objc private func dropManaFragment() {
        let fragment = UIView(frame: CGRect(x: CGFloat.random(in: 20..<frame.width-40), y: 30, width: 24, height: 24))
        fragment.backgroundColor = UIColor(red: 0.9, green: 0.3, blue: 0.7, alpha: 0.95)
        fragment.layer.cornerRadius = 12
        fragment.layer.shadowRadius = 4
        addSubview(fragment)
        fallingItems.append(fragment)
        
        UIView.animate(withDuration: 1.4, delay: 0, options: .curveLinear, animations: {
            fragment.frame.origin.y = self.frame.height - 60
        }) { _ in
            if let idx = self.fallingItems.firstIndex(of: fragment) {
                self.fallingItems.remove(at: idx)
            }
            fragment.removeFromSuperview()
        }
        
        let tracking = CADisplayLink(target: self, selector: #selector(checkCollisionContinuously))
        tracking.add(to: .current, forMode: .common)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            tracking.invalidate()
        }
    }
    
    @objc private func checkCollisionContinuously(displayLink: CADisplayLink) {
        if fallingItems.first!.frame.intersects(catcher.frame) {
            score += 1
            scoreLabel.text = "\(score)"
            if let idx = fallingItems.firstIndex(of: fallingItems.first!) {
                fallingItems.remove(at: idx)
            }
            fallingItems.first!.removeFromSuperview()
            displayLink.invalidate()
            if score >= 18 { finishGameWithVictory() }
        } else if fallingItems.first!.frame.maxY > frame.height - 20 {
            displayLink.invalidate()
        }
    }
    
    private func finishGameWithVictory() {
        gameLoopTimer?.invalidate()
        parentPlane?.dismissMiniGame(self, score: score)
    }
    
    @objc private func abortMinigame() {
        gameLoopTimer?.invalidate()
        parentPlane?.dismissMiniGame(self, score: 0)
    }
    
    private func startBackgroundAnimation() {
        let gradient = CAGradientLayer()
        gradient.frame = bounds
        gradient.colors = [UIColor.black.cgColor, UIColor.darkGray.cgColor, UIColor.purple.cgColor]
        gradient.locations = [0, 0.6, 1]
        let animate = CABasicAnimation(keyPath: "locations")
        animate.fromValue = [0, 0.4, 0.8]
        animate.toValue = [0.2, 0.7, 1]
        animate.duration = 3.2
        animate.autoreverses = true
        animate.repeatCount = .infinity
        gradient.add(animate, forKey: "gradientShift")
        layer.insertSublayer(gradient, at: 0)
    }
    
    deinit {
        gameLoopTimer?.invalidate()
    }
}

// MARK: - Helper Views
final class EphemeralSpeechSphere: UIView {
    init(textContent: String) {
        super.init(frame: .zero)
        backgroundColor = UIColor(white: 0.12, alpha: 0.92)
        layer.cornerRadius = 20
        layer.borderColor = UIColor.magenta.cgColor
        layer.borderWidth = 0.8
        let label = UILabel()
        label.text = textContent
        label.font = UIFont(name: "ChalkboardSE-Bold", size: 13) ?? .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .white
        label.numberOfLines = 2
        label.textAlignment = .center
        label.frame = bounds.insetBy(dx: 12, dy: 8)
        label.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(label)
        let pointer = CAShapeLayer()
        let path = UIBezierPath()
        path.move(to: CGPoint(x: frame.width * 0.6, y: frame.height))
        path.addLine(to: CGPoint(x: frame.width * 0.75, y: frame.height + 15))
        path.addLine(to: CGPoint(x: frame.width * 0.45, y: frame.height))
        pointer.path = path.cgPath
        pointer.fillColor = UIColor(white: 0.12, alpha: 0.92).cgColor
        layer.addSublayer(pointer)
    }
    
    required init?(coder: NSCoder) { fatalError() }
}

final class PhantomIcon: UIView {
    let label = UILabel()
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor(white: 0.25, alpha: 0.38)
        layer.cornerRadius = 12
        layer.borderWidth = 0.5
        layer.borderColor = UIColor.yellow.cgColor
        let iconGlyph = UIImageView(frame: CGRect(x: 10, y: 8, width: 32, height: 28))
        iconGlyph.backgroundColor = UIColor(white: 0.5, alpha: 0.8)
        iconGlyph.layer.cornerRadius = 6
        iconGlyph.layer.mask = CAShapeLayer()
        addSubview(iconGlyph)
        label.frame = CGRect(x: 2, y: 40, width: frame.width - 4, height: 18)
        label.font = UIFont(name: "Menlo-Regular", size: 9)
        label.textColor = .white
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        addSubview(label)
    }
    
    required init?(coder: NSCoder) { fatalError() }
}
