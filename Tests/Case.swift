/*
 This source file is part of the Swift.org open source project

 Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
 Licensed under Apache License v2.0 with Runtime Library Exception

 See http://swift.org/LICENSE.txt for license information
 See http://swift.org/CONTRIBUTORS.txt for Swift project authors
*/

import Version
import XCTest

class VersionTests: XCTestCase {

    func testEquality() {
        let versions: [Version] = [Version(1,2,3), Version(0,0,0),
            Version(0,0,0, pre: ["alpha"], build: ["yol"]), Version(0,0,0, pre: ["alpha.1"], build: ["pol"]),
            Version(0,1,2), Version(10,7,3),
        ]
        // Test that each version is equal to itself and not equal to others.
        for (idx, version) in versions.enumerated() {
            for (ridx, rversion) in versions.enumerated() {
                if idx == ridx {
                    XCTAssertEqual(version, rversion)
                    // Construct the object again with different initializer.
                    XCTAssertEqual(version,
                        Version(rversion.major, rversion.minor, rversion.patch,
                            pre: rversion.prereleaseIdentifiers,
                            build: rversion.buildMetadataIdentifiers))
                } else {
                    XCTAssertNotEqual(version, rversion)
                }
            }
        }
    }

    func testEqualityWithBuildMetadata() {
        let versions: [(Version, Version)] = [
            (Version(1,2,3, build: ["123"]), Version(1,2,3, build: ["987"])),
            (Version(1,2,3, build: ["123"]), Version(1,2,3, build: ["123"])),
            (Version(4,5,6, pre: ["alpha1"], build: ["123"]), Version(4,5,6, pre: ["alpha1"], build: ["987"])),
            (Version(4,5,6, pre: ["alpha1"], build: ["123"]), Version(4,5,6, pre: ["alpha1"], build: ["123"]))
        ]

        for (v1, v2) in versions {
            XCTAssertEqual(v1, v2)
            XCTAssertLessThanOrEqual(v1, v2)
            XCTAssertGreaterThanOrEqual(v1, v2)
        }
    }

    func testHashable() {
        let versions: [Version] = [Version(1,2,3), Version(1,2,3), Version(1,2,3),
            Version(1,0,0, pre: ["alpha"]), Version(1,0,0, pre: ["alpha"]),
            Version(1,0,0), Version(1,0,0)
        ]
        XCTAssertEqual(Set(versions), Set([Version(1,0,0, pre: ["alpha"]), Version(1,2,3), Version(1,0,0)]))

        XCTAssertEqual(Set([Version(1,2,3)]), Set([Version(1,2,3)]))
        XCTAssertNotEqual(Set([Version(1,2,3)]), Set([Version(1,2,3, pre: ["alpha"])]))
        XCTAssertEqual(Set([Version(1,2,3)]), Set([Version(1,2,3, build: ["1011"])]))
        XCTAssertEqual(Set([Version(1,2,3, build: ["1010"])]), Set([Version(1,2,3, build: ["1011"])]))
    }

    func testDescription() {
        let v = Version("123.234.345-alpha.beta+sha1.1011")
        XCTAssertEqual(v?.description, "123.234.345-alpha.beta+sha1.1011")
        XCTAssertEqual(v?.major, 123)
        XCTAssertEqual(v?.minor, 234)
        XCTAssertEqual(v?.patch, 345)
        XCTAssertEqual(v?.prereleaseIdentifiers, ["alpha", "beta"])
        XCTAssertEqual(v?.buildMetadataIdentifiers, ["sha1", "1011"])
    }

