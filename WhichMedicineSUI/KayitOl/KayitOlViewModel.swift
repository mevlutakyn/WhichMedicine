
import Foundation
@MainActor
class KayitViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isSuccess = false
    
    private let servis = KayitServis()
    
    func kayitOl() {
        guard !email.isEmpty && !password.isEmpty else {
            errorMessage = "Lütfen tüm alanları doldurun."
            return
        }
        
        isLoading = true
        Task {
            do {
                try await servis.kullaniciOlustur(email: email, password: password)
                self.isSuccess = true
                self.isLoading = false
            } catch {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
}
