

import SwiftUI

struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var authService = AuthenticationService.shared
    
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var showPassword: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    @State private var agreedToTerms: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [
                        Color(hex: "A7BEAE"),
                        Color(hex: "97BC62"),
                        Color(hex: "A7BEAE")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        Spacer(minLength: 30)
                        
                        // Header
                        headerSection
                        
                        // Form
                        formSection
                        
                        // Terms
                        termsSection
                        
                        // Sign Up Button
                        signUpButton
                        
                        // Sign In Link
                        signInLink
                        
                        Spacer(minLength: 20)
                    }
                    .padding(.horizontal, 30)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white)
                            .font(.title3)
                    }
                }
            }
        }
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        VStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.2))
                    .frame(width: 90, height: 90)
                
                Image(systemName: "person.crop.circle.fill.badge.plus")
                    .font(.system(size: 50))
                    .foregroundColor(.white)
            }
            
            Text("Create Account")
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            
            Text("Start your travel journey today")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(.bottom, 10)
    }
    
    // MARK: - Form Section
    private var formSection: some View {
        VStack(spacing: 18) {
            // Name Field
            FormFieldView(
                icon: "person.fill",
                label: "Full Name",
                placeholder: "John Doe",
                text: $name
            )
            
            // Email Field
            FormFieldView(
                icon: "envelope.fill",
                label: "Email",
                placeholder: "your.email@example.com",
                text: $email,
                keyboardType: .emailAddress
            )
            
            // Password Field
            VStack(alignment: .leading, spacing: 8) {
                Label("Password", systemImage: "lock.fill")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                
                HStack {
                    Image(systemName: "key.fill")
                        .foregroundColor(.gray)
                    
                    if showPassword {
                        TextField("At least 6 characters", text: $password)
                    } else {
                        SecureField("At least 6 characters", text: $password)
                    }
                    
                    Button(action: { showPassword.toggle() }) {
                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                            .foregroundColor(.gray)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                
                // Password strength indicator
                if !password.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(0..<3) { index in
                            Rectangle()
                                .fill(passwordStrength > index ? strengthColor : Color.gray.opacity(0.3))
                                .frame(height: 4)
                                .cornerRadius(2)
                        }
                    }
                    .padding(.horizontal, 2)
                }
            }
            
            // Confirm Password
            FormFieldView(
                icon: "lock.fill",
                label: "Confirm Password",
                placeholder: "Re-enter password",
                text: $confirmPassword,
                isSecure: true
            )
            
            // Error Message
            if let error = errorMessage {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text(error)
                        .font(.caption)
                }
                .foregroundColor(.red)
                .padding(.horizontal)
                .padding(.vertical, 8)
                .background(Color.white.opacity(0.9))
                .cornerRadius(8)
            }
        }
    }
    
    // MARK: - Terms Section
    private var termsSection: some View {
        HStack(spacing: 10) {
            Button(action: { agreedToTerms.toggle() }) {
                Image(systemName: agreedToTerms ? "checkmark.square.fill" : "square")
                    .foregroundColor(agreedToTerms ? Color(hex: "F96167") : .white)
                    .font(.title3)
            }
            
            Text("I agree to the ")
                .foregroundColor(.white.opacity(0.8)) +
            Text("Terms & Conditions")
                .foregroundColor(.white)
                .underline()
        }
        .font(.caption)
    }
    
    // MARK: - Sign Up Button
    private var signUpButton: some View {
        Button(action: handleSignUp) {
            HStack {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Create Account")
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [Color(hex: "F96167"), Color(hex: "F9E795")],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundColor(.white)
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 5)
        }
        .disabled(isLoading || !agreedToTerms)
        .opacity(agreedToTerms ? 1.0 : 0.6)
        .padding(.horizontal, 10)
    }
    
    // MARK: - Sign In Link
    private var signInLink: some View {
        VStack(spacing: 15) {
            Rectangle()
                .fill(Color.white.opacity(0.3))
                .frame(height: 1)
                .padding(.horizontal, 40)
            
            Button(action: { dismiss() }) {
                HStack {
                    Text("Already have an account?")
                        .foregroundColor(.white.opacity(0.8))
                    Text("Sign In")
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                .font(.subheadline)
            }
        }
    }
    
    // MARK: - Password Strength
    private var passwordStrength: Int {
        var strength = 0
        if password.count >= 6 { strength += 1 }
        if password.count >= 10 { strength += 1 }
        if password.rangeOfCharacter(from: .decimalDigits) != nil &&
           password.rangeOfCharacter(from: .letters) != nil {
            strength += 1
        }
        return strength
    }
    
    private var strengthColor: Color {
        switch passwordStrength {
        case 1: return .red
        case 2: return .orange
        case 3: return .green
        default: return .gray
        }
    }
    
    // MARK: - Actions
    private func handleSignUp() {
        errorMessage = nil
        
        // Validation
        guard !name.isEmpty, !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all fields"
            return
        }
        
        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            return
        }
        
        guard agreedToTerms else {
            errorMessage = "Please agree to Terms & Conditions"
            return
        }
        
        isLoading = true
        
        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let result = authService.signUp(email: email, name: name, password: password)
            
            switch result {
            case .success:
                dismiss()
            case .failure(let error):
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
}

// MARK: - Form Field View
struct FormFieldView: View {
    let icon: String
    let label: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(label, systemImage: icon)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.9))
            
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.gray)
                
                if isSecure {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                        .textInputAutocapitalization(keyboardType == .emailAddress ? .never : .words)
                        .keyboardType(keyboardType)
                        .autocorrectionDisabled()
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
    }
}

#Preview {
    SignUpView()
}
