//
//  PromptyMascot.swift
//  Promptly
//

import SwiftUI

/// Prompty, the animated mascot.
///
/// Built the way Duolingo builds its Rive characters: a rig of separate sprites
/// (head, body, arms, legs, eyes, mouth) that rotate around real joint pivots, driven by
/// independent motion layers that are added together every frame:
/// - **Idle**: breathing, sway, and arms/head that lag the body (overlapping action).
/// - **Look**: the eyes dart to a new spot first, then the head turns to follow.
/// - **Blink**: blinks at random times, sometimes twice in a row.
/// - **Reaction**: one-shot moves (celebrate, wave, giggle) with anticipation,
///   squash and stretch, and follow-through.
///
/// The sprites are temporary and live in `Assets.xcassets/Temporary/Prompty`.
struct PromptyMascot: View {
    /// On-screen height of the character in points.
    var height: CGFloat = 230
    /// The first move Prompty makes after popping in.
    var greeting: PromptyReaction = .wave

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate = Date()
    @State private var reactions: [PromptyActiveReaction] = []
    @State private var tapCount = 0

    private let tapCycle: [PromptyReaction] = [.celebrate, .giggle, .wave]

    var body: some View {
        let scale = height / PromptyRig.stage.height
        TimelineView(.animation) { context in
            let time = context.date.timeIntervalSince(startDate)
            PromptyStage(pose: PromptyMotion.pose(at: time, reactions: reactions, reduceMotion: reduceMotion))
        }
        .frame(width: PromptyRig.stage.width, height: PromptyRig.stage.height)
        .scaleEffect(scale)
        .frame(width: PromptyRig.stage.width * scale, height: height)
        .contentShape(Rectangle())
        .onTapGesture(perform: react)
        .sensoryFeedback(.impact(weight: .light), trigger: tapCount)
        .onAppear {
            // Pop in, then greet (a wave by default).
            startDate = Date()
            reactions = [PromptyActiveReaction(kind: greeting, start: 0.7)]
        }
        .accessibilityElement()
        .accessibilityLabel("Prompty, your prompting guide")
        .accessibilityHint("Makes Prompty react")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction(.default, react)
    }

    /// Plays the next reaction. If one is already playing, the new one is queued
    /// right after it so taps never feel ignored and poses never snap.
    private func react() {
        let now = Date().timeIntervalSince(startDate)
        // Allow at most one queued reaction.
        guard !reactions.contains(where: { $0.start > now }) else { return }
        let busyUntil = reactions.map(\.end).max() ?? 0
        let kind = tapCycle[tapCount % tapCycle.count]
        tapCount += 1
        reactions = reactions.filter { $0.end > now - 2 }
            + [PromptyActiveReaction(kind: kind, start: max(now, busyUntil))]
    }
}

// MARK: - Rig

/// Sprite layout from the Prompty character kit: a 512 × 653 px stage, with each part's
/// origin in stage pixels and its pivot normalized within the sprite.
enum PromptyRig {
    static let stage = CGSize(width: 512, height: 653)

    struct Part {
        let image: String
        let frame: CGRect
        let pivot: UnitPoint

        init(_ image: String, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat, pivot: UnitPoint) {
            self.image = image
            self.frame = CGRect(x: x, y: y, width: width, height: height)
            self.pivot = pivot
        }

        /// The pivot in stage unit space, used to anchor transforms on full-stage layers.
        var anchor: UnitPoint {
            UnitPoint(
                x: (frame.minX + frame.width * pivot.x) / stage.width,
                y: (frame.minY + frame.height * pivot.y) / stage.height
            )
        }
    }

