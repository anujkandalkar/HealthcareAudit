package util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * Cryptographic helper class providing SHA-256 hashing.
 * 
 * Cryptography Notes for Beginners:
 * - MessageDigest is the standard Java SE API for computing cryptographic hashes.
 * - SHA-256 is a secure one-way hashing algorithm. It takes any text length
 *   and produces a fixed-size 256-bit (32-byte) representation.
 * - We convert these 32 bytes into a 64-character hexadecimal String.
 */
public class HashUtil {

    /**
     * Calculates the SHA-256 hash of the input string and returns it as a lowercase hex string.
     * 
     * @param input String to hash
     * @return 64-character lowercase hex String of the hash
     */
    public static String calculateSHA256(String input) {
        if (input == null) {
            input = "";
        }
        try {
            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            
            // Perform hashing on byte level using UTF-8 encoding
            byte[] hashBytes = digest.digest(input.getBytes(StandardCharsets.UTF_8));
            
            // Convert hash bytes to hex string format
            StringBuilder hexString = new StringBuilder();
            for (byte b : hashBytes) {
                // Format each byte as a 2-character hexadecimal string
                String hex = Integer.toHexString(0xff & b);
                if (hex.length() == 1) {
                    hexString.append('0');
                }
                hexString.append(hex);
            }
            return hexString.toString();
            
        } catch (NoSuchAlgorithmException e) {
            // SHA-256 is guaranteed to be present in standard Java runtimes
            throw new RuntimeException("SHA-256 cryptographic algorithm not available in this runtime environment.", e);
        }
    }
}
