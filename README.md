# Promptly

iPhone app built with SwiftUI. Open `Promptly.xcodeproj` and press **⌘R** to run.

**Everyone needs Xcode 27.2 or later.** The project uses Apple's new JSON project file (`project.xcproj`), which older Xcode versions can't open.

## Folders

```
Promptly/
├── PromptlyApp.swift      Where the app starts. Picks the first screen.
├── Screens/               Every page of the app
├── Shared/                Used by more than one screen
├── Data/                  The app's data, and code that loads or saves it
└── Assets/
    ├── Assets.xcassets    Images, colours, app icon
    │   ├── Images/        General pictures and illustrations
    │   └── Badges/        Badge artwork (name each one after the badge id)
    └── Localizable.xcstrings   All the text the user sees
```

| Folder | What goes in it | Examples |
| --- | --- | --- |
| `Screens/` | One file per page, always named `<Name>Screen.swift` | `HomeScreen.swift`, `LessonScreen.swift` |
| `Shared/` | Buttons, cards, colours, spacing, helpers used by 2+ screens | `Colors.swift`, `Spacing.swift`, `PrimaryButton.swift` |
| `Data/` | Data types, lesson content, saving and loading | `Models.swift`, `SampleData.swift` |
| `Assets/` | Images, colours, app icon, app text | `Assets.xcassets`, `Localizable.xcstrings` |

Not sure where something goes? If it's a page, use `Screens`. If two screens need it, use `Shared`. If it's data, use `Data`.

When `Screens/` gets crowded, give a big screen its own folder: `Screens/Lesson/LessonScreen.swift`, plus the pieces only that screen uses (`QuizCard.swift`).

Xcode picks up every file in `Promptly/` automatically, so you can add, move, or rename files without touching the project file.

## Naming

- Name every file after the one main thing in it: `SettingsScreen.swift` holds `struct SettingsScreen`.
- Types use `PascalCase` (`LessonScreen`). Variables and functions use `camelCase` (`currentLesson`).
- **No two files can share a name**, even in different folders, or the build fails.
- Images: lowercase with dashes, e.g. `prompty-happy`. Badge images use the badge's `id` from `SampleData.swift`, e.g. `lesson-1`, `streak-7`.

## Working as a team (Git + GitHub)

Set up once (one person):
1. In Xcode: **Integrate → New Git Repository**, then **Integrate → New Remote** to push to GitHub as a private repo.
2. Add the other two as collaborators on GitHub. They use **Integrate → Clone** in Xcode.

Every piece of work:
1. **Pull first.** Integrate → Pull, so you start from the latest version.
2. **Make a branch** named after what you're doing: `jatin/home-screen`, `alex/badge-colours`.
3. **Commit small and often** with a clear message: "Add quiz answer feedback".
4. **Push and open a Pull Request** on GitHub. One other person looks at it, then merges it into `main`.
5. **Never commit straight to `main`.** It should always build and run.

Avoiding conflicts:
- **Split the screens** between the 3 of you so two people don't edit the same file at once.
- **Tell the others** before changing `Shared/`, `Data/Models.swift`, `Assets.xcassets`, or project settings (signing, app name, iOS version). These are used everywhere.
- Don't keep the project in iCloud Drive, Dropbox, or Google Drive. Git is the shared copy.
- If you get a conflict, ask the person who wrote the other change before picking a side.

## Apple design basics (Human Interface Guidelines)

- **Text:** use built-in text styles (`.font(.title)`, `.body`) so text grows with the user's text size setting (Dynamic Type).
- **Colour:** use system colours (`.primary`, `.secondary`) or colours from `Assets` with a Dark Mode version. Check every screen in Dark Mode.
- **Icons:** use SF Symbols (`Image(systemName: "star")`).
- **Tap targets:** make buttons at least 44×44 points.
- **VoiceOver:** give icon-only buttons an `.accessibilityLabel("…")`.
- **Navigation:** use `NavigationStack` and `TabView`. Don't build your own back button.
- **Layout:** keep content inside the safe area, and check it on the smallest and largest iPhone in the simulator.
- **App text:** write it in plain English in code. Xcode collects it into `Localizable.xcstrings` automatically.
- **Previews:** every screen and shared view gets a `#Preview` so anyone can see it without running the app.
