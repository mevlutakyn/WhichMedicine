import SwiftUI

// 1. Her Yerde Kullanılabilen Ortak Arkaplan Fonksiyonu
struct StandartArkaplanStili: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            // Açık maviden beyaza doğru tatlı bir geçiş (Gradient)
            LinearGradient(gradient: Gradient(colors: [Color.blue.opacity(0.15), Color.white]),
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            content // İçine koyduğumuz ekran
        }
    }
}

// 2. Tam Ekran Geçiş (FullScreenCover) İçin Özel Fonksiyon
extension View {
    // View'lara ".standartArkaplan()" özelliğini kazandırır
    func standartArkaplan() -> some View {
        self.modifier(StandartArkaplanStili())
    }
    
    // View'lara ".tamEkranGecis(tetikleyici: ... ) { ... }" özelliğini kazandırır
    func tamEkranGecis<T: View>(tetikleyici: Binding<Bool>, @ViewBuilder hedefView: @escaping () -> T) -> some View {
        self.fullScreenCover(isPresented: tetikleyici, content: hedefView)
    }
}
