import SwiftUI
import PhotosUI

// MARK: - Photo Picker Component
struct TodoPhotoPicker: View {
    @Binding var selectedImageData: Data?
    @State private var selectedItem: PhotosPickerItem?
    @State private var showPhotoOptions = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("写真")
                    .font(.system(size: 16, weight: .semibold))
                
                Spacer()
                
                if selectedImageData != nil {
                    Button {
                        selectedImageData = nil
                    } label: {
                        Text("削除")
                            .font(.system(size: 14))
                            .foregroundColor(.red)
                    }
                }
            }
            
            if let imageData = selectedImageData,
               let uiImage = UIImage(data: imageData) {
                // Show selected photo
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(.systemGray4), lineWidth: 1)
                    )
            } else {
                // Photo picker button
                PhotosPicker(selection: $selectedItem,
                           matching: .images,
                           photoLibrary: .shared()) {
                    HStack {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(size: 24))
                        Text("写真を追加")
                            .font(.system(size: 15))
                    }
                    .foregroundColor(.turquoise)
                    .frame(maxWidth: .infinity)
                    .frame(height: 100)
                    .background(Color.turquoise.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.turquoise.opacity(0.3), style: StrokeStyle(lineWidth: 2, dash: [8]))
                    )
                }
            }
        }
        .onChange(of: selectedItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    // Compress image to reasonable size
                    if let uiImage = UIImage(data: data),
                       let compressedData = compressImage(uiImage) {
                        selectedImageData = compressedData
                    } else {
                        selectedImageData = data
                    }
                }
            }
        }
    }
    
    private func compressImage(_ image: UIImage, maxSize: CGFloat = 1024, quality: CGFloat = 0.7) -> Data? {
        let size = image.size
        let ratio = size.width / size.height
        
        var newSize: CGSize
        if size.width > size.height {
            newSize = CGSize(width: min(size.width, maxSize), height: min(size.width, maxSize) / ratio)
        } else {
            newSize = CGSize(width: min(size.height, maxSize) * ratio, height: min(size.height, maxSize))
        }
        
        let renderer = UIGraphicsImageRenderer(size: newSize)
        let resizedImage = renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
        
        return resizedImage.jpegData(compressionQuality: quality)
    }
}

// MARK: - Photo Thumbnail View
struct TodoPhotoThumbnail: View {
    let imageData: Data?
    let maxHeight: CGFloat
    let onTap: () -> Void
    
    var body: some View {
        if let data = imageData,
           let uiImage = UIImage(data: data) {
            Button(action: onTap) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(height: maxHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Full Screen Photo Viewer
struct PhotoViewer: View {
    let imageData: Data
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                if let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .pinchToZoom()
                }
            }
            .navigationTitle("写真")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("閉じる") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
}

// MARK: - Pinch to Zoom Modifier
struct PinchToZoom: ViewModifier {
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(scale)
            .gesture(
                MagnificationGesture()
                    .onChanged { value in
                        scale = lastScale * value
                    }
                    .onEnded { _ in
                        withAnimation {
                            if scale < 1.0 {
                                scale = 1.0
                            }
                            lastScale = scale
                        }
                    }
            )
    }
}

extension View {
    func pinchToZoom() -> some View {
        modifier(PinchToZoom())
    }
}
