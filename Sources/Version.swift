/*
 This source file was modified by Max Howell from its original
 form that was part of the Swift open source project.

 This source file is part of the Swift.org open source project

 Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
 Licensed under Apache License v2.0 with Runtime Library Exception

 See http://swift.org/LICENSE.txt for license information
 See http://swift.org/CONTRIBUTORS.txt for Swift project authors
*/

/**
 A struct representing a “semver” version, that is: a Semantic Version.
 - SeeAlso: https://semver.org
 */

public struct Version {
    /// The major version.
    public let major: Int

    /// The minor version.
    public let minor: Int

    /// The patch version.
    public let patch: Int

    /// The pre-release identifiers (if any).
    public let prereleaseIdentifiers: [String]

    /// The build metadatas (if any).
    public let buildMetadataIdentifiers: [String]

    /**
     Create a version object.
     - Note: Integers are made absolute since negative integers are not allowed, yet it is conventional Swift to take `Int` over `UInt` where possible.
     - Remark: This initializer variant provided for more readable code when initializing with static integers.
     */
    @inlinable
    public init(_ major: Int, _ minor: Int, _ patch: Int, pre: [String] = [], build: [String] = []) {
        self.major = abs(major)
        self.minor = abs(minor)
        self.patch = abs(patch)
        self.prereleaseIdentifiers = pre
        self.buildMetadataIdentifiers = build

        if major < 0 || minor < 0 || patch < 0 {
            print("warning: negative component in version: \(major).\(minor).\(patch)")
            print("notice: negative components were abs’d")
        }
    }

    /**
     Creates a version object.
     - Note: Integers are made absolute since negative integers are not allowed, yet it is conventional Swift to take `Int` over `UInt` where possible.
     - Remark: This initializer variant provided when it would be more readable than the nameless variant.
     */
    @inlinable
    public init(major: Int, minor: Int, patch: Int, prereleaseIdentifiers: [String] = [], buildMetadataIdentifiers: [String] = []) {
        self.init(major, minor, patch, pre: prereleaseIdentifiers, build: buildMetadataIdentifiers)
    }

    /// Represents `0.0.0`
    public static let null = Version(0,0,0)
}

extension Version: LosslessStringConvertible {
    /**
     Creates a version object from a string.
     - Note: Returns `nil` if the string is not a valid semantic version.
     - Parameter string: The string to parse.
     */
    public init?(_ string: String) {
    #if compiler(>=5)
        self.init(internal: string)
    #else
        //NOTE code duplicated in self.init(internal:); no other way to support Swift 4.2

        guard isValidSemanticVersion(string) else { return nil }

        let metadataStartIndex = string.firstIndex(of: "+")
        // hyphens after the first “+” belong to the build metadata
        let prereleaseStartIndex = string.prefix(upTo: metadataStartIndex ?? string.endIndex).firstIndex(of: "-")

        let requiredEndIndex = prereleaseStartIndex ?? metadataStartIndex ?? string.endIndex
        let requiredCharacters = string.prefix(upTo: requiredEndIndex)
        let requiredComponents = requiredCharacters
            .split(separator: ".", maxSplits: 2, omittingEmptySubsequences: false)
            .compactMap({ Int($0) })

        guard requiredComponents.count == 3 else { return nil }

        self.major = requiredComponents[0]
        self.minor = requiredComponents[1]
        self.patch = requiredComponents[2]

        func identifiers(start: String.Index?, end: String.Index) -> [String] {
            guard let start = start else { return [] }
            let identifiers = string[string.index(after: start)..<end]
            return identifiers.split(separator: ".").map { String($0) }
        }

        self.prereleaseIdentifiers = identifiers(
            start: prereleaseStartIndex,
            end: metadataStartIndex ?? string.endIndex)
        self.buildMetadataIdentifiers = identifiers(
            start: metadataStartIndex,
            end: string.endIndex)
    #endif
    }

#if compiler(>=5)
    public init?<S: StringProtocol>(_ string: S) {
        self.init(internal: string)
    }

    private init?<S: StringProtocol>(internal string: S) {
        //NOTE code duplicated in self.init(_:); no other way to support Swift 4.2

        guard isValidSemanticVersion(string) else { return nil }

        let metadataStartIndex = string.firstIndex(of: "+")
        // hyphens after the first “+” belong to the build metadata
        let prereleaseStartIndex = string.prefix(upTo: metadataStartIndex ?? string.endIndex).firstIndex(of: "-")

        let requiredEndIndex = prereleaseStartIndex ?? metadataStartIndex ?? string.endIndex
        let requiredCharacters = string.prefix(upTo: requiredEndIndex)
        let requiredComponents = requiredCharacters
            .split(separator: ".", maxSplits: 2, omittingEmptySubsequences: false)
            .compactMap({ Int($0) })

        guard requiredComponents.count == 3 else { return nil }

        self.major = requiredComponents[0]
        self.minor = requiredComponents[1]
        self.patch = requiredComponents[2]

        func identifiers(start: String.Index?, end: String.Index) -> [String] {
            guard let start = start else { return [] }
            let identifiers = string[string.index(after: start)..<end]
            return identifiers.split(separator: ".").map { String($0) }
        }

        self.prereleaseIdentifiers = identifiers(
            start: prereleaseStartIndex,
            end: metadataStartIndex ?? string.endIndex)
        self.buildMetadataIdentifiers = identifiers(
            start: metadataStartIndex,
            end: string.endIndex)
    }
#endif

