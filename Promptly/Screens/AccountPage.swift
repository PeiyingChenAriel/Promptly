//
//  AccountPage.swift
//  Promptly
//
//  Created by Jatin Yarlagadda  on 9/12/2026.
//
//  Opened from the account button on the Home and Awards pages.
//  Everything here comes from the saved LearnerProfile (Data/LearnerProfile.swift),
//  so name and email edits, streaks, lessons and badges stay between launches.
//

import SwiftUI

struct AccountPage: View {
    // The saved learner: name, email, streak, lessons and badges
    @Environment(LearnerProfile.self) private var learner
    
    // Asks "Sign out?" before signing out (HIG: confirm destructive actions)
    @State private var showSignOutConfirmation = false
    
    // Sign-in form fields (shown after signing out). Any name and email work for now.
    @State private var signInName = ""
    @State private var signInEmail = ""
    
    var body: some View {
        // Lets the Name and Email fields edit the saved profile directly
        @Bindable var learner = learner
        
        ScrollView {
            // A consistent gap between each section (HIG: Layout › Visual hierarchy)
            VStack(alignment: .leading, spacing: Spacing.large) {
                
                Text("Account")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)
                
                
                if learner.isSignedIn {
                
                // Profile card: initial in a gold circle, name and "Learning since" beside it,
                // then the Name and Email rows underneath
                ZStack {
                    RoundedRectangle(cornerRadius: 24)
                        .fill(.white)
                    
                    VStack(spacing: 0) {
                        HStack(spacing: Spacing.medium) {
                            ZStack {
                                Circle()
                                    .fill(Color.badgeGold)
                                    .frame(width: 56, height: 56)
                                
                                Text(learner.name.prefix(1))
                                    .font(.title2.bold())
                                    .foregroundStyle(.headingText)
                            }
                            .accessibilityHidden(true)
                            
                            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                                Text(learner.name)
                                    .font(.title3.bold())
                                    .foregroundStyle(.headingText)
                                
                                Text("Learning since \(learner.joinedAt.formatted(.dateTime.month(.wide).year()))")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(Spacing.medium)
                        .accessibilityElement(children: .combine)
                        
                        Divider()
                        
                        // Name row: tap the text to edit it (saved automatically)
                        HStack(spacing: Spacing.medium) {
                            Text("Name")
                                .font(.subheadline.bold())
                                .frame(width: 56, alignment: .leading)
                            
                            TextField("Your name", text: $learner.name)
                                .textContentType(.name)
                                .submitLabel(.done)
                            
                            Image(systemName: "pencil")
                                .foregroundStyle(.secondary)
                                .accessibilityHidden(true)
                        }
                        .padding(.horizontal, Spacing.medium)
                        .frame(minHeight: 52)
                        
                        Divider()
                        
                        // Email row: email keyboard, no auto-capitals or autocorrect
                        HStack(spacing: Spacing.medium) {
                            Text("Email")
                                .font(.subheadline.bold())
                                .frame(width: 56, alignment: .leading)
                            
                            TextField("Your email", text: $learner.email)
                                .textContentType(.emailAddress)
                                .keyboardType(.emailAddress)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                                .submitLabel(.done)
                            
                            Image(systemName: "pencil")
                                .foregroundStyle(.secondary)
                                .accessibilityHidden(true)
                        }
                        .padding(.horizontal, Spacing.medium)
                        .frame(minHeight: 52)
                    }
                }
                
                
                // Your progress: streak, lessons done and badges, one tile each
                VStack(alignment: .leading, spacing: Spacing.small) {
                    Text("Your progress")
                        .font(.title3.bold())
                        .accessibilityAddTraits(.isHeader)
                    
                    HStack(spacing: Spacing.small) {
                        
                        // Day streak
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                            
                            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                                // Deeper brand orange: 4.8:1 on the pale tile (the lighter orange is only 2.5:1)
                                Image(systemName: "flame.fill")
                                    .font(.headline)
                                    .foregroundStyle(Color(hex: 0xB4561A))
                                    .frame(width: 36, height: 36)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.incorrectFill))
                                    .padding(.bottom, Spacing.xSmall)
                                
                                Text("\(learner.currentStreak())")
                                    .font(.title2.bold())
                                
                                Text("day streak")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(Spacing.medium)
                        }
                        .accessibilityElement(children: .combine)
                        
                        // Lessons done
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                            
                            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                                Image(systemName: "book.closed.fill")
                                    .font(.headline)
                                    .foregroundStyle(Color.correctOutline)
                                    .frame(width: 36, height: 36)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.correctFill))
                                    .padding(.bottom, Spacing.xSmall)
                                
                                Text("\(learner.lessonsDone)/\(SampleData.allLessons.count)")
                                    .font(.title2.bold())
                                
                                Text("lessons done")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(Spacing.medium)
                        }
                        .accessibilityElement(children: .combine)
                        