    static let head = Part("prompty_head", 66, 7, 345, 325, pivot: UnitPoint(x: 0.542, y: 0.951))
    static let body = Part("prompty_body", 98, 312, 302, 248, pivot: UnitPoint(x: 0.513, y: 0.593))
    static let mouth = Part("prompty_face_smile", 217, 243, 85, 56, pivot: UnitPoint(x: 0.506, y: 0.5))
    static let armLeft = Part("prompty_hand_left", 21, 316, 141, 177, pivot: UnitPoint(x: 0.787, y: 0.169))
    static let armRight = Part("prompty_hand_right", 341, 316, 138, 177, pivot: UnitPoint(x: 0.239, y: 0.169))
    static let eyeLeft = Part("prompty_eye_left", 196, 164, 38, 67, pivot: UnitPoint(x: 0.487, y: 0.507))
    static let eyeRight = Part("prompty_eye_right", 299, 164, 36, 66, pivot: UnitPoint(x: 0.486, y: 0.5))
    static let legLeft = Part("prompty_leg_left", 121, 543, 131, 102, pivot: UnitPoint(x: 0.511, y: 0.147))
    static let legRight = Part("prompty_leg_right", 249, 544, 132, 101, pivot: UnitPoint(x: 0.492, y: 0.139))

    /// Where the feet touch the ground; squash, stretch and lean happen around this point.
    static let feet = UnitPoint(x: 0.5, y: 645 / 653)
    /// Bottom of the torso; breathing stretches the body up from here.
    static let waist = UnitPoint(x: 0.5, y: 560 / 653)
}

// MARK: - Pose

/// Everything that can move on the rig. Values are in stage pixels and degrees,
/// and every layer adds its own offsets on top of the neutral pose.
struct PromptyPose {
    var rootY = 0.0
    var squashX = 1.0
    var squashY = 1.0
    var lean = 0.0
    var bodyStretch = 0.0
    var headY = 0.0
    var headTilt = 0.0
    var armLeft = 0.0
    var armRight = 0.0
    var legLeft = 0.0
    var legRight = 0.0
    var eyeOffset = CGSize.zero
    var faceShift = CGSize.zero
    var eyeOpen = 1.0
    var mouthScale = 1.0
    var introScale = 1.0
    var opacity = 1.0
    var confettiAge: Double?
}

// MARK: - Motion

enum PromptyReaction {
    case celebrate, wave, giggle

    var duration: Double {
        switch self {
        case .celebrate: 1.5
        case .wave: 2.0
        case .giggle: 1.0
        }
    }
}

struct PromptyActiveReaction {
    let kind: PromptyReaction
    /// Seconds since the mascot appeared.
    let start: Double
    var end: Double { start + kind.duration }
}

/// Pure functions of time, so every frame is deterministic and nothing has to be
/// stored between frames (random timing comes from a hash of the time slot).
enum PromptyMotion {
    static func pose(at time: Double, reactions: [PromptyActiveReaction], reduceMotion: Bool) -> PromptyPose {
        var pose = PromptyPose()
        pose.eyeOpen = blink(at: time)
        guard !reduceMotion else { return pose }

        intro(time, &pose)
        idle(time, &pose)

        // Reactions look straight at the person, so fade the wandering gaze out while one plays.
        var focus = 0.0
        for reaction in reactions {
            let local = time - reaction.start
            guard local >= 0 else { continue }
            if reaction.kind == .celebrate, local > 0.16, local < 1.8 {
                pose.confettiAge = local - 0.16
            }
            guard local < reaction.kind.duration else { continue }
            focus = max(focus, min(clamp01(local / 0.15), clamp01((reaction.kind.duration - local) / 0.3)))
            switch reaction.kind {
            case .celebrate: celebrate(local, &pose)
            case .wave: wave(local, &pose)
            case .giggle: giggle(local, &pose)
            }
        }
        look(time, attention: 1 - focus, &pose)
        return pose
    }

    /// Pops up from the ground with a springy overshoot.
    private static func intro(_ t: Double, _ pose: inout PromptyPose) {
        guard t < 1.5 else { return }
        pose.introScale = 1 - exp(-6.5 * t) * cos(11 * t)
        pose.opacity = clamp01(t * 6)
    }

    private static func idle(_ t: Double, _ pose: inout PromptyPose) {
        let period = 3.4
        let breath = sin(2 * .pi * t / period)
        pose.bodyStretch += 0.018 * breath
        // Arms and head trail the breath slightly, so the motion ripples through the body.
        let trailing = sin(2 * .pi * (t - 0.2) / period)
        pose.armLeft += 3 * trailing
        pose.armRight -= 3 * trailing
        pose.headY += 1.5 * sin(2 * .pi * (t - 0.3) / period)
        // Slow, unrelated periods keep the loop from looking mechanical.
        pose.headTilt += 1.6 * sin(2 * .pi * t / 6.3)
        pose.lean += 0.9 * sin(2 * .pi * t / 7.9 + 1)
    }

