//
//  PegGardenScene.swift
//  DF848b
//

import SpriteKit

class PegGardenScene: SKScene {
    static let designWidth: CGFloat = 390
    static let designHeight: CGFloat = 844
    
    var layout: LevelLayout
    var gameState: GameState?
    var onRelicCollected: ((RelicType) -> Void)?
    var onTargetReached: (() -> Void)?
    var onVoidHit: (() -> Void)?
    
    private var orb: SKShapeNode?
    private var isOrbActive = false
    private var launchAngle: CGFloat = 0
    private var launchPower: CGFloat = 0.5
    private var hasTriggeredOffScreen = false
    private var hasLevelEnded = false
    private var launchTime: CFTimeInterval = 0
    
    private var scaleX: CGFloat { size.width / Self.designWidth }
    private var scaleY: CGFloat { size.height / Self.designHeight }
    
    init(size: CGSize, layout: LevelLayout) {
        self.layout = layout
        super.init(size: size)
        scaleMode = .resizeFill
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMove(to view: SKView) {
        setupPhysics()
        setupBackground()
        setupLevel()
        setupBoundaries()
    }
    
    private var objectScale: CGFloat { min(scaleX, scaleY) }
    
    override func update(_ currentTime: TimeInterval) {
        guard let orb = orb, isOrbActive, let body = orb.physicsBody else { return }
        
        let maxSpeed: CGFloat = 280
        let v = body.velocity
        let speed = sqrt(v.dx * v.dx + v.dy * v.dy)
        if speed > maxSpeed {
            let scale = maxSpeed / speed
            body.velocity = CGVector(dx: v.dx * scale, dy: v.dy * scale)
        }
        
        let margin: CGFloat = 40
        if !hasLevelEnded, !hasTriggeredOffScreen,
           (orb.position.x < -margin || orb.position.x > size.width + margin ||
            orb.position.y < -margin || orb.position.y > size.height + margin) {
            hasLevelEnded = true
            hasTriggeredOffScreen = true
            onVoidHit?()
        }
    }
    
    private func scenePoint(fromLayout layoutPoint: CGPoint) -> CGPoint {
        CGPoint(
            x: layoutPoint.x * scaleX,
            y: size.height - layoutPoint.y * scaleY
        )
    }
    
    private func sceneRect(fromLayout layoutRect: CGRect) -> CGRect {
        CGRect(
            x: layoutRect.origin.x * scaleX,
            y: size.height - (layoutRect.origin.y + layoutRect.height) * scaleY,
            width: layoutRect.width * scaleX,
            height: layoutRect.height * scaleY
        )
    }
    
    private func setupBoundaries() {
        let boundary = SKPhysicsBody(edgeLoopFrom: CGRect(origin: .zero, size: size))
        boundary.categoryBitMask = PhysicsCategory.none
        boundary.collisionBitMask = PhysicsCategory.orb
        boundary.friction = 0.2
        physicsBody = boundary
    }
    
    private func setupPhysics() {
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8)
        physicsWorld.contactDelegate = self
    }
    
    private func setupBackground() {
        backgroundColor = SKColor(red: 0.027, green: 0.039, blue: 0.094, alpha: 1.0)
        
        for i in 0..<Int(size.width / 50) {
            let line = SKShapeNode(rectOf: CGSize(width: 1, height: size.height))
            line.strokeColor = SKColor.white.withAlphaComponent(0.05)
            line.position = CGPoint(x: CGFloat(i) * 50, y: size.height / 2)
            addChild(line)
        }
    }
    
    private func setupLevel() {
        for position in layout.pegPositions {
            let peg = createPeg(at: scenePoint(fromLayout: position))
            addChild(peg)
        }
        
        for position in layout.gatePositions {
            let gate = createGate(at: scenePoint(fromLayout: position))
            addChild(gate)
        }
        
        for position in layout.padPositions {
            let pad = createBouncePad(at: scenePoint(fromLayout: position))
            addChild(pad)
        }
        
        for position in layout.wellPositions {
            let well = createGravityWell(at: scenePoint(fromLayout: position))
            addChild(well)
        }
        
        let target = createTargetZone(rect: sceneRect(fromLayout: layout.targetZone))
        addChild(target)
        
        for rect in layout.voidTiles {
            let void = createVoidTile(rect: sceneRect(fromLayout: rect))
            addChild(void)
        }
        
        for (index, position) in layout.relicPositions.enumerated() {
            if index < layout.relicTypes.count {
                let relic = createRelic(at: scenePoint(fromLayout: position), type: layout.relicTypes[index])
                addChild(relic)
            }
        }
        
        let launchY = size.height - 40 * scaleY
        let launchZone = SKShapeNode(rectOf: CGSize(width: 100 * scaleX, height: 20 * scaleY))
        launchZone.fillColor = SKColor.blue.withAlphaComponent(0.3)
        launchZone.strokeColor = SKColor.blue
        launchZone.position = CGPoint(x: size.width / 2, y: launchY)
        addChild(launchZone)
    }
    
