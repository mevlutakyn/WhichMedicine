import SwiftUI

struct TextDuzenleme: View {
    var mesaj: String
    var baslik: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            // BAŞLIK: Küçük (11), kalın ve gri
            Text(baslik.uppercased())
                .font(.system(size: 7, weight: .bold))
                .foregroundColor(.gray)
            
            // MESAJ: Normal boyut (14) ve siyah. Boşsa "-" gösterir
            Text(mesaj.isEmpty ? "-" : mesaj)
                .font(.system(size: 10, weight: .regular))
                .foregroundColor(mesaj.isEmpty ? .gray.opacity(0.5) : .primary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(8)
        .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1) // Hafif modern gölge
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.gray.opacity(0.15), lineWidth: 1) // İnce dış çerçeve
        )
    }
}

#Preview {
    TextDuzenleme(mesaj: "Aspirin", baslik: "İlaç Adı")
        .padding()
        .background(Color(.systemGroupedBackground))
}