    func testFromString() {
        XCTAssertNil(Version(""))
        XCTAssertNil(Version("1"))
        XCTAssertNil(Version("1.2"))
        XCTAssertNil(Version("1.2.3.4"))
        XCTAssertNil(Version("1.2.3.4.5"))
        XCTAssertNil(Version("a"))
        XCTAssertNil(Version("1.a"))
        XCTAssertNil(Version("a.2"))
        XCTAssertNil(Version("a.2.3"))
        XCTAssertNil(Version("1.a.3"))
        XCTAssertNil(Version("1.2.a"))
        XCTAssertNil(Version("-1.2.3"))
        XCTAssertNil(Version("1.-2.3"))
        XCTAssertNil(Version("1.2.-3"))
        XCTAssertNil(Version(".1.2.3"))
        XCTAssertNil(Version("v.1.2.3"))
        XCTAssertNil(Version("1.2..3"))
        XCTAssertNil(Version("v1.2.3"))
        XCTAssertNil(Version(".1.2"))
        XCTAssertNil(Version(".1"))

        XCTAssertNil(Version("-1.1.1"))
        XCTAssertNil(Version("1.-1.1"))
        XCTAssertNil(Version("1.1.-1"))
        XCTAssertNil(Version("1.-1.-1"))
        XCTAssertNil(Version("-1.-1.-1"))
        XCTAssertNil(Version("10..0.0"))
        XCTAssertNil(Version("10.0..0"))
        XCTAssertNil(Version("10.0.0."))
        XCTAssertNil(Version("10.0.0.."))
        XCTAssertNil(Version("10.0.0.0"))
        XCTAssertNil(Version("10.0.0.-1"))

        XCTAssertEqual(Version(1,2,3), Version(1,2,3))
        XCTAssertEqual(Version(1,2,3), Version(01,002,0003))
        XCTAssertEqual(Version(0,9,21), Version(0,9,21))
        XCTAssertEqual(Version(0,9,21, pre: ["alpha", "beta"], build: ["1011"]),
            Version("0.9.21-alpha.beta+1011"))
        XCTAssertEqual(Version(0,9,21, pre: [], build: ["1011"]), Version("0.9.21+1011"))
    }

    func testHyphenInBuildMetadata() {
        // hyphens are valid in build metadata identifiers (semver.org #10)
        XCTAssertEqual(Version("1.0.0+build-1"),
            Version(1,0,0, pre: [], build: ["build-1"]))
        XCTAssertEqual(Version("1.0.0+20130313144700-abc")?.description, "1.0.0+20130313144700-abc")
        XCTAssertEqual(Version("1.0.0-beta+exp-sha.5114f85"),
            Version(1,0,0, pre: ["beta"], build: ["exp-sha", "5114f85"]))
        XCTAssertEqual(Version("1.0.0-beta+exp-sha.5114f85")?.buildMetadataIdentifiers, ["exp-sha", "5114f85"])
        XCTAssertEqual(Version("1.0.0+a-b")?.prereleaseIdentifiers, [])
    }

    func testInvalidSemanticVersions() {
        // leading zeros (semver.org #2, #9)
        XCTAssertNil(Version("01.1.1"))
        XCTAssertNil(Version("1.01.1"))
        XCTAssertNil(Version("1.1.01"))
        XCTAssertNil(Version("1.2.3-0123"))
        XCTAssertNil(Version("1.2.3-0123.0123"))
        // empty identifiers (semver.org #9, #10)
        XCTAssertNil(Version("1.0.0-"))
        XCTAssertNil(Version("1.0.0+"))
        XCTAssertNil(Version("1.0.0-+"))
        XCTAssertNil(Version("1.0.0-alpha.."))
        XCTAssertNil(Version("1.0.0-alpha..1"))
        XCTAssertNil(Version("1.1.2+.123"))
        // characters outside [0-9A-Za-z-] (semver.org #9, #10)
        XCTAssertNil(Version("1.0.0-alpha_beta"))
        XCTAssertNil(Version("9.8.7+meta+meta"))
        XCTAssertNil(Version("9.8.7-whatever+meta+meta"))

        XCTAssertEqual(Version("1.0.0-0A.is.legal")?.prereleaseIdentifiers, ["0A", "is", "legal"])
        XCTAssertEqual(Version("1.0.0-alpha0.valid")?.description, "1.0.0-alpha0.valid")
        XCTAssertEqual(Version("1.0.0-0.3.7")?.prereleaseIdentifiers, ["0", "3", "7"])
        XCTAssertEqual(Version("1.0.0+0.build.1-rc.10000aaa-kk-0.1")?.buildMetadataIdentifiers,
            ["0", "build", "1-rc", "10000aaa-kk-0", "1"])
        XCTAssertEqual(Version("1.2.3----RC-SNAPSHOT.12.9.1--.12+788")?.description,
            "1.2.3----RC-SNAPSHOT.12.9.1--.12+788")
    }

