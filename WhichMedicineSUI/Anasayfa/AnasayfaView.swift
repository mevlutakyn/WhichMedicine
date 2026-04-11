import SwiftUI
import PhotosUI

struct AnasayfaView: View {
    @StateObject private var viewModel = AnasayfaViewModel()
    @State private var showSourceSelection = false
    @State private var showCamera = false
    @State private var showGallery = false

    var body: some View {
        TabView {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 16) {
                        
                        taramaButonAlani
                        
                        if viewModel.isProcessing {
                            ProgressView().padding()
                        }

                        // ✅ SADECE GERÇEK İLAÇSA GÖSTER
                        if !viewModel.medicineName.isEmpty &&
                            viewModel.errorMessage == nil &&
                            viewModel.isValidMedicine {
                            kayitKarti
                        }

                        if let details = viewModel.drugDetails {
                            bilgiKutulari(details: details)
                        }

                        mesajGosterimi
                    }
                }
                .standartArkaplan()
                .navigationTitle("MedScanner")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        dilSecici
                    }
                }
                .confirmationDialog("Seçim", isPresented: $showSourceSelection) {
                    Button("Kamera") { showCamera = true }
                    Button("Galeriden Seç") { showGallery = true }
                }
                .sheet(isPresented: $showCamera) {
                    CameraPicker(image: $viewModel.uiImage)
                        .onDisappear {
                            viewModel.kameraKapatildi()
                        }
                }
                .photosPicker(isPresented: $showGallery,
                              selection: $viewModel.selectedItem,
                              matching: .images)
            }
            .tabItem { Label("Anasayfa", systemImage: "house.fill") }

            PostView()
                .tabItem { Label("Gönderiler", systemImage: "list.bullet.rectangle.portrait.fill") }

            ProfilView()
                .tabItem { Label("Profil", systemImage: "person.fill") }
        }
    }
}

extension AnasayfaView {
    
    private var taramaButonAlani: some View {
        Button(action: { showSourceSelection = true }) {
            VStack(spacing: 8) {
                Image(systemName: "viewfinder.circle.fill")
                    .font(.system(size: 40))
                Text(viewModel.selectedLanguage.photoSelectText)
                    .font(.headline)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(Color.white.opacity(0.7))
            .cornerRadius(15)
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(Color.blue.opacity(0.3),
                            style: StrokeStyle(lineWidth: 1, dash: [5]))
            )
        }
        .padding(.horizontal)
    }

    private var kayitKarti: some View {
        HStack {
            if let image = viewModel.uiImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 60, height: 60)
                    .cornerRadius(10)
            }

            Text(viewModel.medicineName)
                .font(.title3)
                .bold()

            Spacer()

            Button("Kaydet") {
                viewModel.ilaciKaydet()
            }
            
            .buttonStyle(.borderedProminent)
            .tint(.green)
            // ✅ TAM GÜVENLİ KONTROL
            .disabled(
                viewModel.errorMessage != nil ||
                viewModel.isProcessing ||
                viewModel.medicineName.isEmpty ||
                !viewModel.isValidMedicine
            )
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .padding(.horizontal)
    }

    @ViewBuilder
    private func bilgiKutulari(details: DrugDetails) -> some View {
        VStack(spacing: 10) {
            TextDuzenleme(mesaj: details.muadiller?.joined(separator: ", ") ?? "", baslik: "MUADİLLER")
            TextDuzenleme(mesaj: details.active_ingredient?.joined(separator: ", ") ?? "", baslik: "ETKEN MADDE")
            TextDuzenleme(mesaj: details.purpose?.joined(separator: "\n") ?? "", baslik: "AMAÇ")
            TextDuzenleme(mesaj: details.indications_and_usage?.joined(separator: "\n") ?? "", baslik: "KULLANIM ŞEKLİ")
            TextDuzenleme(mesaj: details.do_not_use?.joined(separator: "\n") ?? "", baslik: "KULLANILMAMASI GEREKENLER")
            TextDuzenleme(mesaj: details.ask_doctor?.joined(separator: "\n") ?? "", baslik: "DOKTORA DANIŞIN")
            TextDuzenleme(mesaj: details.stop_use?.joined(separator: "\n") ?? "", baslik: "Hangi Durumda Kesilmeli")
            TextDuzenleme(mesaj: details.pregnancy?.joined(separator: "\n") ?? "", baslik: "HAMİLELİK / EMZİRME")
            TextDuzenleme(mesaj: details.storage_and_handling?.joined(separator: "\n") ?? "", baslik: "SAKLAMA KOŞULLARI")
        }
        .padding(.horizontal)
    }

    private var dilSecici: some View {
        Picker("", selection: $viewModel.selectedLanguage) {
            Text("TR").tag(AppLanguage.turkish)
            Text("EN").tag(AppLanguage.english)
        }
        .pickerStyle(.segmented)
        .frame(width: 80)
    }

    private var mesajGosterimi: some View {
        Group {
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            if let success = viewModel.saveMessage {
                Text(success)
                    .foregroundColor(.green)
                    .font(.caption)
            }
        }
    }
}
