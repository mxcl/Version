extension Version: Hashable {
    public func hash(into hasher: inout Hasher) {
        hasher.combine(major)
        hasher.combine(minor)
        hasher.combine(patch)
        hasher.combine(prereleaseIdentifiers)
    }
}

extension Version: Equatable {
    /// Compares the provided versions *without* comparing any build-metadata
    public static func == (lhs: Version, rhs: Version) -> Bool {
        return lhs.major == rhs.major && lhs.minor == rhs.minor && lhs.patch == rhs.patch && lhs.prereleaseIdentifiers == rhs.prereleaseIdentifiers
    }
}

extension Version: Comparable {
    func isEqualWithoutPrerelease(_ other: Version) -> Bool {
        return major == other.major && minor == other.minor && patch == other.patch
    }

    /**
     `1.0.0` is less than `1.0.1`, `1.0.1-alpha` is less than `1.0.1` but
     greater than `1.0.0`.
     - Returns: `true` if `lhs` is less than `rhs`
     */
    public static func < (lhs: Version, rhs: Version) -> Bool {
        let lhsComparators = [lhs.major, lhs.minor, lhs.patch]
        let rhsComparators = [rhs.major, rhs.minor, rhs.patch]

        if lhsComparators != rhsComparators {
            return lhsComparators.lexicographicallyPrecedes(rhsComparators)
        }

        guard lhs.prereleaseIdentifiers.count > 0 else {
            return false // Non-prerelease lhs >= potentially prerelease rhs
        }

        guard rhs.prereleaseIdentifiers.count > 0 else {
            return true // Prerelease lhs < non-prerelease rhs
        }

        let zippedIdentifiers = zip(lhs.prereleaseIdentifiers, rhs.prereleaseIdentifiers)
        for (lhsPrereleaseIdentifier, rhsPrereleaseIdentifier) in zippedIdentifiers {
            if lhsPrereleaseIdentifier == rhsPrereleaseIdentifier {
                continue
            }

            let lhsIsNumeric = !lhsPrereleaseIdentifier.isEmpty && lhsPrereleaseIdentifier.utf8.allSatisfy { $0 >= 0x30 && $0 <= 0x39 }
            let rhsIsNumeric = !rhsPrereleaseIdentifier.isEmpty && rhsPrereleaseIdentifier.utf8.allSatisfy { $0 >= 0x30 && $0 <= 0x39 }

            switch (lhsIsNumeric, rhsIsNumeric) {
                case (true, true):
                    // Compare numerically without converting to `Int`, which overflows for long identifiers.
                    let lhsDigits = lhsPrereleaseIdentifier.drop { $0 == "0" }
                    let rhsDigits = rhsPrereleaseIdentifier.drop { $0 == "0" }
                    if lhsDigits.count != rhsDigits.count {
                        return lhsDigits.count < rhsDigits.count
                    }
                    return lhsDigits < rhsDigits
                case (false, false): return lhsPrereleaseIdentifier < rhsPrereleaseIdentifier
                case (true, false): return true // Numeric identifiers < alphanumeric identifiers
                case (false, true): return false
            }
        }

        return lhs.prereleaseIdentifiers.count < rhs.prereleaseIdentifiers.count
    }
}

