
//  WelcomePage.swift
//  PromptlyApp1
//
//  Created by Ava Flavian on 3/12/2026.
//

import Foundation
import SwiftUI
import Playgrounds
import AuthenticationServices

struct WelcomePage: View {
    @State private var showingCreateAccount = false
    @State private var showAppleProfileSummary = false
    @State private var appleName = ""
    
    var body: some View {
        
        ZStack {
            
            // Background
            Color(.appBackground)
                .ignoresSafeArea()
            
            ScrollView {
                
                VStack(alignment: .leading, spacing: 20) {
                    
                    // Brand Name
                    Text("PROMPTLY")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(
                            Color(.appBackground)
                        )
                    
                    // Speech Bubble
                    Text("Hi, I'm Prompty, your prompting guide!")
                        .font(.system(size: 14, weight: .bold))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    
                    // CHARACTER
                    
                    
                       
                    
                    // Main Heading
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Learn to Prompt.")
                        Text("Not to Copy.")
                    }
                    .font(.system(size: 24, weight: .heavy))
                    .foregroundStyle(
                        Color(.headingText)
                    )
                    
                    // Sign in Explanation
                    Text("Sign in to save your progress and collect your badges")
                        .font(.system(size: 12))
                        .foregroundStyle(.gray)
                        .fixedSize(horizontal: false, vertical: true)
                    
                    
                    
                    Spacer(minLength: 10)
                    
                    // Apple Sign In
                  
                    Button {
                       
                        appleName = "SimUser"
                        showAppleProfileSummary = true
                    } label: {
                        HStack {
                            Spacer()
                            Image(systemName: "applelogo")
                                .font(.title2)
                            Text("Continue with Apple")
                                .fontWeight(.semibold)
                            Spacer()
                        }
                        .frame(height: 50)
                        .background(Color.black)
                        .foregroundColor(.white)
                        .clipShape(Capsule())
                    }
                    .accessibilityLabel("Continue with Apple")
                    
                    
                    // Create Account
                    Button {
                        showingCreateAccount = true
                    } label: {
                        HStack(spacing: 6) {
                            Text("Create an account")
                            Image(systemName: "arrow.right")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundStyle(
                            Color(.primaryButton)
                        )
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(.white)
                        .clipShape(Capsule())
                    }
                    .sheet(isPresented: $showingCreateAccount) {
                        CreateAccountView()
                    }
                    
                    // Trial Leson (Visual - do we link this to first lesson?)
                    Text("Try a lesson first")
                        .font(.system(size: 13, weight: .bold))
                        .underline()
                        .foregroundStyle(
                            Color(.primaryButton)
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
                .padding(24)
                .frame(maxWidth: 380)
                .background(
                    Color(.appBackground)
                )
                .clipShape(RoundedRectangle(cornerRadius: 40))
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                
            }       // closes ScrollView
        }           // closes ZStack
        .sheet(isPresented: $showAppleProfileSummary) {
            ProfileSummaryView(username: appleName)
        }
    }               // closes body
} // closes ContentView

//create an account pop-up
struct CreateAccountView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var showPassword = false
    @State private var showError = false
    @State private var showProfileSummary = false
    private var isPasswordValid: Bool { password.count >= 8 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                // Heading and close button
                HStack {
                    Text("Create an account")
                        .font(.system(size: 28, weight: .heavy))
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18, weight: .bold))
                    }
                    .accessibilityLabel("Close")
                }

                Text("Save your progress. Collect badges. Build your prompting confidence.")

                Text("Your Name").font(.system(size: 14, weight: .bold))
                TextField("What should we call you?", text: $name)
                    .fieldBox()

                Text("Email Address").font(.system(size: 14, weight: .bold))
                TextField("you@example.com", text: $email)
#if os(iOS)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
#endif
                    .autocorrectionDisabled()
                    .fieldBox()

                Text("Password").font(.system(size: 14, weight: .bold))
                HStack {
                    if showPassword {
                        TextField("Create a password", text: $password)
                            .autocorrectionDisabled()
#if os(iOS)
                            .textInputAutocapitalization(.never)
#endif
                    } else {
                        SecureField("Create a password", text: $password)
                    }
                    Button { showPassword.toggle() } label: {
                        Image(systemName: showPassword ? "eye" : "eye.slash")
                    }
                    .accessibilityLabel(showPassword ? "Hide password" : "Show password")
                }
                .fieldBox()

                Text("Use at least 8 characters.")
                    .font(.system(size: 12))

                if showError {
                    Text("Please enter a valid email.")
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
                Button {
                    showError = !isValidEmail(email)
                    if !showError {
                        showProfileSummary = true
                    }
                } label: {
                    Text("Create an account")
                        .font(.headline.bold())
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(Color(.primaryButton))
                        .clipShape(Capsule())
                }
                .disabled(!isPasswordValid)
                .opacity(isPasswordValid ? 1 : 0.5)

                HStack(spacing: 4) {
                    Text("Already have an account?")
                    Button("Sign in") { dismiss() }
                        .foregroundStyle(Color(.primaryButton))
                }
                .font(.system(size: 14, weight: .bold))
                .frame(maxWidth: .infinity)

                Text("By creating an account, you agree to our \(Text("Terms of Service").underline()) and \(Text("Privacy Policy").underline()).")
                    .font(.system(size: 12))
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            .padding(24)
        }
        .foregroundStyle(Color(.headingText))
        .presentationBackground(Color(.appBackground))
        .presentationCornerRadius(40)
        .presentationDragIndicator(.visible)
    }
    }
    
// White rounded box used by all three fields
private extension View {
    func fieldBox() -> some View {
        self.padding()
            .frame(height: 54)
            .background(Color(.lessonAnswerBox))
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
    //Checking if email is valid
    func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = #"^[A-Za-z0-9_%+-]+(\.[A-Za-z0-9_%+-]+)*@([A-Za-z0-9]([A-Za-z0-9-]*[A-Za-z0-9])?\.)+[A-Za-z]{2,}$"#
        let predicate = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return predicate.evaluate(with: email)
    }

//Seeing pfp after creating an account on app
struct ProfileSummaryView: View {
    let username: String
    
    var body: some View {
        ZStack {
            Color(.appBackground)
                .ignoresSafeArea()
            VStack(spacing: 24) {
                Circle()
                    .fill(Color(.primaryButton))
                    .frame(width: 120, height: 120)
                    .overlay(
                        Text(firstInitial)
                            .font(.system(size: 64, weight: .heavy))
                            .foregroundColor(.white)
                    )
                
                Text(username)
                    .font(.system(size: 28, weight: .heavy))
                    .foregroundColor(Color(.headingText))
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
    }
    
    private var firstInitial: String {
        guard let first = username.trimmingCharacters(in: .whitespacesAndNewlines).first else { return "" }
        return String(first).uppercased()
    }
}

#Preview {
    WelcomePage()
}