    func launchOrb(angle: Double, power: Double) {
        guard !isOrbActive else { return }
        
        isOrbActive = true
        launchAngle = CGFloat(angle)
        launchPower = CGFloat(power)
        
        launchTime = CACurrentMediaTime()
        let launchY = size.height - 40 * scaleY
        let orb = createOrb()
        orb.position = CGPoint(x: size.width / 2, y: launchY)
        addChild(orb)
        self.orb = orb
        
        let radians = launchAngle * .pi / 180
        let maxLaunchSpeed: CGFloat = 220
        let velocity = launchPower * maxLaunchSpeed
        orb.physicsBody?.velocity = CGVector(
            dx: sin(radians) * velocity,
            dy: cos(radians) * velocity
        )
    }
    
    func usePulse() {
        guard let orb = orb, isOrbActive, let body = orb.physicsBody else { return }
        
        let v = body.velocity
        let speed = sqrt(v.dx * v.dx + v.dy * v.dy)
        
        if speed < 15 {
            let nudge: CGFloat = 18
            body.applyImpulse(CGVector(dx: nudge * 0.15, dy: -nudge))
        } else {
            let nx = v.dx / speed
            let ny = v.dy / speed
            let perpX = -ny
            let perpY = nx
            let nudgeMagnitude: CGFloat = 14
            body.applyImpulse(CGVector(dx: perpX * nudgeMagnitude, dy: perpY * nudgeMagnitude))
        }
    }
    
    func resetLevel() {
        orb?.removeFromParent()
        orb = nil
        isOrbActive = false
        hasTriggeredOffScreen = false
        hasLevelEnded = false
        launchTime = 0
    }
    
    private func createOrb() -> SKShapeNode {
        let r: CGFloat = 15 * objectScale
        let orb = SKShapeNode(circleOfRadius: r)
        orb.fillColor = SKColor(red: 0.176, green: 0.482, blue: 1.0, alpha: 1.0)
        orb.strokeColor = SKColor(red: 1.0, green: 0.690, blue: 0.125, alpha: 0.8)
        orb.lineWidth = 3 * objectScale
        
        let glow = SKShapeNode(circleOfRadius: r * 1.33)
        glow.fillColor = SKColor(red: 0.176, green: 0.482, blue: 1.0, alpha: 0.3)
        glow.strokeColor = .clear
        orb.addChild(glow)
        
        orb.physicsBody = SKPhysicsBody(circleOfRadius: r)
        orb.physicsBody?.categoryBitMask = PhysicsCategory.orb
        orb.physicsBody?.contactTestBitMask = PhysicsCategory.relic | PhysicsCategory.target | PhysicsCategory.void
        orb.physicsBody?.collisionBitMask = PhysicsCategory.peg | PhysicsCategory.gate | PhysicsCategory.pad | PhysicsCategory.well
        orb.physicsBody?.restitution = 0.5
        orb.physicsBody?.friction = 0.3
        orb.physicsBody?.linearDamping = 0.1
        orb.physicsBody?.allowsRotation = false
        
        return orb
    }
    
    private func createPeg(at position: CGPoint) -> SKShapeNode {
        let r: CGFloat = 8 * objectScale
        let peg = SKShapeNode(circleOfRadius: r)
        peg.fillColor = SKColor(red: 0.541, green: 0.239, blue: 1.0, alpha: 1.0)
        peg.strokeColor = SKColor.white.withAlphaComponent(0.5)
        peg.position = position
        
        peg.physicsBody = SKPhysicsBody(circleOfRadius: r)
        peg.physicsBody?.categoryBitMask = PhysicsCategory.peg
        peg.physicsBody?.collisionBitMask = PhysicsCategory.orb
        peg.physicsBody?.isDynamic = false
        peg.physicsBody?.restitution = 0.8
        
        return peg
    }
    
