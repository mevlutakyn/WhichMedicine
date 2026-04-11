import SwiftUI

struct GirisView: View {
    // İş mantığını (Login, Hata yakalama vs.) yöneten ViewModel
    @StateObject private var viewModel = GirisViewModel()
    
    // Geçişi tetikleyecek değişken
    @State private var anasayfayaGec = false
    @State private var kayitOlGec = false
    
    var body: some View {
        VStack(spacing: 25) {
            
            Spacer()
            
            // Logo ve Başlık Alanı
            VStack(spacing: 15) {
                Image(systemName: "cross.case.fill") // İlaç/Sağlık temasına uygun bir ikon
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                    .foregroundColor(.blue)
                    .shadow(radius: 5)
                
                Text("MedScanner")
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundColor(.primary)
                
                Text("Akıllı İlaç Asistanınız")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .padding(.bottom, 20)
            
            // Kullanıcı Giriş Alanları
            VStack(spacing: 15) {
                TextField("E-posta Adresiniz", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                
                SecureField("Şifreniz", text: $viewModel.password)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
            }
            .padding(.horizontal, 10)
            
            // Hata Mesajı Gösterimi
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                    .transition(.opacity) // Hata mesajı yumuşak gelsin
            }
            
            // Giriş Butonu
            Button(action: {
                // Butona basıldığında ViewModel'deki giriş fonksiyonu tetiklenir
                viewModel.girisYap()
            }) {
                HStack {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Text("Giriş Yap")
                            .font(.headline)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
                .shadow(color: .blue.opacity(0.3), radius: 10, x: 0, y: 5)
                
            }
            .disabled(viewModel.isLoading) // Yüklenirken butona tekrar basılmasın
            .padding(.top, 10)
            HStack {
                Text("Hesabınız yok mu?")
                    .bold()
                Button("Kayıt Ol"){
                    kayitOlGec = true
                }
                .bold()
                
            }
            
            Spacer()
           
        }
        .padding(30)
        // 1. Özel arka planımızı çağırdık
        .standartArkaplan()
        
        // 2. Başarı durumunu dinliyoruz, başarılıysa "anasayfayaGec" tetikleniyor
        .onChange(of: viewModel.isSuccess) { basariliMi in
            if basariliMi {
                anasayfayaGec = true
            }
        }
        // 3. Özel tam ekran geçiş fonksiyonumuzu çağırdık
        .tamEkranGecis(tetikleyici: $anasayfayaGec) {
            AnasayfaView()
        }
        .tamEkranGecis(tetikleyici: $kayitOlGec){
            KayitOlView()
        }
        // Animasyonların daha akıcı olması için
        .animation(.easeInOut, value: viewModel.errorMessage)
    }
}

#Preview {
    GirisView()
}
