import FirebaseAuth
import FirebaseFirestore
import Foundation

class KayitServis {
    func kullaniciOlustur(email: String, password: String) async throws {
        // 1. Firebase Auth ile kullanıcıyı oluştur
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        let uid = result.user.uid
        
        // 2. Firestore'da kullanıcı için bir doküman oluştur
        let db = Firestore.firestore()
        try await db.collection("kullanicilar").document(uid).setData([
            "email": email,
            "kayitTarihi": FieldValue.serverTimestamp(),
            "uid": uid
        ])
    }
}