    /// Eyes snap to a new target quickly (a saccade); the head eases after them.
    private static func look(_ t: Double, attention: Double, _ pose: inout PromptyPose) {
        let period = 2.8
        let slot = floor(t / period)
        let local = t - slot * period
        let from = lookTarget(slot - 1), to = lookTarget(slot)
        let eyes = mix(from, to, easeOut(local / 0.12))
        let head = mix(from, to, easeInOut(local / 0.5))
        pose.eyeOffset = CGSize(width: eyes.x * 9 * attention, height: eyes.y * 6 * attention)
        // Shifting the whole face sideways fakes a little 3D head turn.
        pose.faceShift = CGSize(width: head.x * 7 * attention, height: head.y * 3 * attention)
        pose.headTilt += head.x * 2.5 * attention
    }

    private static func lookTarget(_ slot: Double) -> CGPoint {
        // Often look back at the person, otherwise glance somewhere nearby.
        guard hash(slot + 0.13) > 0.45 else { return .zero }
        return CGPoint(x: hash(slot + 0.37) * 2 - 1, y: (hash(slot + 0.71) * 2 - 1) * 0.6)
    }

    /// One blink at a random moment in each slot, sometimes followed by a second.
    private static func blink(at t: Double) -> Double {
        let period = 3.6
        let slot = floor(t / period)
        let blinkTime = slot * period + 0.4 + hash(slot) * 2.6
        var open = blinkShape(t - blinkTime)
        if hash(slot + 0.5) > 0.7 {
            open = min(open, blinkShape(t - blinkTime - 0.28))
        }
        return open
    }

    /// Quick close, short hold, slower open.
    private static func blinkShape(_ d: Double) -> Double {
        guard d >= 0, d < 0.23 else { return 1 }
        if d < 0.07 { return 1 - 0.92 * easeInOut(d / 0.07) }
        if d < 0.11 { return 0.08 }
        return 0.08 + 0.92 * easeOut((d - 0.11) / 0.12)
    }

    /// Crouch (anticipation), jump with stretch and arms flung up, then a squashy landing.
    private static func celebrate(_ t: Double, _ pose: inout PromptyPose) {
        let crouch = 0.16, air = 0.5, land = crouch + air
        if t < crouch {
            let a = easeInOut(t / crouch)
            pose.squashY -= 0.12 * a
            pose.squashX += 0.08 * a
            pose.armLeft -= 10 * a
            pose.armRight += 10 * a
            pose.headY += 6 * a
            pose.eyeOpen = min(pose.eyeOpen, 1 - 0.35 * a)
        } else if t < land {
            let u = (t - crouch) / air
            pose.rootY -= 130 * 4 * u * (1 - u)
            // Stretched on the way up and down, round at the top of the arc.
            let stretch = 0.10 * abs(1 - 2 * u)
            pose.squashY += stretch
            pose.squashX -= stretch * 0.6
            let up = easeOutBack(u * 2.2)
            pose.armLeft += 150 * up - 10
            pose.armRight -= 150 * up - 10
            pose.legLeft += 9 * sin(.pi * u)
            pose.legRight -= 9 * sin(.pi * u)
            // The head lags behind the body on take-off, then catches up.
            pose.headY += 7 * (1 - 2 * u)
            pose.mouthScale += 0.3 * sin(.pi * u)
        } else {
            let v = t - land
            let impact = exp(-7 * v) * cos(17 * v)
            pose.squashY -= 0.13 * impact
            pose.squashX += 0.08 * impact
            // Arms drop with a small overshoot; the head keeps travelling down, then settles.
            let armsUp = exp(-6 * v) * cos(9 * v)
            pose.armLeft += 140 * armsUp
            pose.armRight -= 140 * armsUp
            pose.headY += 9 * exp(-6 * v) * sin(15 * v)
        }
    }

