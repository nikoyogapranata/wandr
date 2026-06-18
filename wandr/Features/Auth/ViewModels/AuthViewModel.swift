import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isAuthenticated: Bool = false
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil
    @Published var currentUser: FirebaseAuth.User? = nil
    @Published var showTasteProfileSetup: Bool = false

    private var authHandle: AuthStateDidChangeListenerHandle?

    init() {
        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            Task { @MainActor [weak self] in
                guard let self else { return }
                self.currentUser = user
                guard let user else {
                    self.isAuthenticated = false
                    self.showTasteProfileSetup = false
                    return
                }
                // Route the user based on whether their taste profile is complete
                let profileComplete = await self.checkIfTasteProfileExists(uid: user.uid)
                if profileComplete {
                    self.isAuthenticated = true
                } else {
                    self.showTasteProfileSetup = true
                }
            }
        }
    }

    deinit {
        if let handle = authHandle {
            Auth.auth().removeStateDidChangeListener(handle)
        }
    }

    // MARK: - Sign In

    func signIn(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            try await Auth.auth().signIn(withEmail: email, password: password)
            // Auth state listener handles isAuthenticated / showTasteProfileSetup
        } catch {
            errorMessage = friendlyMessage(for: error)
        }
    }

    // MARK: - Sign Up

    func signUp(email: String, password: String, fullName: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let uid = result.user.uid

            // Persist a user document in Firestore with tasteProfileComplete = false
            try await FirebaseService.shared.saveUserProfile(uid: uid, email: email, displayName: fullName)

            // Auth listener will detect the new user and set showTasteProfileSetup = true
            // because the document has tasteProfileComplete = false
        } catch {
            errorMessage = friendlyMessage(for: error)
        }
    }

    // MARK: - Apple Sign In (stub)

    func signInWithApple() {
        print("Apple Sign In coming soon")
    }

    // MARK: - Sign Out

    func signOut() {
        try? Auth.auth().signOut()
        currentUser = nil
        isAuthenticated = false
        showTasteProfileSetup = false
    }

    // MARK: - Taste profile check

    func checkIfTasteProfileExists() async -> Bool {
        guard let uid = currentUser?.uid else { return false }
        return await checkIfTasteProfileExists(uid: uid)
    }

    private func checkIfTasteProfileExists(uid: String) async -> Bool {
        do {
            return try await FirebaseService.shared.checkTasteProfileComplete(uid: uid)
        } catch {
            return false
        }
    }

    // MARK: - Human-readable Firebase errors

    private func friendlyMessage(for error: Error) -> String {
        let code = (error as NSError).code
        switch code {
        case AuthErrorCode.userNotFound.rawValue:
            return "No account found with this email."
        case AuthErrorCode.wrongPassword.rawValue:
            return "Incorrect password. Please try again."
        case AuthErrorCode.emailAlreadyInUse.rawValue:
            return "An account with this email already exists."
        case AuthErrorCode.weakPassword.rawValue:
            return "Password must be at least 6 characters."
        case AuthErrorCode.invalidEmail.rawValue:
            return "Please enter a valid email address."
        case AuthErrorCode.networkError.rawValue:
            return "Network error. Check your connection and try again."
        default:
            return "Something went wrong. Please try again."
        }
    }
}
