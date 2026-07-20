package util;

import java.util.regex.Pattern;

/**
 * Utility class for validating patient details and user inputs.
 * Ensures the system rejects malformed, incomplete, or invalid data.
 */
public class ValidationUtil {

    // Regex compiled patterns for performance
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[a-zA-Z0-9_+&*-]+(?:\\.[a-zA-Z0-9_+&*-]+)*@(?:[a-zA-Z0-9-]+\\.)+[a-zA-Z]{2,7}$");
    
    // Allows digits, spaces, dashes, parentheses and optional leading '+'
    private static final Pattern PHONE_PATTERN = Pattern.compile("^\\+?[0-9\\s\\-\\(\\)]{7,20}$");

    /**
     * Checks if a string is null or empty.
     */
    public static boolean isEmpty(String str) {
        return str == null || str.trim().isEmpty();
    }

    /**
     * Validates that an email format is correct.
     */
    public static boolean isValidEmail(String email) {
        if (email == null) {
            return false;
        }
        return EMAIL_PATTERN.matcher(email).matches();
    }

    /**
     * Validates that a phone number format matches standard expressions.
     */
    public static boolean isValidPhone(String phone) {
        if (phone == null) {
            return false;
        }
        return PHONE_PATTERN.matcher(phone).matches();
    }

    /**
     * Validates that a patient's age is within a realistic human limit.
     */
    public static boolean isValidAge(int age) {
        return age >= 0 && age <= 125;
    }
}
