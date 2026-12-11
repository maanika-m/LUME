import Foundation
@testable import Lume
import Testing

struct PhoneNumberTests {
    @Test func spacedNumberBecomesATelLink() {
        #expect(PhoneNumber.dialURL(for: "00000 00001")?.absoluteString == "tel:0000000001")
    }

    @Test func aLeadingPlusIsKeptAndOtherPunctuationIsDropped() {
        #expect(PhoneNumber.dialURL(for: " +91 (98765) 43210 ")?.absoluteString == "tel:+919876543210")
    }

    @Test func nonLatinDigitsAreDialledAsOrdinaryDigits() {
        #expect(PhoneNumber.dialURL(for: "९८७६५ ४३२१०")?.absoluteString == "tel:9876543210")
    }

    @Test func textWithNoDigitsCannotBeDialled() {
        #expect(PhoneNumber.dialURL(for: "front office") == nil)
        #expect(PhoneNumber.dialURL(for: "   ") == nil)
        #expect(PhoneNumber.dialURL(for: "+") == nil)
        #expect(PhoneNumber.dialURL(for: "1-800-FLOWERS") == nil)
    }
}
