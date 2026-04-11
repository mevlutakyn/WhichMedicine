import Foundation
import FirebaseAuth
import FirebaseFirestore

struct KayitliIlac: Identifiable {
    var id: String
    var isim: String
    var etkenMadde: String
    var amac: String
    var kullanim: String
    var doktoraSor: String
    var hamilelik: String
    var saklama: String
    var durumdaKes: String
    var kullanma: String
    var tarih: Date
    var fotoBase64: String
    var muadiller: String
    
    var image: UIImage? {
        guard let data = Data(base64Encoded: fotoBase64) else { return nil }
        return UIImage(data: data)
    }
}

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var savedMedicines: [KayitliIlac] = []
    @Published var userEmail: String = ""
    @Published var isLoading: Bool = true
    
    private var db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    func loadProfileData() {
        guard let user = Auth.auth().currentUser else {
            self.isLoading = false
            return
        }
        
        self.userEmail = user.email ?? "Bilinmeyen Kullanıcı"
        
        listener = db.collection("kullanicilar").document(user.uid).collection("ilaclar")
            .order(by: "tarih", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                self.isLoading = false
                
                guard let documents = snapshot?.documents else {
                    print("Hata veya belge yok: \(error?.localizedDescription ?? "Bilinmeyen hata")")
                    return
                }
                
                self.savedMedicines = documents.compactMap { doc -> KayitliIlac? in
                    let data = doc.data()
                    return KayitliIlac(
                        id: doc.documentID,
                        isim: data["isim"] as? String ?? "-",
                        etkenMadde: data["etkenMadde"] as? String ?? "-",
                        amac: data["amac"] as? String ?? "-",
                        kullanim: data["kullanim"] as? String ?? "-",
                        doktoraSor: data["doktoraSor"] as? String ?? "-",
                        hamilelik: data["hamilelik"] as? String ?? "-",
                        saklama: data["saklama"] as? String ?? "-",
                        durumdaKes: data["durumdaKes"] as? String ?? "-",
                        kullanma: data["kullanma"] as? String ?? "-",
                        tarih: (data["tarih"] as? Timestamp)?.dateValue() ?? Date(),
                        fotoBase64: data["fotoBase64"] as? String ?? "",
                        muadiller: data["muadiller"] as? String ?? ""
                    )
                }
            }
    }
    
    func cikisYap() {
        do {
            try Auth.auth().signOut()
            // Çıkış yapıldıktan sonra listener'ı manuel temizlemek güvenlidir
            listener?.remove()
        } catch {
            print("Çıkış yaparken hata: \(error.localizedDescription)")
        }
    }
    
    deinit {
        listener?.remove()
    }
    // MARK: - İLAÇ SİLME FONKSİYONU
    func ilaciSil(at offsets: IndexSet) {
        guard let user = Auth.auth().currentUser else { return }
        
        // Silinecek ilaçları belirle
        offsets.map { savedMedicines[$0] }.forEach { ilac in
            let ilacID = ilac.id
            
            // Firestore'dan sil
            db.collection("kullanicilar")
                .document(user.uid)
                .collection("ilaclar")
                .document(ilacID)
                .delete { error in
                    if let error = error {
                        print("Silme hatası: \(error.localizedDescription)")
                    } else {
                        print("İlaç başarıyla silindi.")
                    }
                }
        }
    }
}
