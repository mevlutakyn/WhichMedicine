import Foundation
import FirebaseAuth

class GirisServis {
    func GirisYap(email : String , password : String) async throws{
        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)

        }catch {
            throw error
        }
        
    }
}
