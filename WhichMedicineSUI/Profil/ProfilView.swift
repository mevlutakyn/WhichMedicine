import SwiftUI

struct ProfilView: View {
    @StateObject private var viewModel = ProfileViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground).edgesIgnoringSafeArea(.all)
                
                VStack(spacing: 0) {
                    // MARK: - ÜST BİLGİ KARTI
                    VStack(spacing: 4) {
                        Image(systemName: "person.crop.circle.badge.checkmark")
                            .font(.system(size: 40))
                            .foregroundColor(.blue)
                        
                        Text(viewModel.userEmail.isEmpty ? "Giriş Yapılmadı" : viewModel.userEmail)
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.primary)
                        
                        Text("Kayıtlı İlaçların")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(Color.white)
                    .cornerRadius(12)
                    .shadow(color: .black.opacity(0.02), radius: 3)
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    // MARK: - İLAÇLAR LİSTESİ
                    if viewModel.isLoading {
                        Spacer(); ProgressView(); Spacer()
                    } else if viewModel.savedMedicines.isEmpty {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "pills.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.gray.opacity(0.3))
                            Text("Henüz ilaç yok.").font(.system(size: 12)).foregroundColor(.gray)
                        }
                        Spacer()
                    } else {
                        // SİLME ÖZELLİĞİ İÇİN LIST YAPISINA GEÇİLDİ
                        List {
                            ForEach(viewModel.savedMedicines) { ilac in
                                NavigationLink(destination: IlacDetayView(ilac: ilac, kaynak:.kisisel)) {
                                    HStack(spacing: 12) {
                                        if let img = ilac.image {
                                            Image(uiImage: img)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 45, height: 45)
                                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                        } else {
                                            ZStack {
                                                Color.blue.opacity(0.05)
                                                Image(systemName: "pills.fill").font(.system(size: 16)).foregroundColor(.blue.opacity(0.3))
                                            }
                                            .frame(width: 45, height: 45).cornerRadius(8)
                                        }
                                        
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(ilac.isim.uppercased()).font(.system(size: 13, weight: .bold)).foregroundColor(.blue)
                                            Text(ilac.amac).font(.system(size: 11)).foregroundColor(.secondary).lineLimit(1)
                                        }
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                            .onDelete(perform: viewModel.ilaciSil) // 👈 SOLA KAYDIRINCA SİLME TETİKLENİR
                        }
                        .listStyle(InsetGroupedListStyle()) // iOS standart liste tasarımı
                        .scrollContentBackground(.hidden) // Arka plan rengini korumak için
                    }
                }
            }
            .navigationTitle("Profilim")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { viewModel.loadProfileData() }
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { viewModel.cikisYap() }) {
                        HStack(spacing: 4) {
                            Text("Çıkış").font(.system(size: 14, weight: .semibold))
                            Image(systemName: "rectangle.portrait.and.arrow.right").font(.system(size: 14))
                        }.foregroundColor(.red)
                    }
                }
              
               
            }
        }
    }
}