    /// Returns the lossless string representation of this semantic version.
    public var description: String {
        var base = "\(major).\(minor).\(patch)"
        if !prereleaseIdentifiers.isEmpty {
            base += "-" + prereleaseIdentifiers.joined(separator: ".")
        }
        if !buildMetadataIdentifiers.isEmpty {
            base += "+" + buildMetadataIdentifiers.joined(separator: ".")
        }
        return base
    }
}

/// Checks `string` against the semver.org grammar: three numeric components without leading
/// zeros, then optional pre-release and build identifiers that are non-empty and only use
/// `[0-9A-Za-z-]`. Numeric pre-release identifiers must not have leading zeros either.
private func isValidSemanticVersion<S: StringProtocol>(_ string: S) -> Bool {
    let metadataStartIndex = string.firstIndex(of: "+")
    let beforeMetadata = string.prefix(upTo: metadataStartIndex ?? string.endIndex)
    let prereleaseStartIndex = beforeMetadata.firstIndex(of: "-")
    let core = beforeMetadata.prefix(upTo: prereleaseStartIndex ?? beforeMetadata.endIndex)

    let coreComponents = core.split(separator: ".", omittingEmptySubsequences: false)
    guard coreComponents.count == 3, coreComponents.allSatisfy(isNumericIdentifier) else {
        return false
    }
    if let start = prereleaseStartIndex {
        let identifiers = beforeMetadata.suffix(from: beforeMetadata.index(after: start))
            .split(separator: ".", omittingEmptySubsequences: false)
        guard identifiers.allSatisfy({ isIdentifier($0) && (!isDigits($0) || isNumericIdentifier($0)) }) else {
            return false
        }
    }
    if let start = metadataStartIndex {
        let identifiers = string.suffix(from: string.index(after: start))
            .split(separator: ".", omittingEmptySubsequences: false)
        guard identifiers.allSatisfy(isIdentifier) else {
            return false
        }
    }
    return true
}

private func isDigits<S: StringProtocol>(_ string: S) -> Bool {
    return !string.isEmpty && string.utf8.allSatisfy { $0 >= 0x30 && $0 <= 0x39 }
}

private func isNumericIdentifier<S: StringProtocol>(_ string: S) -> Bool {
    return isDigits(string) && (string.count == 1 || string.first != "0")
}

private func isIdentifier<S: StringProtocol>(_ string: S) -> Bool {
    guard !string.isEmpty else { return false }
    return string.utf8.allSatisfy { (byte: UInt8) -> Bool in
        (byte >= 0x30 && byte <= 0x39) || (byte >= 0x41 && byte <= 0x5A) || (byte >= 0x61 && byte <= 0x7A) || byte == 0x2D
    }
}

public extension Version {
    /**
     Creates a version object.
     - Remark: This initializer variant uses a more tolerant parser, eg. `10.1` parses to `Version(10,1,0)`.
     - Remark: This initializer will not recognizer builds-metadata-identifiers.
     - Remark: Tolerates an initial `v` character.
     */
    init?<S: StringProtocol>(tolerant: S) {
        let string = tolerant.dropFirst(tolerant.first == "v" ? 1 : 0)
        let prereleaseStartIndex = string.firstIndex(of: "-")
        let requiredEndIndex = prereleaseStartIndex ?? string.endIndex
        let requiredCharacters = string.prefix(upTo: requiredEndIndex)
        let maybes = requiredCharacters.split(separator: ".", maxSplits: 2, omittingEmptySubsequences: false).map{ Int($0) }

        guard !maybes.contains(nil), 1...3 ~= maybes.count else {
            return nil
        }

        var requiredComponents = maybes.map{ $0! }
        while requiredComponents.count < 3 {
            requiredComponents.append(0)
        }

        major = requiredComponents[0]
        minor = requiredComponents[1]
        patch = requiredComponents[2]

        if let prereleaseStartIndex = prereleaseStartIndex {
            let identifiers = string[string.index(after: prereleaseStartIndex)..<string.endIndex]
            prereleaseIdentifiers = identifiers.split(separator: ".").map { String($0) }
        } else {
            prereleaseIdentifiers = []
        }
        buildMetadataIdentifiers = []
    }
}

#if swift(>=5.5)
extension Version: Sendable {}
#endif