    /// Raises the right arm and waves, leaning into it with little bounces.
    private static func wave(_ t: Double, _ pose: inout PromptyPose) {
        let raise = easeOutBack(t / 0.35) * (1 - easeInOut((t - 1.55) / 0.45))
        let waving = raise * clamp01((t - 0.25) / 0.15)
        let phase = (t - 0.3) * 2 * .pi * 2.6
        pose.armRight -= 150 * raise
        pose.armRight += 16 * sin(phase) * waving
        pose.lean += 2.5 * raise
        pose.headTilt -= 4 * raise
        pose.rootY -= 4 * abs(sin(phase / 2)) * waving
        pose.mouthScale += 0.12 * raise
    }

    /// A ticklish squish: eyes squeeze shut and the body wiggles, the head a beat behind.
    private static func giggle(_ t: Double, _ pose: inout PromptyPose) {
        let decay = exp(-4.5 * t) * clamp01(t / 0.05)
        pose.squashY -= 0.08 * decay * cos(22 * t)
        pose.squashX += 0.05 * decay * cos(22 * t)
        pose.lean += 5 * decay * sin(20 * t)
        pose.headTilt += 6 * decay * sin(20 * t - 0.6)
        let flap = 25 * decay * abs(sin(14 * t))
        pose.armLeft += flap
        pose.armRight -= flap
        let shut = clamp01(t / 0.06) * (1 - clamp01((t - 0.35) / 0.12))
        pose.eyeOpen = min(pose.eyeOpen, 1 - 0.9 * shut)
        pose.mouthScale += 0.25 * decay
    }
}

// MARK: - Easing

private func clamp01(_ x: Double) -> Double { min(1, max(0, x)) }

private func easeOut(_ x: Double) -> Double { 1 - pow(1 - clamp01(x), 3) }

private func easeInOut(_ x: Double) -> Double {
    let x = clamp01(x)
    return x < 0.5 ? 4 * x * x * x : 1 - pow(-2 * x + 2, 3) / 2
}

/// Overshoots slightly past 1 before settling.
private func easeOutBack(_ x: Double) -> Double {
    let x = clamp01(x), c1 = 1.70158, c3 = c1 + 1
    return 1 + c3 * pow(x - 1, 3) + c1 * pow(x - 1, 2)
}

private func mix(_ a: CGPoint, _ b: CGPoint, _ t: Double) -> CGPoint {
    CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
}

/// Repeatable pseudo-random number in 0..<1 for a given input.
private func hash(_ n: Double) -> Double {
    let x = sin(n * 12.9898 + 78.233) * 43758.5453
    return x - floor(x)
}

// MARK: - Rendering

/// Draws the rig in stage coordinates (512 × 653).
private struct PromptyStage: View {
    let pose: PromptyPose

    var body: some View {
        ZStack {
            shadow
            if let age = pose.confettiAge {
                PromptyConfetti(age: age)
            }
            character
        }
        .frame(width: PromptyRig.stage.width, height: PromptyRig.stage.height)
    }

    /// Shrinks and fades as Prompty leaves the ground.
    private var shadow: some View {
        let lift = 1 - min(0.5, -pose.rootY / 260)
        return Ellipse()
            .fill(.black.opacity(0.14 * lift * pose.opacity))
            .frame(width: 320 * lift * pose.introScale, height: 34 * lift * pose.introScale)
            .blur(radius: 8)
            .position(x: PromptyRig.stage.width / 2, y: 642)
    }

    private var character: some View {
        // How far breathing lifts the top of the torso.
        let rise = pose.bodyStretch * PromptyRig.body.frame.height
        return ZStack {
            Sprite(part: PromptyRig.legLeft)
                .rotationEffect(.degrees(pose.legLeft), anchor: PromptyRig.legLeft.anchor)
            Sprite(part: PromptyRig.legRight)
                .rotationEffect(.degrees(pose.legRight), anchor: PromptyRig.legRight.anchor)
            Sprite(part: PromptyRig.body)
                .scaleEffect(x: 1 - pose.bodyStretch * 0.5, y: 1 + pose.bodyStretch, anchor: PromptyRig.waist)
            Group {
                Sprite(part: PromptyRig.armLeft)
                    .rotationEffect(.degrees(pose.armLeft), anchor: PromptyRig.armLeft.anchor)
                Sprite(part: PromptyRig.armRight)
                    .rotationEffect(.degrees(pose.armRight), anchor: PromptyRig.armRight.anchor)
            }
            .offset(y: -rise * 0.6)
            head
                .offset(y: pose.headY - rise)
        }
        .scaleEffect(x: pose.squashX, y: pose.squashY, anchor: PromptyRig.feet)
        .rotationEffect(.degrees(pose.lean), anchor: PromptyRig.feet)
        .offset(y: pose.rootY)
        .scaleEffect(pose.introScale, anchor: PromptyRig.feet)
        .opacity(pose.opacity)
    }