    func testComparable() {
        do {
            let v1 = Version(1,2,3)
            let v2 = Version(2,1,2)
            XCTAssertLessThan(v1, v2)
            XCTAssertLessThanOrEqual(v1, v2)
            XCTAssertGreaterThan(v2, v1)
            XCTAssertGreaterThanOrEqual(v2, v1)
            XCTAssertNotEqual(v1, v2)

            XCTAssertLessThanOrEqual(v1, v1)
            XCTAssertGreaterThanOrEqual(v1, v1)
            XCTAssertLessThanOrEqual(v2, v2)
            XCTAssertGreaterThanOrEqual(v2, v2)
        }

        do {
            let v3 = Version(2,1,3)
            let v4 = Version(2,2,2)
            XCTAssertLessThan(v3, v4)
            XCTAssertLessThanOrEqual(v3, v4)
            XCTAssertGreaterThan(v4, v3)
            XCTAssertGreaterThanOrEqual(v4, v3)
            XCTAssertNotEqual(v3, v4)

            XCTAssertLessThanOrEqual(v3, v3)
            XCTAssertGreaterThanOrEqual(v3, v3)
            XCTAssertLessThanOrEqual(v4, v4)
            XCTAssertGreaterThanOrEqual(v4, v4)
        }

        do {
            let v5 = Version(2,1,2)
            let v6 = Version(2,1,3)
            XCTAssertLessThan(v5, v6)
            XCTAssertLessThanOrEqual(v5, v6)
            XCTAssertGreaterThan(v6, v5)
            XCTAssertGreaterThanOrEqual(v6, v5)
            XCTAssertNotEqual(v5, v6)

            XCTAssertLessThanOrEqual(v5, v5)
            XCTAssertGreaterThanOrEqual(v5, v5)
            XCTAssertLessThanOrEqual(v6, v6)
            XCTAssertGreaterThanOrEqual(v6, v6)
        }

        do {
            let v7 = Version(0,9,21)
            let v8 = Version(2,0,0)
            XCTAssert(v7 < v8)
            XCTAssertLessThan(v7, v8)
            XCTAssertLessThanOrEqual(v7, v8)
            XCTAssertGreaterThan(v8, v7)
            XCTAssertGreaterThanOrEqual(v8, v7)
            XCTAssertNotEqual(v7, v8)

            XCTAssertLessThanOrEqual(v7, v7)
            XCTAssertGreaterThanOrEqual(v7, v7)
            XCTAssertLessThanOrEqual(v8, v8)
            XCTAssertGreaterThanOrEqual(v8, v8)
        }

        do {
            // Prerelease precedence tests taken directly from http://semver.org
            var tests: [Version] = [
                Version(1,0,0, pre: ["alpha"]), Version(1,0,0, pre: ["alpha","1"]), Version(1,0,0, pre: ["alpha","beta"]), Version(1,0,0, pre: ["beta"]),
                Version(1,0,0, pre: ["beta","2"]), Version(1,0,0, pre: ["beta","11"]), Version(1,0,0, pre: ["rc","1"]), Version(1,0,0)
            ]

            var v1 = tests.removeFirst()
            for v2 in tests {
                XCTAssertLessThan(v1, v2)
                XCTAssertLessThanOrEqual(v1, v2)
                XCTAssertGreaterThan(v2, v1)
                XCTAssertGreaterThanOrEqual(v2, v1)
                XCTAssertNotEqual(v1, v2)

                XCTAssertLessThanOrEqual(v1, v1)
                XCTAssertGreaterThanOrEqual(v1, v1)
                XCTAssertLessThanOrEqual(v2, v2)
                XCTAssertGreaterThanOrEqual(v2, v2)

                v1 = v2
            }
        }
    }

