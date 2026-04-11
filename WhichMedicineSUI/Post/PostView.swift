import SwiftUI

struct PostView: View {
    @StateObject private var viewModel = PostViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all)
                
                Group {
                    if viewModel.isLoading && viewModel.gonderiler.isEmpty {
                        ProgressView("Topluluk Akışı yükleniyor...").scaleEffect(1.1)
                    } else if viewModel.filtrelenmisGonderiler.isEmpty && !viewModel.isLoading {
                        ContentUnavailableView.search(text: viewModel.aramaMetni)
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(viewModel.filtrelenmisGonderiler) { gonderi in
                                    // YÖNLENDİRME BURADA YAPILIYOR
                                    NavigationLink(destination: IlacDetayView(
                                        ilac: KayitliIlac(
                                            id: gonderi.id,
                                            isim: gonderi.isim,
                                            etkenMadde: gonderi.etkenMadde,
                                            amac: gonderi.amac,
                                            kullanim: gonderi.kullanim,
                                            doktoraSor: gonderi.doktoraSor,
                                            hamilelik: gonderi.hamilelik,
                                            saklama: gonderi.saklama,
                                            durumdaKes: gonderi.durumdaKes,
                                            kullanma: gonderi.kullanma,
                                            tarih: Date(),
                                            fotoBase64: gonderi.fotoBase64,
                                            muadiller: gonderi.muadiller
                                        ),
                                        kaynak: .topluluk // Bu parametre sayesinde buton "Kaydet" olacak
                                    )) {
                                        GonderiKarti(gonderi: gonderi)
                                    }
                                    .buttonStyle(PlainButtonStyle()) // Kartın maviye dönmesini engeller
                                }
                            }
                            .padding(.horizontal)
                            .padding(.top, 10)
                        }
                        .refreshable { viewModel.gonderileriGetir() }
                    }
                }
            }
            .navigationTitle("Topluluk Akışı")
            .searchable(text: $viewModel.aramaMetni, prompt: "İlaç adına göre ara...")
            .onAppear { viewModel.gonderileriGetir() }
        }
    }
}
// MARK: - 2. YENİLENMİŞ, MODERN GÖNDERİ KARTI BİLEŞENİ
struct GonderiKarti: View {
    let gonderi: Gonderi
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // 1. ÜST KISIM: İlaç Bilgileri (Resim + İsim + Etken Madde)
            HStack(spacing: 15) {
                // İlaç Resmi (Thumbnail)
                if let image = gonderi.image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 50, height: 50) // Küçük, kare resim (Thumbnail)
                        .clipShape(RoundedRectangle(cornerRadius: 10)) // Kenarları yuvarlatılmış
                        .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 2) // Hafif gölge
                } else {
                    // Resim yoksa gösterilecek placeholder
                    ZStack {
                        Color.blue.opacity(0.05) // Hafif mavi arka plan
                        Image(systemName: "pills.fill") // İlaç ikonu
                            .font(.system(size: 20))
                            .foregroundColor(.blue.opacity(0.3))
                    }
                    .frame(width: 50, height: 50)
                    .cornerRadius(10)
                }
                
                // İlaç Adı ve Etken Madde
                VStack(alignment: .leading, spacing: 3) {
                    // İlaç Adı (Daha küçük ve kalın: 16)
                    Text(gonderi.isim)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    // Etken Madde (Küçük ve gri: 13)
                    if !gonderi.etkenMadde.isEmpty {
                        Text(gonderi.etkenMadde)
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                            .lineLimit(1) // Tek satırda tut
                    }
                }
                
                Spacer() // Sağa yaslamak için
            }
            
            Divider() // İnce ayırıcı çizgi
            
            // 2. ORTA KISIM: İlacın Kullanım Amacı
            // (Metin boyutu küçültüldü: 14)
            Text(gonderi.amac)
                .font(.system(size: 14))
                .foregroundColor(.primary.opacity(0.9))
                .lineLimit(3) // Maksimum 3 satır göster
                .lineSpacing(3) // Satır arası boşluğu artırarak okunabilirliği artırdık
                .fixedSize(horizontal: false, vertical: true) // Yüksekliği metne göre ayarla
            
            Divider() // İnce ayırıcı çizgi
            
            // 3. ALT KISIM: Paylaşan Kullanıcı Bilgisi
            // (Mail boyutu ve ikon küçültüldü: 12)
            HStack(spacing: 6) {
                Image(systemName: "envelope.circle.fill") // Daha modern, dolu ikon
                    .font(.system(size: 14))
                    .foregroundColor(.blue.opacity(0.7))
                
                Text(gonderi.paylasanMail)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .padding(.top, 2) // Ayırıcıdan biraz daha uzaklaştır
        }
        .padding(14) // Kart içi boşluğu optimize ettik
        .background(Color(.systemBackground)) // Kart arka planı (bembeyaz)
        .cornerRadius(16) // Kenar yuvarlatmayı artırdık (Modern görünüm)
        .shadow(color: Color.black.opacity(0.06), radius: 6, x: 0, y: 3) // Daha yumuşak, modern gölge
    }
}

// MARK: - Önizleme (Preview)
// Tasarımı Xcode içinde hızlıca görmek için
#Preview {
    PostView()
}
