//
//  Awards.swift
//  Promptly
//
//  Created by Jatin Yarlagadda  on 3/12/2026.
//

import SwiftUI

struct AwardsPage: View {
    // True while the Awards tab is showing; opening it puts the current module's card in front
    var isActive = true
    
    // The saved learner: finished lessons and badges (Data/LearnerProfile.swift)
    @Environment(LearnerProfile.self) private var learner
    
    // For now every finished lesson earns its badge (see LearnerProfile+Lessons.swift)
    private var badgesEarned: Int { learner.badgesEarned }
    private var badgesTotal: Int { learner.badgesTotal }
    
    // Controls the centered holiday badges pop-up card
    @State private var showAllHolidayBadges = false
    // Where the holiday card sits on screen, so the pop-up can zoom out of it and back into it
    @State private var holidayCardFrame: CGRect = .zero
    
    var body: some View {
        
        ScrollView {
            // Header text on the leading edge, counter button pinned to the top trailing corner
            HStack(alignment: .top) {
                // A small, consistent gap groups the header text as one unit (HIG: Layout › Visual hierarchy)
                VStack(alignment: .leading, spacing: Spacing.xSmall) {
                    // Header: a secondary headline stacked above the large "Awards" title
                    
                    
                    Text("Awards")
                        .font(.largeTitle.bold())
                        .accessibilityAddTraits(.isHeader)
                        
                    
                    VStack(alignment: .leading){
                        
                        ProgressView(value: Double(badgesEarned), total: Double(badgesTotal))
                            .tint(.badgeGoldDark)
                        
                        Text("\(badgesEarned) of \(badgesTotal) earned.")
                            .font(.subheadline)
                        
                    }
                    .padding(Spacing.xSmall)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                // Account button: a white circle inside a tan circle, opens the Account page
                
                
                NavigationLink {
                    AccountPage()
                } label: {
                    ZStack{
                        Circle()
                            .fill(Color.counterRing)
                            .frame(width: 59, height: 59)
                        
                        Circle()
                            .fill(.white)
                            .frame(width: 51, height: 51)
                        
                        Image(systemName: "person")
                            .font(.title2)
                            .foregroundStyle(.headingText)
                    }
                }
                .buttonStyle(.plain)
                .padding(Spacing.small)
                .accessibilityLabel("Account")
            }
            .padding(.horizontal)
            
            
            
            
            // Module cards (one per module), always stacked like Apple Wallet, with the
            // module you're working on in front. It rotates to the next module once you finish one.
            ModuleBadgeStack(isActive: isActive)
                .padding(.horizontal)
            

            // Streaks card
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(.white)
                
                VStack(alignment: .leading, spacing: Spacing.medium) {
                    HStack {
                        Text("Streaks")
                            .font(.headline)
                        
                        Spacer()
                        
                        Text("Keep showing up")
                            .font(.caption.bold())
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        // 7-day streak (earned)
                        VStack(spacing: Spacing.xSmall) {
                            Image("badge-streak-7-day-v2")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 80, height: 80)
                            
                            Text("7-day streak")
                                .font(.subheadline.bold())
                            
                            Text("Earned 10 Dec")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        
                        // 30-day streak (locked)
                        VStack(spacing: Spacing.xSmall) {
                            // The lock is drawn into this image, so no lock icon on top
                            Image("badge-streak-30-day-locked-v2")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 80, height: 80)
                            
                            Text("30-day streak")
                                .font(.subheadline.bold())
                            
                            Text("7 of 30 days")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    
                   
                }
                .padding(Spacing.medium)
            }
            .padding(.horizontal)
            
            
            // Milestones card
//            ZStack {
//                RoundedRectangle(cornerRadius: 24)
//                    .fill(.white)
//                
//                VStack(alignment: .leading, spacing: Spacing.large) {
//                    HStack {
//                        Text("Milestones")
//                            .font(.headline)
//                        
//                        Spacer()
//                        
//                        Text("Big moments")
//                            .font(.caption.bold())
//                            .foregroundStyle(.secondary)
//                    }
//                    
//                    // Early Bird (earned)
//                    HStack(spacing: Spacing.medium) {
//                        Image("badge-early-bird")
//                            .resizable()
//                            .scaledToFit()
//                            .frame(width: 70, height: 70)
//                        
//                        VStack(alignment: .leading, spacing: Spacing.xSmall) {
//                            Text("Legendary")
//                                .font(.caption2.bold())
//                                .textCase(.uppercase)
//                                .foregroundStyle(.subheadingText)
//                            
//                            Text("Early Bird")
//                                .font(.headline)
//                            
//                            Text("Finish a lesson before 9am")
//                                .font(.caption)
//                                .foregroundStyle(.secondary)
//                            
//                            Text("Earned 26 Nov")
//                                .font(.caption.bold())
//                                .foregroundStyle(Color.badgeGreenDark)
//                                .padding(.horizontal, Spacing.small)
//                                .padding(.vertical, Spacing.xSmall)
//                                .background(Capsule().fill(Color.earnedPill))
//                        }
//                        
//                        Spacer()
//                    }
//                    
//                    // Flawless (locked)
//                    HStack(spacing: Spacing.medium) {
//                        ZStack(alignment: .bottomTrailing) {
//                            Image("badge-flawless-locked")
//                                .resizable()
//                                .scaledToFit()
//                            
//                            ZStack {
//                                Circle()
//                                    .fill(.black.opacity(0.8))
//                                    .frame(width: 20, height: 20)
//                                
//                                Image(systemName: "lock.fill")
//                                    .font(.system(size: 9))
//                                    .foregroundStyle(.white)
//                            }
//                        }
//                        .frame(width: 70, height: 70)
//                        
//                        VStack(alignment: .leading, spacing: Spacing.xSmall) {
//                            Text("Epic")
//                                .font(.caption2.bold())
//                                .textCase(.uppercase)
//                                .foregroundStyle(.subheadingText)
//                            
//                            Text("Flawless")
//                                .font(.headline)
//                            
//                            Text("Score 100 on a practice challenge")
//                                .font(.caption)
//                                .foregroundStyle(.secondary)
//                            
//                            Text("Best: 96")
//                                .font(.caption.bold())
//                            
//                            ProgressView(value: 96, total: 100)
//                                .tint(.badgeGreen)
//                        }
//                    }
//                    
//                    // Diamond prompter (locked)
//                    HStack(spacing: Spacing.medium) {
//                        ZStack(alignment: .bottomTrailing) {
//                            Image("badge-diamond-prompter-locked")
//                                .resizable()
//                                .scaledToFit()
//                            
//                            ZStack {
//                                Circle()
//                                    .fill(.black.opacity(0.8))
//                                    .frame(width: 20, height: 20)
//                                
//                                Image(systemName: "lock.fill")
//                                    .font(.system(size: 9))
//                                    .foregroundStyle(.white)
//                            }
//                        }
//                        .frame(width: 70, height: 70)
//                        
//                        VStack(alignment: .leading, spacing: Spacing.xSmall) {
//                            Text("Legendary")
//                                .font(.caption2.bold())
//                                .textCase(.uppercase)
//                                .foregroundStyle(.subheadingText)
//                            
//                            Text("Diamond prompter")
//                                .font(.headline)
//                            
//                            Text("Finish every lesson in the course")
//                                .font(.caption)
//                                .foregroundStyle(.secondary)
//                            
//                            Text("\(learner.lessonsDone) of \(SampleData.allLessons.count) lessons")
//                                .font(.caption.bold())
//                            
//                            ProgressView(value: Double(learner.lessonsDone), total: Double(SampleData.allLessons.count))
//                                .tint(.badgeGreen)
//                        }
//                    }
//                }
//                .padding(Spacing.medium)
//            }
//            .padding(.horizontal)
            // Extra breathing room before the holiday badges card
            .padding(.bottom, Spacing.small)
            
            // Holiday badges card: purple rounded box, content layered on top from the top-leading corner
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 28)
                    .fill(Color.holidayCard)

                // Card content (header text, badge tiles) goes here
                VStack(alignment: .leading, spacing: Spacing.medium) {
                    
                    // Card header with the "2 collected" pill on the right
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: Spacing.xSmall) {
                            Text("Limited time · Holiday editions")
                                .font(.caption.bold())
                                .textCase(.uppercase)
                                .foregroundStyle(Color.badgeGoldLight)
                            
                            Text("Holiday badges")
                                .font(.title2.bold())
                                .foregroundStyle(.white)
                            
                            Text("Only during each holiday. Miss one and it's back next year.")
                                .font(.subheadline)
                                .foregroundStyle(.white.opacity(0.85))
                        }
                        
                        Spacer()
                        
                        Text("\(HolidayBadges.collected.count) collected")
                            .font(.caption.bold())
                            .foregroundStyle(.white)
                            .padding(.horizontal, Spacing.small)
                            .padding(.vertical, Spacing.xSmall)
                            .background(Capsule().fill(.white.opacity(0.2)))
                    }
                    
                    // Big white tile: the holiday that's coming up next (Data/HolidayBadges.swift)
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white)
                        
