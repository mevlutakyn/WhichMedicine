import Vision
import UIKit

class VisionService {
    func recognizeMedicineName(from image: UIImage, completion: @escaping (String?) -> Void) {
        guard let cgImage = image.cgImage else {
            completion(nil)
            return
        }
        
        let request = VNRecognizeTextRequest { (request, error) in
            guard let observations = request.results as? [VNRecognizedTextObservation] else {
                completion(nil)
                return
            }
            
            //  İlaç isimleri genelde büyük puntolu olduğu için alan büyüklüğüne göre sıralıyoruz
            let sortedByArea = observations.sorted {
                let area1 = $0.boundingBox.width * $0.boundingBox.height
                let area2 = $1.boundingBox.width * $1.boundingBox.height
                return area1 > area2
            }
            
            //  En büyük alanı kaplayan ilk 2-3 sonucu alıp ilaç ismi tespiti yapıyoruz
            // Genelde en üstteki  eleman en güçlü adaydır.
            let topCandidate = sortedByArea.first?.topCandidates(1).first?.string
            
            completion(topCandidate)
        }
        
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        // İşlemi arka planda yapıp sonucu döndürüyoruz
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                try handler.perform([request])
            } catch {
                completion(nil)
            }
        }
    }
}
