//
//  AppTheme.swift
//  VoiceToTask
//
//  Centralized colors and spacing for a calm, minimal aesthetic.
//

import SwiftUI

enum AppTheme {
    // Color palette (hex-based)
    // Background: #F9F9F9
    static let background = Color(red: 0xF9/255, green: 0xF9/255, blue: 0xF9/255)
    static let secondaryBackground = Color(red: 0xF2/255, green: 0xF2/255, blue: 0xF2/255)

    // Cards and surfaces: white with a soft border and shadow
    // Card: #FFFFFF
    static let cardBackground = Color.white
    static let cardBorder = Color.black.opacity(0.04)
    static let cardShadow = Color.black.opacity(0.05)

    // Text
    // Primary text: #1C1C1C
    static let primaryText = Color(red: 0x1C/255, green: 0x1C/255, blue: 0x1C/255)
    // Secondary text: #6B6B6B
    static let secondaryText = Color(red: 0x6B/255, green: 0x6B/255, blue: 0x6B/255)

    // Accent for interactive elements
    // Primary accent: muted green #36BF7F
    static let accent = Color(red: 0x36/255, green: 0xBF/255, blue: 0x7F/255)
    // Secondary accent: warm coral #D96666
    static let secondaryAccent = Color(red: 0xD9/255, green: 0x66/255, blue: 0x66/255)
}

extension View {
    /// Substack‑like card styling used for tasks and gallery items.
    func appCardStyle(padding: CGFloat = 14) -> some View {
        self
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(AppTheme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(AppTheme.cardBorder)
            )
            .shadow(color: AppTheme.cardShadow, radius: 10, x: 0, y: 8)
    }
}

