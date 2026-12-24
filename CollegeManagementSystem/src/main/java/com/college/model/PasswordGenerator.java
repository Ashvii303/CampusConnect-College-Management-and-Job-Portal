package com.college.model;
import org.mindrot.jbcrypt.BCrypt;

public class PasswordGenerator {
    public static void main(String[] args) {
        String password = "Faculty@123";
        String hash = BCrypt.hashpw(password, BCrypt.gensalt());

        System.out.println(hash);
    }
}
