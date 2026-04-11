import SwiftUI

struct KayitOlView: View {
    @StateObject private var viewModel = KayitViewModel()
    @Environment(\.dismiss) var dismiss // Giriş ekranına geri dönmek için
    
    var body: some View {
        VStack(spacing: 25) {
            
            // Üst Kısım: Geri Dön Butonu ve Başlık
            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .foregroundColor(.blue)
                        .padding(10)
                        .background(Color.blue.opacity(0.1))
                        .clipShape(Circle())
                }
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 10) {
                Text("Yeni Hesap Oluştur")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("İlaçlarınızı güvenle takip etmek için kayıt olun.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 20)
            
            // Giriş Alanları
            VStack(spacing: 18) {
                CustomInputField(imageName: "envelope.fill", placeholder: "E-posta", text: $viewModel.email)
                CustomInputField(imageName: "lock.fill", placeholder: "Şifre", text: $viewModel.password, isSecure: true)
            }
            .padding(.top, 10)
            
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            // Kayıt Butonu
            Button(action: {
                viewModel.kayitOl()
            }) {
                ZStack {
                    RoundedRectangle(cornerRadius: 15)
                        .fill(Color.blue)
                        .frame(height: 55)
                        .shadow(color: .blue.opacity(0.3), radius: 10, y: 5)
                    
                    if viewModel.isLoading {
                        ProgressView().tint(.white)
                    } else {
                        Text("Kaydı Tamamla")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.top, 20)
            
            Spacer()
        }
        .padding(25)
        .standartArkaplan() // Daha önce tanımladığımız arka plan bileşeni
        .navigationBarHidden(true)
        .onChange(of: viewModel.isSuccess) { success in
            if success {
                dismiss() // Kayıt başarılıysa giriş ekranına yönlendirir
            }
        }
    }
}

// Yardımcı Bileşen: Şık Giriş Alanı
struct CustomInputField: View {
    var imageName: String
    var placeholder: String
    @Binding var text: String
    var isSecure: Bool = false
    
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: imageName)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            if isSecure {
                SecureField(placeholder, text: $text)
            } else {
                TextField(placeholder, text: $text)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(15)
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    KayitOlView()
}
