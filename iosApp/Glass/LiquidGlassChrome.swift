/*
 * Metrolist Project (C) 2026
 * Licensed under GPL-3.0 | See git history for contributors
 */

import SwiftUI

/// Native SwiftUI liquid-glass controls layered above the Compose UI.
///
/// Compose Multiplatform owns every screen, so these views can only be small
/// independent controls floating over the shared window. A full-screen
/// GlassEffectContainer must not be used here: it re-samples the Compose
/// backing layer and produces a ghosted duplicate of the whole interface.
@available(iOS 26.0, *)
struct LiquidGlassChrome: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: 12) {
            GlassOrb(systemName: "waveform")
            GlassOrb(systemName: "music.note")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .padding(.trailing, 20)
        .padding(.bottom, 240)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .opacity(reduceMotion ? 0.7 : 1.0)
    }
}

@available(iOS 26.0, *)
private struct GlassOrb: View {
    let systemName: String

    var body: some View {
        Image(systemName: systemName)
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 44, height: 44)
            .glassEffect(
                .regular.tint(Color.accentColor.opacity(0.18)),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous),
            )
    }
}

@available(iOS 26.0, *)
#Preview("Liquid glass chrome") {
    ZStack {
        LinearGradient(colors: [.green.opacity(0.55), .black], startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        LiquidGlassChrome()
    }
}
