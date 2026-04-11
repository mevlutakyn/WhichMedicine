import Foundation

@MainActor
class GirisViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    @Published var isSuccess = false
    
    private let servis = GirisServis()
    
    func girisYap() {
        // Girdi kontrolü
        guard !email.isEmpty && !password.isEmpty else {
            self.errorMessage = "Lütfen tüm alanları doldurun."
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                try await servis.GirisYap(email: email, password: password)
                self.isSuccess = true
                self.isLoading = false
            } catch {
                self.errorMessage = "Giriş başarısız: \(error.localizedDescription)"
                self.isLoading = false
            }
        }
    }
}