    func testOrder() {
        XCTAssertLessThan(Version(0,0,0), Version(0,0,1))
        XCTAssertLessThan(Version(0,0,1), Version(0,1,0))
        XCTAssertLessThan(Version(0,1,0), Version(0,10,0))
        XCTAssertLessThan(Version(0,10,0), Version(1,0,0))
        XCTAssertLessThan(Version(1,0,0), Version(2,0,0))
        XCTAssert(!(Version(1,0,0) < Version(1,0,0)))
        XCTAssert(!(Version(2,0,0) < Version(1,0,0)))
    }

    func testPrereleaseIdentifierPrecedence() {
        // Numeric identifiers are compared numerically, and are lower than alphanumeric identifiers,
        // including ones that do not fit in an `Int` and ones that start with a hyphen.
        let ordered = [
            "0", "1", "2", "10", "9223372036854775807", "9223372036854775808",
            "99999999999999999999", "100000000000000000000", "-", "--", "-1", "0a", "1a", "A", "alpha"
        ]
        for (index, lower) in ordered.enumerated() {
            for higher in ordered[(index + 1)...] {
                let v1 = Version("1.0.0-\(lower)")!
                let v2 = Version("1.0.0-\(higher)")!
                XCTAssertLessThan(v1, v2, "\(v1) should be less than \(v2)")
                XCTAssertFalse(v2 < v1, "\(v2) should not be less than \(v1)")
            }
        }
    }

    func testRange() {
        switch Version(1,2,4) {
        case Version(1,2,3)..<Version(2,3,4):
            break
        default:
            XCTFail()
        }

        switch Version(1,2,4) {
        case Version(1,2,3)..<Version(2,3,4):
            break
        case Version(1,2,5)..<Version(1,2,6):
            XCTFail()
        default:
            XCTFail()
        }

        switch Version(1,2,4) {
        case Version(1,2,3)..<Version(1,2,4):
            XCTFail()
        case Version(1,2,5)..<Version(1,2,6):
            XCTFail()
        default:
            break
        }

        switch Version(1,2,4) {
        case Version(1,2,5)..<Version(2,0,0):
            XCTFail()
        case Version(2,0,0)..<Version(2,2,6):
            XCTFail()
        case Version(0,0,1)..<Version(0,9,6):
            XCTFail()
        default:
            break
        }
    }

