import Foundation
import SwiftUI
import PhotosUI
import FirebaseAuth
import FirebaseFirestore

@MainActor
class AnasayfaViewModel: ObservableObject {

    @Published var selectedItem: PhotosPickerItem? {
        didSet { handleImageSelection(item: selectedItem) }
    }

    @Published var uiImage: UIImage?
    @Published var medicineName: String = ""
    @Published var currentPhotoBase64: String = ""
    @Published var drugDetails: DrugDetails?
    @Published var isProcessing: Bool = false
    @Published var errorMessage: String?
    @Published var saveMessage: String?
    
  
    @Published var isValidMedicine: Bool = false

    private var tempMuadiller: [String] = []
    @Published var selectedLanguage: AppLanguage = .turkish

    let apiKey = "YOUR_API_KEY_HERE"

    func kameraKapatildi() {
        if let img = uiImage {
            recognizeWithAI(image: img)
        }
    }

    // MARK: - 1. ADIM
    func recognizeWithAI(image: UIImage) {
        self.isProcessing = true
        self.resetData()

        Task {
            let processedBase64 = await Task.detached(priority: .userInitiated) { () -> String? in
                return image.jpegData(compressionQuality: 0.3)?
                    .base64EncodedString()
            }.value

            guard let base64 = processedBase64 else {
                self.errorMessage = "Görsel işlenemedi."
                self.isProcessing = false
                return
            }

            self.currentPhotoBase64 = base64

            let prompt = """
            Görselin bir ilaç içerip içermediğini kontrol et.
            Eğer ilaç değilse sadece 'ILAC DEGIL' yaz.
            Eğer ilaçsa:
            1. satır: ilaç adı
            2. satır: 3 muadil (virgülle)
            """

            do {
             

                let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=\(apiKey)")!
                
                var request = URLRequest(url: url)
                request.httpMethod = "POST"
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")

                let body: [String: Any] = [
                    "contents": [[
                        "parts": [
                            ["text": prompt],
                            ["inlineData": ["mimeType": "image/jpeg", "data": base64]]
                        ]
                    ]]
                ]

                request.httpBody = try JSONSerialization.data(withJSONObject: body)

                let (data, response) = try await URLSession.shared.data(for: request)

                // Hata gövdesini yakalamak ve error.message'i göstermek için
                if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
                    let serverBody = String(data: data, encoding: .utf8) ?? "<no body>"
                    var friendly = serverBody
                    if let jsonObj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let err = jsonObj["error"] as? [String: Any],
                       let msg = err["message"] as? String {
                        friendly = msg
                    }
                    self.errorMessage = "Sunucu hatası (\(httpResponse.statusCode))\n\n\(friendly)"
                    self.isProcessing = false
                    return
                }

                //  GÜVENLİ PARSE
                guard
                    let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                    let candidates = json["candidates"] as? [[String: Any]],
                    let firstCandidate = candidates.first,
                    let content = firstCandidate["content"] as? [String: Any],
                    let parts = content["parts"] as? [[String: Any]],
                    let firstPart = parts.first,
                    let text = firstPart["text"] as? String
                else {
                    self.errorMessage = "Yapay zeka yanıtı okunamadı."
                    self.isProcessing = false
                    return
                }

                let lines = text
                    .components(separatedBy: .newlines)
                    .filter { !$0.isEmpty }

                guard let firstLine = lines.first else {
                    self.errorMessage = "İlaç ismi bulunamadı."
                    self.isProcessing = false
                    return
                }

                let normalized = firstLine
                    .lowercased()
                    .replacingOccurrences(of: "ı", with: "i")

                // ❌ İLAÇ DEĞİL
                if normalized.contains("ilac degil") {
                    self.errorMessage = "Görselde ilaç bulunamadı ❌"
                    self.isValidMedicine = false
                    self.isProcessing = false
                    return
                }

                // ✅ İLAÇ
                self.medicineName = firstLine.trimmingCharacters(in: .whitespaces)
                self.isValidMedicine = true

                // muadiller
                if lines.count > 1 {
                    self.tempMuadiller = lines[1]
                        .components(separatedBy: ",")
                        .map { $0.trimmingCharacters(in: .whitespaces) }
                }

                // 2. API
                await fetchDrugDetails(name: self.medicineName)

            } catch {
                self.errorMessage = "Bağlantı hatası: \(error.localizedDescription)"
                self.isProcessing = false
            }
        }
    }

    // MARK: - 2. ADIM
    private func fetchDrugDetails(name: String) async {

        let prompt = """
        Sen uzman bir eczacısın. '\(name)' adlı ilaç için bilgileri TÜRKÇE olarak ver.
        ÇOK ÖNEMLİ KURALLAR:
        1. Sadece geçerli bir JSON döndür, dışına hiçbir metin veya markdown etiketi (```json gibi) yazma.
        2. JSON anahtarlarını (keys) KESİNLİKLE aşağıda verdiğim gibi İngilizce bırak, asla Türkçeye çevirme!
        3. Tüm değerleri bir DİZİ (array of strings) formatında döndür. Bilgi yoksa [] döndür.

        {
            "active_ingredient": ["..."],
            "purpose": ["..."],
            "indications_and_usage": ["..."],
            "warnings": ["..."],
            "ask_doctor": ["..."],
            "stop_use": ["..."],
            "do_not_use": ["..."],
            "pregnancy": ["..."],
            "storage_and_handling": ["..."]
        }
        """

        do {
        

            let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=\(apiKey)")!
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            let body: [String: Any] = [
                "contents": [["parts": [["text": prompt]]]]
            ]

            request.httpBody = try JSONSerialization.data(withJSONObject: body)

            let (data, response) = try await URLSession.shared.data(for: request)

            if let httpResponse = response as? HTTPURLResponse, !(200...299).contains(httpResponse.statusCode) {
                let serverBody = String(data: data, encoding: .utf8) ?? "<no body>"
                var friendly = serverBody
                if let jsonObj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let err = jsonObj["error"] as? [String: Any],
                   let msg = err["message"] as? String {
                    friendly = msg
                }
                self.errorMessage = "Detay API hatası (\(httpResponse.statusCode))\n\n\(friendly)"
                self.isProcessing = false
                return
            }

            guard
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                let candidates = json["candidates"] as? [[String: Any]],
                let content = candidates.first?["content"] as? [String: Any],
                let parts = content["parts"] as? [[String: Any]],
                let rawText = parts.first?["text"] as? String
            else {
                self.errorMessage = "Detay alınamadı"
                self.isProcessing = false
                return
            }

            let cleaned = rawText
                .replacingOccurrences(of: "```json", with: "")
                .replacingOccurrences(of: "```", with: "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            print("GELEN JSON: \(cleaned)")

            if let jsonData = cleaned.data(using: .utf8) {
                do {
                    var decoded = try JSONDecoder().decode(DrugDetails.self, from: jsonData)
                    decoded.muadiller = self.tempMuadiller
                    self.drugDetails = decoded
                } catch {
                    self.errorMessage = "JSON parse hatası"
                }
            }

        } catch {
            self.errorMessage = "Detay API hatası"
        }

        self.isProcessing = false
    }

    // MARK: - KAYDET
    func ilaciKaydet() {
        guard
            let uid = Auth.auth().currentUser?.uid,
            isValidMedicine,
            !medicineName.isEmpty
        else { return }

        let db = Firestore.firestore()
        let ilaclarRef = db.collection("kullanicilar").document(uid).collection("ilaclar")

        // 1. Önce ilacın veritabanında olup olmadığını sorguluyoruz
        ilaclarRef.whereField("isim", isEqualTo: medicineName).getDocuments { snapshot, error in
            
            // Hata kontrolü
            if let error = error {
                self.errorMessage = error.localizedDescription
                return
            }
            
            // 2. Eğer snapshot içinde döküman varsa (yani ilaç zaten kayıtlıysa) işlemi durdur
            guard let documents = snapshot?.documents, documents.isEmpty else {
                self.errorMessage = "Bu ilaç zaten kayıtlı ⚠️" // Kullanıcıya vereceğin uyarı mesajı
                return
            }
            
            // 3. Eğer snapshot boşsa (ilaç yoksa), yeni kaydı ekle
            ilaclarRef.addDocument(data: [
                "isim": self.medicineName
            ]) { error in
                if let error = error {
                    self.errorMessage = error.localizedDescription
                } else {
                    self.saveMessage = "Kaydedildi ✅"
                }
            }
        }
    }

    private func resetData() {
        errorMessage = nil
        saveMessage = nil
        drugDetails = nil
        medicineName = ""
        isValidMedicine = false
    }

    private func handleImageSelection(item: PhotosPickerItem?) {
        guard let item else { return }

        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                self.uiImage = image
                self.recognizeWithAI(image: image)
            }
        }
    }
}