    private func createGate(at position: CGPoint) -> SKShapeNode {
        let w: CGFloat = 60 * objectScale
        let h: CGFloat = 10 * objectScale
        let gate = SKShapeNode(rectOf: CGSize(width: w, height: h))
        gate.fillColor = SKColor(red: 1.0, green: 0.690, blue: 0.125, alpha: 1.0)
        gate.strokeColor = SKColor.white.withAlphaComponent(0.3)
        gate.position = position
        
        gate.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: w, height: h))
        gate.physicsBody?.categoryBitMask = PhysicsCategory.gate
        gate.physicsBody?.collisionBitMask = PhysicsCategory.orb
        gate.physicsBody?.isDynamic = false
        gate.physicsBody?.restitution = 0.7
        
        return gate
    }
    
    private func createBouncePad(at position: CGPoint) -> SKShapeNode {
        let w: CGFloat = 80 * objectScale
        let h: CGFloat = 15 * objectScale
        let pad = SKShapeNode(rectOf: CGSize(width: w, height: h))
        pad.fillColor = SKColor(red: 0.176, green: 0.482, blue: 1.0, alpha: 0.8)
        pad.strokeColor = SKColor.white.withAlphaComponent(0.5)
        pad.position = position
        
        pad.physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: w, height: h))
        pad.physicsBody?.categoryBitMask = PhysicsCategory.pad
        pad.physicsBody?.collisionBitMask = PhysicsCategory.orb
        pad.physicsBody?.isDynamic = false
        pad.physicsBody?.restitution = 1.5
        
        return pad
    }
    
    private func createGravityWell(at position: CGPoint) -> SKShapeNode {
        let r: CGFloat = 30 * objectScale
        let well = SKShapeNode(circleOfRadius: r)
        well.fillColor = SKColor(red: 1.0, green: 0.231, blue: 0.361, alpha: 0.3)
        well.strokeColor = SKColor.red.withAlphaComponent(0.6)
        well.position = position
        
        well.physicsBody = SKPhysicsBody(circleOfRadius: r)
        well.physicsBody?.categoryBitMask = PhysicsCategory.well
        well.physicsBody?.collisionBitMask = PhysicsCategory.orb
        well.physicsBody?.isDynamic = false
        
        let field = SKFieldNode.radialGravityField()
        field.strength = -2.0
        field.region = SKRegion(radius: Float(r))
        well.addChild(field)
        
        return well
    }
    
    private func createTargetZone(rect: CGRect) -> SKShapeNode {
        let target = SKShapeNode(rectOf: rect.size)
        target.fillColor = SKColor.green.withAlphaComponent(0.3)
        target.strokeColor = SKColor.green
        target.lineWidth = 3
        target.position = CGPoint(x: rect.midX, y: rect.midY)
        
        target.physicsBody = SKPhysicsBody(rectangleOf: rect.size)
        target.physicsBody?.categoryBitMask = PhysicsCategory.target
        target.physicsBody?.isDynamic = false
        target.physicsBody?.collisionBitMask = PhysicsCategory.orb
        
        return target
    }
    
    private func createVoidTile(rect: CGRect) -> SKShapeNode {
        let void = SKShapeNode(rectOf: rect.size)
        void.fillColor = SKColor.black.withAlphaComponent(0.7)
        void.strokeColor = SKColor.red
        void.lineWidth = 2
        void.position = CGPoint(x: rect.midX, y: rect.midY)
        
        void.physicsBody = SKPhysicsBody(rectangleOf: rect.size)
        void.physicsBody?.categoryBitMask = PhysicsCategory.void
        void.physicsBody?.isDynamic = false
        void.physicsBody?.collisionBitMask = PhysicsCategory.orb
        
        return void
    }
    
    private func createRelic(at position: CGPoint, type: RelicType) -> SKShapeNode {
        let r: CGFloat = 12 * objectScale
        let relic = SKShapeNode(circleOfRadius: r)
        relic.fillColor = SKColor(red: 1.0, green: 0.690, blue: 0.125, alpha: 1.0)
        relic.strokeColor = SKColor.white
        relic.position = position
        
        let label = SKLabelNode(text: "★")
        label.fontSize = max(12, 16 * objectScale)
        label.verticalAlignmentMode = .center
        relic.addChild(label)
        
        relic.physicsBody = SKPhysicsBody(circleOfRadius: r)
        relic.physicsBody?.categoryBitMask = PhysicsCategory.relic
        relic.physicsBody?.isDynamic = false
        
        relic.userData = ["type": type]
        
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.5),
            SKAction.scale(to: 1.0, duration: 0.5)
        ])
        relic.run(SKAction.repeatForever(pulse))
        
        return relic
    }
}

extension PegGardenScene: SKPhysicsContactDelegate {
    func didBegin(_ contact: SKPhysicsContact) {
        let nodeA = contact.bodyA.node
        let nodeB = contact.bodyB.node
        
        if let orb = nodeA as? SKShapeNode, orb == self.orb {
            handleOrbContact(with: nodeB)
        } else if let orb = nodeB as? SKShapeNode, orb == self.orb {
            handleOrbContact(with: nodeA)
        }
    }
    
    private func handleOrbContact(with node: SKNode?) {
        guard let node = node else { return }
        if hasLevelEnded { return }
        
        if node.physicsBody?.categoryBitMask == PhysicsCategory.relic {
            if let relicType = node.userData?["type"] as? RelicType {
                onRelicCollected?(relicType)
                node.removeFromParent()
            }
        } else if node.physicsBody?.categoryBitMask == PhysicsCategory.target {
            let minFlightTime: CFTimeInterval = 0.35
            if CACurrentMediaTime() - launchTime >= minFlightTime {
                hasLevelEnded = true
                onTargetReached?()
            }
        } else if node.physicsBody?.categoryBitMask == PhysicsCategory.void {
            hasLevelEnded = true
            onVoidHit?()
        }
    }
}

struct PhysicsCategory {
    static let none: UInt32 = 0
    static let orb: UInt32 = 0b1
    static let peg: UInt32 = 0b10
    static let gate: UInt32 = 0b100
    static let pad: UInt32 = 0b1000
    static let well: UInt32 = 0b10000
    static let target: UInt32 = 0b100000
    static let void: UInt32 = 0b1000000
    static let relic: UInt32 = 0b10000000
}