    func testContains() {
        do {
            let range: Range<Version> = Version(1,0,0)..<Version(2,0,0)

            XCTAssertTrue(range.contains(Version(1,0,0)))
            XCTAssertTrue(range.contains(Version(1,5,0)))
            XCTAssertTrue(range.contains(Version(1,9,99999)))
            XCTAssertTrue(range.contains(Version(1,9,99999, build: ["1232"])))

            XCTAssertFalse(range.contains(Version(1,0,0, pre: ["alpha"])))
            XCTAssertFalse(range.contains(Version(1,5,0, pre: ["alpha"])))
            XCTAssertFalse(range.contains(Version(2,0,0, pre: ["alpha"])))
            XCTAssertFalse(range.contains(Version(2,0,0)))
        }

        do {
            let range: Range<Version> = Version(1,0,0)..<Version(2,0,0, pre: ["beta"])

            XCTAssertTrue(range.contains(Version(1,0,0)))
            XCTAssertTrue(range.contains(Version(1,5,0)))
            XCTAssertTrue(range.contains(Version(1,9,99999)))
            XCTAssertTrue(range.contains(Version(1,0,1, pre: ["alpha"])))
            XCTAssertTrue(range.contains(Version(2,0,0, pre: ["alpha"])))

            XCTAssertFalse(range.contains(Version(1,0,0, pre: ["alpha"])))
            XCTAssertFalse(range.contains(Version(2,0,0)))
            XCTAssertFalse(range.contains(Version(2,0,0, pre: ["beta"])))
            XCTAssertFalse(range.contains(Version(2,0,0, pre: ["clpha"])))
        }

        do {
            let range: Range<Version> = Version(1,0,0, pre: ["alpha"])..<Version(2,0,0)
            XCTAssertTrue(range.contains(Version(1,0,0)))
            XCTAssertTrue(range.contains(Version(1,5,0)))
            XCTAssertTrue(range.contains(Version(1,9,99999)))
            XCTAssertTrue(range.contains(Version(1,0,0, pre: ["alpha"])))
            XCTAssertTrue(range.contains(Version(1,0,0, pre: ["beta"])))
            XCTAssertTrue(range.contains(Version(1,0,1, pre: ["alpha"])))

            XCTAssertFalse(range.contains(Version(2,0,0, pre: ["alpha"])))
            XCTAssertFalse(range.contains(Version(2,0,0, pre: ["beta"])))
            XCTAssertFalse(range.contains(Version(2,0,0, pre: ["clpha"])))
            XCTAssertFalse(range.contains(Version(2,0,0)))
        }

        do {
            let range: Range<Version> = Version(1,0,0)..<Version(1,1,0)
            XCTAssertTrue(range.contains(Version(1,0,0)))
            XCTAssertTrue(range.contains(Version(1,0,9)))

            XCTAssertFalse(range.contains(Version(1,1,0)))
            XCTAssertFalse(range.contains(Version(1,2,0)))
            XCTAssertFalse(range.contains(Version(1,5,0)))
            XCTAssertFalse(range.contains(Version(2,0,0)))
            XCTAssertFalse(range.contains(Version(1,0,0, pre: ["beta"])))
            XCTAssertFalse(range.contains(Version(1,0,10, pre: ["clpha"])))
            XCTAssertFalse(range.contains(Version(1,1,0, pre: ["alpha"])))
        }

        do {
            let range: Range<Version> = Version(1,0,0)..<Version(1,1,0, pre: ["alpha"])
            XCTAssertTrue(range.contains(Version(1,0,0)))
            XCTAssertTrue(range.contains(Version(1,0,9)))
            XCTAssertTrue(range.contains(Version(1,0,1, pre: ["beta"])))
            XCTAssertTrue(range.contains(Version(1,0,10, pre: ["clpha"])))

            XCTAssertFalse(range.contains(Version(1,1,0)))
            XCTAssertFalse(range.contains(Version(1,2,0)))
            XCTAssertFalse(range.contains(Version(1,5,0)))
            XCTAssertFalse(range.contains(Version(2,0,0)))
            XCTAssertFalse(range.contains(Version(1,0,0, pre: ["alpha"])))
            XCTAssertFalse(range.contains(Version(1,1,0, pre: ["alpha"])))
            XCTAssertFalse(range.contains(Version(1,1,0, pre: ["beta"])))
        }

        //MARK: closed ranges
        do {
            let range: ClosedRange<Version> = Version(1,0,0)...Version(1,1,0)
            XCTAssertTrue(range.contains(Version(1,0,0)))
            XCTAssertTrue(range.contains(Version(1,0,9)))
            XCTAssertTrue(range.contains(Version(1,1,0)))

            XCTAssertFalse(range.contains(Version(1,0,1, pre: ["beta"])))
            XCTAssertFalse(range.contains(Version(1,0,10, pre: ["clpha"])))
            XCTAssertFalse(range.contains(Version(1,0,0, pre: ["alpha"])))
            XCTAssertFalse(range.contains(Version(1,2,0)))
            XCTAssertFalse(range.contains(Version(1,5,0)))
            XCTAssertFalse(range.contains(Version(2,0,0)))
            XCTAssertFalse(range.contains(Version(1,1,0, pre: ["alpha"])))
            XCTAssertFalse(range.contains(Version(1,1,0, pre: ["beta"])))
        }

        do {
            let range: ClosedRange<Version> = Version(1,0,0)...Version(1,1,0, pre: ["alpha"])
            XCTAssertTrue(range.contains(Version(1,0,0)))
            XCTAssertTrue(range.contains(Version(1,0,9)))
            XCTAssertTrue(range.contains(Version(1,0,1, pre: ["beta"])))
            XCTAssertTrue(range.contains(Version(1,0,10, pre: ["clpha"])))
            XCTAssertTrue(range.contains(Version(1,1,0, pre: ["alpha"])))

            XCTAssertFalse(range.contains(Version(1,0,0, pre: ["alpha"])))
            XCTAssertFalse(range.contains(Version(1,1,0)))
            XCTAssertFalse(range.contains(Version(1,2,0)))
            XCTAssertFalse(range.contains(Version(1,5,0)))
            XCTAssertFalse(range.contains(Version(2,0,0)))
            XCTAssertFalse(range.contains(Version(1,1,0, pre: ["beta"])))
            XCTAssertFalse(range.contains(Version(1,1,0, pre: ["alphb"])))
        }

        do {
            let range: ClosedRange<Version> = Version(1,0,0, pre: ["alpha"])...Version(1,1,0)

            XCTAssertTrue(range.contains(Version(1,0,9)))
            XCTAssertTrue(range.contains(Version(1,0,1, pre: ["beta"])))
            XCTAssertTrue(range.contains(Version(1,0,10, pre: ["clpha"])))
            XCTAssertTrue(range.contains(Version(1,0,0, pre: ["alpha"])))
            XCTAssertTrue(range.contains(Version(1,1,0)))
            XCTAssertTrue(range.contains(Version(1,1,0, pre: ["alpha"])))
            XCTAssertTrue(range.contains(Version(1,1,0, pre: ["beta"])))
            XCTAssertTrue(range.contains(Version(1,0,0)))

            XCTAssertFalse(range.contains(Version(1,2,0)))
            XCTAssertFalse(range.contains(Version(1,5,0)))
            XCTAssertFalse(range.contains(Version(2,0,0)))
        }
    }