                        HStack(spacing: Spacing.medium) {
                            // Locked badge art (the lock is drawn into the image)
                            Image(HolidayBadges.upNext.lockedImage)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 70, height: 70)
                                .accessibilityHidden(true)
                            
                            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                                Text(HolidayBadges.upNext.startsLabel())
                                    .font(.caption.bold())
                                    .foregroundStyle(.headingText)
                                    .padding(.horizontal, Spacing.small)
                                    .padding(.vertical, Spacing.xSmall)
                                    .background(Capsule().fill(Color.badgeGoldLight))
                                
                                Text(HolidayBadges.upNext.name)
                                    .font(.headline)
                                    .foregroundStyle(.headingText)
                                
                                Text("\(HolidayBadges.upNext.dateLabel) · \(HolidayBadges.upNext.requirement)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(Spacing.medium)
                    }
                    // Stacked edges peeking out below the tile hint that more holiday badges are inside
                    .background(alignment: .bottom) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white.opacity(0.3))
                                .padding(.horizontal, Spacing.large)
                                .offset(y: Spacing.medium)
                            
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white.opacity(0.55))
                                .padding(.horizontal, Spacing.medium)
                                .offset(y: Spacing.small)
                        }
                    }
                    // Make room for the peeking edges so they don't run into the row below
                    .padding(.bottom, Spacing.medium)
                    
                    // "See all" row: tells the user the card opens to the full collection
                    HStack(spacing: Spacing.xSmall) {
                        Text("\(HolidayBadges.comingUp.count) more holiday badges")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white.opacity(0.85))
                        
                        Spacer()
                        
                        Text("See all")
                            .font(.subheadline.bold())
                            .foregroundStyle(Color.badgeGoldLight)
                        
                        Image(systemName: "chevron.right")
                            .font(.subheadline.bold())
                            .foregroundStyle(Color.badgeGoldLight)
                    }
                }
                .padding(Spacing.large)
            }
            // Tapping anywhere on the card opens every holiday badge in a centered pop-up card
            .contentShape(RoundedRectangle(cornerRadius: 28))
            .onTapGesture {
                withAnimation(.holidayPopUp) {
                    showAllHolidayBadges = true
                }
            }
            // The pop-up zooms out of this card and back into it on close
            .onGeometryChange(for: CGRect.self) { proxy in
                proxy.frame(in: .global)
            } action: { frame in
                holidayCardFrame = frame
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Shows all holiday badges")
            .padding(.horizontal)
            
            
            // How badges rank: common → rarest
            ZStack {
                RoundedRectangle(cornerRadius: 24)
                    .fill(.appBackground)
                
                VStack(alignment: .leading, spacing: Spacing.medium) {
                    HStack {
                        Text("How badges rank")
                            .font(.headline)
                        
                        Spacer()
                        
                        Text("common → rarest")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        VStack(spacing: Spacing.xSmall) {
                            Image("badge-lesson-1-earned")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 56, height: 56)
                            
                            Text("Green")
                                .font(.caption.bold())
                            
                            Text("Learning")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        
                        VStack(spacing: Spacing.xSmall) {
                            Image("badge-streak-7-day-v2")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 56, height: 56)
                            
                            Text("Purple")
                                .font(.caption.bold())
                            
                            Text("Habits")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        
                        VStack(spacing: Spacing.xSmall) {
                            Image("badge-rank-winged-epic")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 56, height: 56)
                            
                            Text("Winged")
                                .font(.caption.bold())
                            
                            Text("Epic")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        
                        VStack(spacing: Spacing.xSmall) {
                            Image("badge-rank-holo-legendary")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 56, height: 56)
                            
                            Text("Holo")
                                .font(.caption.bold())
                            
                            Text("Legendary")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                .padding(Spacing.medium)
            }
            .padding(.horizontal)
        }
        // Cream page background so the white circle stands out
        .background(.appBackground)
        // Slightly blur the page while the holiday badges pop-up is open
        .blur(radius: showAllHolidayBadges ? 4 : 0)
        .overlay {
            GeometryReader { proxy in
                let container = proxy.frame(in: .global)
                // The pop-up card is centered with a slim margin so the page still shows around it
                let popUpFrame = CGRect(
                    x: Spacing.small,
                    y: max(Spacing.small, (proxy.size.height - 600) / 2),
                    width: proxy.size.width - Spacing.small * 2,
                    height: min(600, proxy.size.height - Spacing.small * 2)
                )
                // The holiday card's frame in this overlay's coordinates
                let cardFrame = holidayCardFrame.offsetBy(dx: -container.minX, dy: -container.minY)

                if showAllHolidayBadges {
                    // Tapping outside the card closes it
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { closeHolidayBadges() }

                    HolidayBadgesSheet(onClose: closeHolidayBadges)
                        // Content keeps its final size the whole time, so nothing stretches mid-animation
                        .frame(width: popUpFrame.width, height: popUpFrame.height)
                        .transition(.modifier(
                            active: CardMorph(frame: cardFrame, cornerRadius: 28, contentOpacity: 0),
                            identity: CardMorph(frame: popUpFrame, cornerRadius: 32, contentOpacity: 1)
                        ))
                        .shadow(color: .black.opacity(0.15), radius: 20, y: 8)
                        .accessibilityAddTraits(.isModal)
                        .accessibilityAction(.escape) { closeHolidayBadges() }
                }
            }
        }
    }
    
    
    
    
    
    
    
    

    private func closeHolidayBadges() {
        withAnimation(.holidayPopUp) {
            showAllHolidayBadges = false
        }
    }
}