                        // Badges
                        ZStack(alignment: .topLeading) {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white)
                            
                            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                                Image(systemName: "trophy.fill")
                                    .font(.headline)
                                    .foregroundStyle(Color.primaryButton)
                                    .frame(width: 36, height: 36)
                                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.primaryButton.opacity(0.12)))
                                    .padding(.bottom, Spacing.xSmall)
                                
                                Text("\(learner.badgesEarned)")
                                    .font(.title2.bold())
                                
                                Text("badges")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(Spacing.medium)
                        }
                        .accessibilityElement(children: .combine)
                    }
                    // All three tiles stay the same height
                    .fixedSize(horizontal: false, vertical: true)
                }
                
                } else {
                    
                    // Signed out: sign in on this same page. Any name and email work for now.
                    VStack(alignment: .leading, spacing: Spacing.small) {
                        Text("Sign in to start tracking your lessons, badges and streak.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        ZStack {
                            RoundedRectangle(cornerRadius: 24)
                                .fill(.white)
                            
                            VStack(spacing: 0) {
                                // Name row
                                HStack(spacing: Spacing.medium) {
                                    Text("Name")
                                        .font(.subheadline.bold())
                                        .frame(width: 56, alignment: .leading)
                                    
                                    TextField("Your name", text: $signInName)
                                        .textContentType(.name)
                                        .submitLabel(.next)
                                }
                                .padding(.horizontal, Spacing.medium)
                                .frame(minHeight: 52)
                                
                                Divider()
                                
                                // Email row: email keyboard, no auto-capitals or autocorrect
                                HStack(spacing: Spacing.medium) {
                                    Text("Email")
                                        .font(.subheadline.bold())
                                        .frame(width: 56, alignment: .leading)
                                    
                                    TextField("you@example.com", text: $signInEmail)
                                        .textContentType(.emailAddress)
                                        .keyboardType(.emailAddress)
                                        .textInputAutocapitalization(.never)
                                        .autocorrectionDisabled()
                                        .submitLabel(.done)
                                }
                                .padding(.horizontal, Spacing.medium)
                                .frame(minHeight: 52)
                            }
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
        // Dragging the page down closes the keyboard
        .scrollDismissesKeyboard(.interactively)
        // Sign out (or Sign in) pinned to the bottom, like the screenshot
        .safeAreaInset(edge: .bottom) {
            Group {
                if learner.isSignedIn {
                    Button {
                        showSignOutConfirmation = true
                    } label: {
                        Text("Sign out")
                            .font(.headline)
                            // Deep red for a destructive action · 5.9:1 on the cream button
                            .foregroundStyle(Color(hex: 0xB42318))
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(Capsule().fill(Color.trophyBox))
                    }
                } else {
                    // Purple, like the app's other main buttons · white text 7.4:1
                    Button {
                        withAnimation {
                            learner.signIn(name: signInName, email: signInEmail)
                        }
                        signInName = ""
                        signInEmail = ""
                    } label: {
                        Text("Sign in")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity, minHeight: 56)
                            .background(Capsule().fill(Color.primaryButton))
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, Spacing.small)
        }
        .confirmationDialog("Sign out?", isPresented: $showSignOutConfirmation, titleVisibility: .visible) {
            Button("Sign out", role: .destructive) {
                withAnimation {
                    learner.signOut()
                }
            }
        } message: {
            // Be upfront: there's no server yet, so signing out clears this device's progress
            Text("Your lessons, badges and streak on this device will be cleared.")
        }
        // Cream page background, same as the Awards page
        .background(.appBackground)
        // No title in the bar: the large "Account" heading above is the title
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview("Signed in") {
    NavigationStack {
        AccountPage()
    }
    .previewLearner()
}

#Preview("Signed out") {
    NavigationStack {
        SignedOutAccountPreview()
    }
    .previewLearner()
}

/// Signs the preview's temporary profile out, to show the sign-in form.
private struct SignedOutAccountPreview: View {
    @Environment(LearnerProfile.self) private var learner
    
    var body: some View {
        AccountPage()
            .onAppear { learner.signOut() }
    }
}
