import SwiftUI

enum IlacKaynagi {
    case kisisel
    case topluluk
}

struct IlacDetayView: View {
    @StateObject private var viewModel: IlacDetayViewModel
    
    init(ilac: KayitliIlac, kaynak: IlacKaynagi) {
        _viewModel = StateObject(wrappedValue: IlacDetayViewModel(ilac: ilac, kaynak: kaynak))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                fotoğrafAlanı
                bilgiKartları
            }
            .padding()
        }
        .navigationTitle(viewModel.ilac.isim)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(.systemGroupedBackground))
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                ustButon
            }
        }
        .alert("Bilgi", isPresented: $viewModel.showAlert) {
            Button("Tamam", role: .cancel) { }
        } message: {
            Text(viewModel.alertMessage)
        }
    }
}

// MARK: - Bileşenler
extension IlacDetayView {
    private var ustButon: some View {
        Button(action: {
            if viewModel.kaynak == .kisisel {
                viewModel.topluluktaPaylas()
            } else {
                viewModel.profilineKaydet()
            }
        }) {
            if viewModel.isProcessing {
                ProgressView()
            } else {
                HStack(spacing: 4) {
                    if viewModel.isAlreadySharedOrSaved {
                        Text(viewModel.kaynak == .kisisel ? "Paylaşıldı" : "Kaydedildi")
                            .font(.caption.bold())
                        Image(systemName: "checkmark.circle.fill")
                    } else {
                        Image(systemName: viewModel.kaynak == .kisisel ? "square.and.arrow.up" : "bookmark")
                    }
                }
                .foregroundColor(viewModel.isAlreadySharedOrSaved ? .gray : .blue)
            }
        }
        .disabled(viewModel.isAlreadySharedOrSaved || viewModel.isProcessing)
    }
    
    // Fotoğraf ve Bilgi Kartları bölümleri (Daha önceki kodunla aynı kalabilir)
    private var fotoğrafAlanı: some View {
        Group {
            if let img = viewModel.ilac.image {
                Image(uiImage: img).resizable().scaledToFit().frame(maxHeight: 250).cornerRadius(16).shadow(radius: 5)
            } else {
                ZStack {
                    Color.blue.opacity(0.05)
                    Image(systemName: "pills.fill").font(.system(size: 60)).foregroundColor(.blue.opacity(0.3))
                }.frame(height: 200).cornerRadius(16)
            }
        }
    }
    
    private var bilgiKartları: some View {
        VStack(alignment: .leading, spacing: 12) {
            DetailRow(title: "İLAÇ ADI", content: viewModel.ilac.isim)
            DetailRow(title: "MUADİL İLAÇLAR", content: viewModel.ilac.muadiller)
            DetailRow(title: "ETKEN MADDE", content: viewModel.ilac.etkenMadde)
            DetailRow(title: "AMACI", content: viewModel.ilac.amac)
            DetailRow(title: "KULLANIM TALİMATI", content: viewModel.ilac.kullanim)
            DetailRow(title: "DOKTORA DANIŞIN", content: viewModel.ilac.doktoraSor)
            DetailRow(title: "HAMİLELİK / EMZİRME", content: viewModel.ilac.hamilelik)
            DetailRow(title: "BU DURUMDA KESİN", content: viewModel.ilac.durumdaKes)
        }
        .padding().background(Color.white).cornerRadius(16).shadow(color: .black.opacity(0.05), radius: 5)
    }
}


struct DetailRow: View {
    var title: String
    var content: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.blue)
            
            Text(content.isEmpty || content == "-" ? "Bilgi bulunamadı" : content)
                .font(.system(size: 15))
                .foregroundColor(.primary)
            
            Divider()
                .padding(.top, 4)
        }
        .padding(.vertical, 2)
    }
}
#Preview {
   
}
