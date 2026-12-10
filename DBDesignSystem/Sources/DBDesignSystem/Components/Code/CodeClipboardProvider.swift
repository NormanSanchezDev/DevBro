//
//  CodeClipboardProvider 2.swift
//  DBDesignSystem
//
//  Created by Norman Sánchez on 10/12/26.
//


import Foundation

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

@MainActor
public protocol CodeClipboardProvider {
    func copy(_ text: String)
}

@MainActor
public struct DefaultClipboardProvider: CodeClipboardProvider {

    public init() {}

    public func copy(_ text: String) {
        #if os(iOS)
        UIPasteboard.general.string = text
        #elseif os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
        #endif
    }
}