    /// The eyes and mouth ride on the head, so they share its tilt.
    private var head: some View {
        ZStack {
            Sprite(part: PromptyRig.head)
            Group {
                Group {
                    Sprite(part: PromptyRig.eyeLeft)
                        .scaleEffect(x: 1, y: pose.eyeOpen, anchor: PromptyRig.eyeLeft.anchor)
                    Sprite(part: PromptyRig.eyeRight)
                        .scaleEffect(x: 1, y: pose.eyeOpen, anchor: PromptyRig.eyeRight.anchor)
                }
                .offset(pose.eyeOffset)
                Sprite(part: PromptyRig.mouth)
                    .scaleEffect(pose.mouthScale, anchor: PromptyRig.mouth.anchor)
                    .offset(x: pose.eyeOffset.width * 0.4, y: pose.eyeOffset.height * 0.3)
            }
            .offset(pose.faceShift)
        }
        .rotationEffect(.degrees(pose.headTilt), anchor: PromptyRig.head.anchor)
    }
}

/// One rig part placed at its stage position inside a full-stage layer,
/// so transform anchors can be expressed in stage space.
private struct Sprite: View {
    let part: PromptyRig.Part

    var body: some View {
        Image(part.image)
            .resizable()
            .interpolation(.high)
            .frame(width: part.frame.width, height: part.frame.height)
            .position(x: part.frame.midX, y: part.frame.midY)
            .frame(width: PromptyRig.stage.width, height: PromptyRig.stage.height)
    }
}

/// A burst of tumbling confetti from behind Prompty, like the celebration artwork.
private struct PromptyConfetti: View {
    let age: Double

    private static let colors: [Color] = [
        Color(hex: 0xFFC83D), Color(hex: 0xFF6FA8), Color(hex: 0x8E6CF0),
        Color(hex: 0x2BB3A3), Color(hex: 0xFF7A3D), Color(hex: 0x4AA8FF),
    ]

    var body: some View {
        Canvas { context, _ in
            for i in 0..<28 {
                let seed = Double(i)
                let angle = -Double.pi / 2 + (hash(seed) - 0.5) * 2.6
                let speed = 600 + 450 * hash(seed + 0.37)
                // Air drag slows the burst quickly; gravity then pulls the pieces down.
                let drag = 3.0
                let travel = speed * (1 - exp(-drag * age)) / drag
                let x = 256 + cos(angle) * travel
                let y = 330 + sin(angle) * travel + 320 * age * age
                let spin = (hash(seed + 0.71) > 0.5 ? 1.0 : -1.0) * (5 + 6 * hash(seed + 0.9))

                var piece = context
                piece.opacity = 1 - clamp01((age - 1.0) / 0.6)
                piece.translateBy(x: x, y: y)
                piece.rotate(by: .radians(hash(seed + 0.5) * 6 + age * spin))
                // Squeezing one axis back and forth fakes a 3D tumble.
                piece.scaleBy(x: cos(age * (8 + seed.truncatingRemainder(dividingBy: 5))), y: 1)
                let width = 18 + 10 * hash(seed + 0.2)
                piece.fill(
                    Path(roundedRect: CGRect(x: -width / 2, y: -4, width: width, height: 8), cornerRadius: 3),
                    with: .color(Self.colors[i % Self.colors.count])
                )
            }
        }
        .frame(width: PromptyRig.stage.width, height: PromptyRig.stage.height)
        .allowsHitTesting(false)
    }
}

#Preview {
    PromptyMascot()
}
