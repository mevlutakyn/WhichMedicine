import SwiftUI
import FirebaseAuth

struct RootView: View {
    @State private var isUserLoggedIn = false
    
    var body: some View {
        Group {
            if isUserLoggedIn {
                AnasayfaView() // TabBar'ın ve diğer her şeyin olduğu yer
            } else {
                GirisView() // Login/Register ekranın
            }
        }
        .onAppear {
            // Uygulama açıldığı an Firebase'e sorar: "Oturum açık mı?"
            Auth.auth().addStateDidChangeListener { _, user in
                if user != nil {
                    withAnimation { isUserLoggedIn = true }
                } else {
                    withAnimation { isUserLoggedIn = false }
                }
            }
        }
    }
}
