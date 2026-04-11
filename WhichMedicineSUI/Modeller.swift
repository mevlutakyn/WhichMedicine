import Foundation
import SwiftUI

struct RecognizedMedicine {
    var name: String
    var confidence: Float
}

struct MedicineModel: Identifiable {
    let id = UUID()
    var name: String      // Fotoğraftan gelen isim
    var dosage: String?   // Fotoğraftan gelen mg değeri
    var rawText: String   // Ham metin
}


struct FDAResponse: Codable {
    let results: [DrugDetails]?
}

struct DrugDetails: Codable {
    var active_ingredient: [String]?
    var purpose: [String]?
    var indications_and_usage: [String]?
    var warnings: [String]?
    var muadiller: [String]? // 1. adımdan (tempMuadiller) buraya eklenecek
    var ask_doctor: [String]?
    var stop_use: [String]?
    var do_not_use: [String]?
    var pregnancy: [String]?
    var storage_and_handling: [String]?
}

enum AppLanguage: String, CaseIterable {
    case turkish = "TR"
    case english = "EN"
    
    // UI Başlıkları
    var drugNameTitle: String { self == .turkish ? "İlaç Adı" : "Drug Name" }
    var activeIngredientTitle: String { self == .turkish ? "Etken Madde" : "Active Ingredient" }
    var purposeTitle: String { self == .turkish ? "Kullanım Amacı" : "Purpose" }
    var usageTitle: String { self == .turkish ? "Kullanım Şekli" : "Usage" }
    var warningsTitle: String { self == .turkish ? "Uyarılar" : "Warnings" }
    var doNotUseTitle: String { self == .turkish ? "Kullanılmaması Gerekenler" : "Do Not Use" }
    var askDoctorTitle: String { self == .turkish ? "Doktora Danışın" : "Ask a Doctor" }
    var stopUseTitle: String { self == .turkish ? "Kullanımı Durdurun" : "Stop Use" }
    var pregnancyTitle: String { self == .turkish ? "Hamilelik / Emzirme" : "Pregnancy / Breastfeeding" }
    var storageTitle: String { self == .turkish ? "Saklama Koşulları" : "Storage" }
    
    var processingText: String { self == .turkish ? "Veriler İşleniyor..." : "Processing Data..." }
    var photoSelectText: String { self == .turkish ? "Fotoğraf Seç" : "Select Photo" }
}
struct OpenFDA: Codable {
    let brand_name: [String]?
    let generic_name: [String]? // Muadil ilaçlar burada tutulur.
    let substance_name: [String]?
}

struct Gonderi: Identifiable {
    let id: String
    let isim: String
    let paylasanMail: String
    let fotoBase64: String
    let etkenMadde: String
    let amac: String
    let kullanim: String
    
    // Yeni eklenen alanlar
    let doktoraSor: String
    let hamilelik: String
    let durumdaKes: String
    let saklama: String
    let kullanma: String
    let muadiller: String

    var image: UIImage? {
        guard let data = Data(base64Encoded: fotoBase64) else { return nil }
        return UIImage(data: data)
    }
}
struct TranslationResponse: Codable {
    let data: TranslationData
}
struct TranslationData: Codable {
    let translations: [TranslationItem]
}
struct TranslationItem: Codable {
    let translatedText: String
}