    func testAbsolute() {
        XCTAssertEqual(Version(-1,1,1), Version(1,1,1))
        XCTAssertEqual(Version(1,-1,1), Version(1,1,1))
        XCTAssertEqual(Version(1,1,-1), Version(1,1,1))
        XCTAssertEqual(Version(1,-1,-1), Version(1,1,1))
        XCTAssertEqual(Version(-1,-1,-1), Version(1,1,1))
    }

    func testInitializers() {
        let v1 = Version(1,0,0)
        let v2 = Version(major: 1, minor: 0, patch: 0)
        XCTAssertEqual(v1, v2)
    }

    func testTolerantIntiliazer() {
        XCTAssertEqual(Version(tolerant: "2.3-beta"), Version(2,3,0, pre: ["beta"]))

        XCTAssertNil(Version(tolerant: "10..0.0"))
        XCTAssertNil(Version(tolerant: "10.0..0"))
        XCTAssertNil(Version(tolerant: "10.0.0."))
        XCTAssertNil(Version(tolerant: "10.0.0.."))
        XCTAssertNil(Version(tolerant: "10.0.0.0"))

        XCTAssertNil(Version(tolerant: "10.0.0.-1"))

        XCTAssertNil(Version(tolerant: "10beta"))
        XCTAssertNil(Version(tolerant: "10d"))
        XCTAssertNil(Version(tolerant: "10.-1"))

        XCTAssertNil(Version(tolerant: ""))
        XCTAssertNil(Version(tolerant: "1.2.3.4"))
        XCTAssertNil(Version(tolerant: "1.2.3.4.5"))
        XCTAssertNil(Version(tolerant: "a"))
        XCTAssertNil(Version(tolerant: "1.a"))
        XCTAssertNil(Version(tolerant: "a.2"))
        XCTAssertNil(Version(tolerant: "a.2.3"))
        XCTAssertNil(Version(tolerant: "1.a.3"))
        XCTAssertNil(Version(tolerant: "1.2.a"))
        XCTAssertNil(Version(tolerant: "-1.2.3"))
        XCTAssertNil(Version(tolerant: "1.-2.3"))
        XCTAssertNil(Version(tolerant: "1.2.-3"))
        XCTAssertNil(Version(tolerant: ".1.2.3"))
        XCTAssertNil(Version(tolerant: ".1.2"))
        XCTAssertNil(Version(tolerant: ".1"))
        XCTAssertNil(Version(tolerant: "v.1.2.3"))
        XCTAssertNil(Version(tolerant: "v.1.2"))
        XCTAssertNil(Version(tolerant: "v.1"))
        XCTAssertNil(Version(tolerant: "1.2..3"))

        XCTAssertNil(Version("1-beta1"))
        XCTAssertEqual(Version(tolerant: "1-beta1"), Version(1,0,0, pre: ["beta1"]))
        XCTAssertNil(Version("1.0-beta1"))
        XCTAssertEqual(Version(tolerant: "1.0-beta1"), Version(1,0,0, pre: ["beta1"]))

        XCTAssertEqual(Version(tolerant: "v1"), Version(1,0,0))
        XCTAssertEqual(Version(tolerant: "v1.0"), Version(1,0,0))
        XCTAssertEqual(Version(tolerant: "v1.0.0"), Version(1,0,0))
        XCTAssertEqual(Version(tolerant: "v1-beta1"), Version(1,0,0, pre: ["beta1"]))
        XCTAssertEqual(Version(tolerant: "v1.0-beta1"), Version(1,0,0, pre: ["beta1"]))
        XCTAssertEqual(Version(tolerant: "v1.0.0-beta1"), Version(1,0,0, pre: ["beta1"]))
    }