// Grows the purple card shape from the holiday card's frame to the centered pop-up frame.
// The content isn't scaled; the rounded shape reveals it as it grows, like the App Store's Today cards.
private struct CardMorph: ViewModifier {
    var frame: CGRect
    var cornerRadius: CGFloat
    var contentOpacity: Double

    func body(content: Content) -> some View {
        content
            .frame(width: frame.width, height: frame.height)
            .background(Color.holidayCard)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            // Fade the whole card, not just its content, so no purple shape lingers over the holiday card on close
            .opacity(contentOpacity)
            .position(x: frame.midX, y: frame.midY)
    }
}

private extension Animation {
    // A gentle spring, similar to the system zoom transition
    static let holidayPopUp = Animation.spring(duration: 0.45, bounce: 0.15)
}










// Centered pop-up card with every holiday badge, opened from the holiday card on the Awards page
struct HolidayBadgesSheet: View {
    // Closes the pop-up; it's an overlay rather than a sheet, so the dismiss action doesn't apply
    var onClose: () -> Void
    
    var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.medium) {
                    
                    // Sheet header, matching the card it zoomed out of
                    VStack(alignment: .leading, spacing: Spacing.xSmall) {
                        Text("Limited time · Holiday editions")
                            .font(.caption.bold())
                            .textCase(.uppercase)
                            .foregroundStyle(Color.badgeGoldLight)
                        
                        Text("Holiday badges")
                            .font(.largeTitle.bold())
                            .foregroundStyle(.white)
                            .accessibilityAddTraits(.isHeader)
                        
                        Text("Only during each holiday. Miss one and it's back next year.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    
                    Text("Up next")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, Spacing.small)

                    // Big white tile: the holiday that's coming up next (Data/HolidayBadges.swift)
                    ZStack {
                        RoundedRectangle(cornerRadius: 20)
                            .fill(.white)

                        HStack(spacing: Spacing.medium) {
                            // Locked badge art (the lock is drawn into the image)
                            Image(HolidayBadges.upNext.lockedImage)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 70, height: 70)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: Spacing.xSmall) {
                                Text(HolidayBadges.upNext.startsLabel())
                                    .font(.caption.bold())
                                    .foregroundStyle(.headingText)
                                    .padding(.horizontal, Spacing.small)
                                    .padding(.vertical, Spacing.xSmall)
                                    .background(Capsule().fill(Color.badgeGoldLight))

                                Text(HolidayBadges.upNext.name)
                                    .font(.headline)
                                    .foregroundStyle(.headingText)

                                Text("\(HolidayBadges.upNext.dateLabel) · \(HolidayBadges.upNext.requirement)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()
                        }
                        .padding(Spacing.medium)
                    }
                    .accessibilityElement(children: .combine)

                    Text("Collected")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, Spacing.small)

                    // Collected holiday tiles: white boxes with a green "Earned" pill
                    if HolidayBadges.collected.isEmpty {
                        // Empty until a holiday passes with a lesson finished during it
                        Text("None yet. Finish a lesson during a holiday to collect its badge.")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.85))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(Spacing.medium)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(.white.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [4]))
                            )
                    } else {
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: Spacing.small),
                                            GridItem(.flexible(), spacing: Spacing.small)],
                                  spacing: Spacing.small) {
                            ForEach(HolidayBadges.collected) { holiday in
                                ZStack {
                                    RoundedRectangle(cornerRadius: 20)
                                        .fill(.white)

                                    VStack(spacing: Spacing.small) {
                                        Image(holiday.earnedImage)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 70, height: 70)
                                            .accessibilityHidden(true)

                                        Text(holiday.name)
                                            .font(.subheadline.bold())
                                            .foregroundStyle(.headingText)

                                        Text("Earned")
                                            .font(.caption.bold())
                                            .foregroundStyle(Color.badgeGreenDark)
                                            .padding(.horizontal, Spacing.small)
                                            .padding(.vertical, Spacing.xSmall)
                                            .background(Capsule().fill(Color.earnedPill))
                                    }
                                    .padding(Spacing.medium)
                                }
                                .accessibilityElement(children: .combine)
                            }
                        }
                    }

                    Text("Coming up")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .accessibilityAddTraits(.isHeader)
                        .padding(.top, Spacing.small)

                    // Locked holiday tiles: lighter purple boxes with a dashed outline, two per row
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: Spacing.small),
                                        GridItem(.flexible(), spacing: Spacing.small)],
                              spacing: Spacing.small) {
                        ForEach(HolidayBadges.comingUp) { holiday in
                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.holidayTileLocked)

                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(.white.opacity(0.4), style: StrokeStyle(lineWidth: 1, dash: [4]))

                                VStack(spacing: Spacing.small) {
                                    // Locked badge art (the lock is drawn into the image)
                                    Image(holiday.lockedImage)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 70, height: 70)
                                        .accessibilityHidden(true)

                                    Text(holiday.name)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(.white)
                                        .multilineTextAlignment(.center)

                                    Text(holiday.dateLabel)
                                        .font(.caption.bold())
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, Spacing.small)
                                        .padding(.vertical, Spacing.xSmall)
                                        .background(Capsule().fill(.white.opacity(0.2)))
                                }
                                .padding(Spacing.medium)
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                .padding(Spacing.large)
                
            }
            // Same purple as the card so the zoom feels like the card filling the screen
            .background(Color.holidayCard)

            // Close button pinned to the top-right corner. A plain button rather than a toolbar
            // item: this card sits inside the Awards tab, whose navigation bar is hidden.
            .overlay(alignment: .topTrailing) {
                Button {
                    onClose()
                } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(Circle().fill(.white.opacity(0.2)))
                }
                .accessibilityLabel("Close")
                .padding(Spacing.medium)
            }
    }
}


#Preview {
    // NavigationStack so the account button can open the Account page in the preview
    NavigationStack {
        AwardsPage()
    }
    .previewLearner()
}

