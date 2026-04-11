import SwiftUI
import FirebaseFirestore
import FirebaseAuth

@MainActor
class IlacDetayViewModel: ObservableObject {
    let ilac: KayitliIlac
    let kaynak: IlacKaynagi
    
    @Published var isProcessing = false
    @Published var showAlert = false
    @Published var alertMessage = ""
    @Published var isAlreadySharedOrSaved = false
    
    init(ilac: KayitliIlac, kaynak: IlacKaynagi) {
        self.ilac = ilac
        self.kaynak = kaynak
        checkStatus()
    }
    
    // Sayfa açıldığında: Zaten paylaşıldı mı? veya Zaten kaydedildi mi?
    func checkStatus() {
        guard let user = Auth.auth().currentUser else { return }
        let db = Firestore.firestore()
        
        if kaynak == .kisisel {
            // Kendi ilacım: Toplulukta paylaştım mı?
            db.collection("gonderiler")
                .whereField("paylasanID", isEqualTo: user.email ?? "")
                .whereField("isim", isEqualTo: ilac.isim)
                .getDocuments { [weak self] snap, _ in
                    if let docs = snap?.documents, !docs.isEmpty {
                        DispatchQueue.main.async { self?.isAlreadySharedOrSaved = true }
                    }
                }
        } else {
            // Topluluk ilacı: Kendi profilime zaten kaydettim mi?
            db.collection("kullanicilar").document(user.uid).collection("ilaclar")
                .whereField("isim", isEqualTo: ilac.isim)
                .getDocuments { [weak self] snap, _ in
                    if let docs = snap?.documents, !docs.isEmpty {
                        DispatchQueue.main.async { self?.isAlreadySharedOrSaved = true }
                    }
                }
        }
    }
    
    // Paylaşma Fonksiyonu (Kendi ilacını topluluğa atar)
    func topluluktaPaylas() {
        guard kaynak == .kisisel else { return }
        isProcessing = true
        let db = Firestore.firestore()
        
        let veri: [String: Any] = [
            "isim": ilac.isim,
            "etkenMadde": ilac.etkenMadde,
            "amac": ilac.amac,
            "kullanim": ilac.kullanim,
            "paylasanID": Auth.auth().currentUser?.email ?? "Anonim",
            "tarih": FieldValue.serverTimestamp(),
            "muadiller": ilac.muadiller,
            "fotoBase64": ilac.fotoBase64
        ]
        
        db.collection("gonderiler").addDocument(data: veri) { [weak self] error in
            self?.isProcessing = false
            if error == nil {
                self?.isAlreadySharedOrSaved = true
                self?.alertMessage = "İlaç topluluk akışında paylaşıldı!"
                self?.showAlert = true
            }
        }
    }
    
    // KAYDETME FONKSİYONU (Topluluktan kendi profiline kopyalar)
    func profilineKaydet() {
        guard let uid = Auth.auth().currentUser?.uid else { return }
        isProcessing = true
        let db = Firestore.firestore()
        
        let yeniKayit: [String: Any] = [
            "isim": ilac.isim,
            "etkenMadde": ilac.etkenMadde,
            "amac": ilac.amac,
            "kullanim": ilac.kullanim,
            "doktoraSor": ilac.doktoraSor,
            "hamilelik": ilac.hamilelik,
            "durumdaKes": ilac.durumdaKes,
            "saklama": ilac.saklama,
            "fotoBase64": ilac.fotoBase64, // Fotoğrafı da kopyalıyoruz
            "tarih": FieldValue.serverTimestamp(),
            "kaydedenID": uid
        ]
        
        db.collection("kullanicilar").document(uid).collection("ilaclar")
            .addDocument(data: yeniKayit) { [weak self] error in
                self?.isProcessing = false
                if error == nil {
                    self?.isAlreadySharedOrSaved = true
                    self?.alertMessage = "İlaç başarıyla profilinize kaydedildi! ✅"
                    self?.showAlert = true
                }
            }
    }
}