    func testCodable() throws {
        let input = [Version.null]
        let data = try JSONEncoder().encode(input)
        let output = try JSONDecoder().decode([Version].self, from: data)
        XCTAssertEqual(input, output)

        XCTAssertEqual(String(data: data, encoding: .utf8), "[\"0.0.0\"]")

        let corruptData = try JSONEncoder().encode(["1.2.c"])
        XCTAssertThrowsError(try JSONDecoder().decode([Version].self, from: corruptData))
    }

    func testCodableWithTolerantInitializer() throws {
        let versionString = "1.2"
        let input = try JSONEncoder().encode([versionString])

        let encoder = JSONDecoder()
        XCTAssertThrowsError(try encoder.decode([Version].self, from: input))
        encoder.userInfo[.decodingMethod] = DecodingMethod.tolerant
        XCTAssertNoThrow(try encoder.decode([Version].self, from: input))
    }

    func testBundleExtension() {
        // seems to reflect the Xcode version after some version of Xcode
      #if !os(macOS)
        XCTAssertEqual(Bundle.main.version, .null)
      #endif
    }

    func testProcessInfoExtension() {
        let v = ProcessInfo.processInfo.operatingSystemVersion
        XCTAssertEqual(ProcessInfo.processInfo.osVersion, Version(v.majorVersion, v.minorVersion, v.patchVersion))
    }

    func testNegatives() {
        XCTAssertEqual(Version(-1,-2,-3), Version(1,2,3))
    }

    func testStringProtocol() {
      #if compiler(>=5)
        XCTAssertEqual(Version(".1.2.3".dropFirst()), Version(1,2,3))
      #endif
    }
}
