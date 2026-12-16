/*
 * Metrolist Project (C) 2026
 * Licensed under GPL-3.0 | See git history for contributors
 */

import SwiftUI

/// Native SwiftUI liquid-glass chrome layered above the Compose UI.
///
/// Compose Multiplatform owns every screen, so this view can only supply the
/// system glass that SwiftUI samples from the shared window. It stays hit-test
/// and accessibility transparent; the Compose controller keeps all input.
/// Native controls can be added to the dock once their actions are bound.
@available(iOS 26.0, *)
struct LiquidGlassChrome: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GlassEffectContainer(spacing: 16) {
            VStack(spacing: 0) {
                Spacer(minLength: 0)
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(Color.clear)
                    .frame(height: 64)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                    .glassEffect(
                        .regular.tint(Color.accentColor.opacity(0.12)).interactive(),
                        in: RoundedRectangle(cornerRadius: 30, style: .continuous),
                    )
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .opacity(reduceMotion ? 0.7 : 1.0)
    }
}
