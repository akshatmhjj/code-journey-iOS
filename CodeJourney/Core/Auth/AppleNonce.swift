import CryptoKit
import Foundation

/// A random one-time code for Sign in with Apple. Apple gets a hash of it, Supabase gets the original.
/// That stops someone from replaying a stolen Apple token.
enum AppleNonce {
    /// A random string of letters and digits.
    static func random(length: Int = 32) -> String {
        let characters = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz")
        var result = ""
        while result.count < length {
            var byte: UInt8 = 0
            _ = SecRandomCopyBytes(kSecRandomDefault, 1, &byte)
            // Skip bytes that would make the letters uneven. Each letter then has the same chance.
            if Int(byte) < characters.count * (256 / characters.count) {
                result.append(characters[Int(byte) % characters.count])
            }
        }
        return result
    }

    /// The SHA-256 hash of the nonce, as a hex string. This is the value Apple receives.
    static func sha256(_ input: String) -> String {
        let hash = SHA256.hash(data: Data(input.utf8))
        return hash.map { String(format: "%02x", $0) }.joined()
    }
}
