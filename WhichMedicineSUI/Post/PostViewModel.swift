import SwiftUI
import FirebaseFirestore
import FirebaseAuth

@MainActor
class PostViewModel: ObservableObject {
    @Published var gonderiler: [Gonderi] = []
    @Published var aramaMetni: String = ""
    @Published var isLoading: Bool = true
    
    var filtrelenmisGonderiler: [Gonderi] {
        if aramaMetni.isEmpty {
            return gonderiler
        } else {
            return gonderiler.filter { $0.isim.localizedCaseInsensitiveContains(aramaMetni) }
        }
    }
    
    func gonderileriGetir() {
        let db = Firestore.firestore()
        
        db.collection("gonderiler")
            .order(by: "tarih", descending: true)
            .addSnapshotListener { [weak self] (querySnapshot, error) in
                guard let self = self else { return }
                self.isLoading = false
                
                if let error = error {
                    print("Firestore Çekme Hatası: \(error.localizedDescription)")
                    return
                }
                
                guard let documents = querySnapshot?.documents else { return }
                
                self.gonderiler = documents.compactMap { doc -> Gonderi? in
                    let data = doc.data()
                    
                    return Gonderi(
                        id: doc.documentID,
                        isim: data["isim"] as? String ?? "Bilinmeyen İlaç",
                        paylasanMail: data["paylasanID"] as? String ?? "Anonim",
                        fotoBase64: data["fotoBase64"] as? String ?? "",
                        etkenMadde: data["etkenMadde"] as? String ?? "-",
                        amac: data["amac"] as? String ?? "-",
                        kullanim: data["kullanim"] as? String ?? "-",
                        // Detay sayfası için eklenen ek alanlar
                        doktoraSor: data["doktoraSor"] as? String ?? "-",
                        hamilelik: data["hamilelik"] as? String ?? "-",
                        durumdaKes: data["durumdaKes"] as? String ?? "-",
                        saklama: data["saklama"] as? String ?? "-",
                        kullanma: data["kullanma"] as? String ?? "-",
                        muadiller: data["muadiller"] as? String ?? "-"
                    )
                }
            }
    }
}
