import SwiftUI
#if canImport(UIKit)
import UIKit
#endif
#if canImport(PhotosUI)
import PhotosUI
#endif

struct MealView: View {
    @StateObject private var viewModel = MealViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.secondarySystemGroupedBackground).ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Date selector
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(-3...3, id: \.self) { offset in
                                let date = Calendar.current.date(byAdding: .day, value: offset, to: Date())!
                                let isSelected = Calendar.current.isDate(date, inSameDayAs: viewModel.selectedDate)
                                Button {
                                    viewModel.selectedDate = date
                                } label: {
                                    VStack(spacing: 4) {
                                        Text(dayLabel(date))
                                            .font(.system(size: 11))
                                            .foregroundColor(isSelected ? .white : .secondary)
                                        Text("\(Calendar.current.component(.day, from: date))")
                                            .font(.system(size: 18, weight: .bold))
                                            .foregroundColor(isSelected ? .white : .primary)
                                    }
                                    .frame(width: 48, height: 60)
                                    .background(isSelected ? Color.orange : Color(.systemBackground))
                                    .cornerRadius(14)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.vertical, 10)
                    
                    if viewModel.todayMeals.isEmpty {
                        emptyState
                    } else {
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 14) {
                                caloriesSummary
                                nutrientBars
                                
                                ForEach(MealType.allCases, id: \.self) { type in
                                    let meals = viewModel.mealsForType(type)
                                    if !meals.isEmpty {
                                        mealSection(type: type, meals: meals)
                                    }
                                }
                                
                                Spacer(minLength: 80)
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 4)
                        }
                    }
                }
                
                // Floating add button
                VStack {
                    Spacer()
                    Button { viewModel.showAddSheet = true } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "plus")
                                .font(.system(size: 18, weight: .bold))
                            Text("食事を記録")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 14)
                        .background(
                            Capsule()
                                .fill(LinearGradient(colors: [.orange, Color(red: 0.9, green: 0.5, blue: 0.2)], startPoint: .leading, endPoint: .trailing))
                                .shadow(color: .orange.opacity(0.4), radius: 12, y: 6)
                        )
                    }
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle("食事管理")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .sheet(isPresented: $viewModel.showAddSheet) {
                MealAddSheet(viewModel: viewModel)
            }
            .sheet(isPresented: $viewModel.showEditSheet) {
                MealEditSheet(viewModel: viewModel)
            }
        }
    }
    
    // MARK: - Components
    private var emptyState: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "fork.knife")
                .font(.system(size: 60))
                .foregroundColor(.orange.opacity(0.5))
            Text("食事を記録して\n栄養バランスを管理しましょう")
                .font(.system(size: 17))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
    }
    
    private var caloriesSummary: some View {
        HStack(spacing: 16) {
            VStack(spacing: 4) {
                Text("\(viewModel.todayCalories)")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(.orange)
                Text("kcal")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Mini ring
            ZStack {
                Circle()
                    .stroke(Color.orange.opacity(0.15), lineWidth: 8)
                    .frame(width: 60, height: 60)
                Circle()
                    .trim(from: 0, to: min(CGFloat(viewModel.todayCalories) / 2000.0, 1.0))
                    .stroke(
                        LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 60, height: 60)
                    .rotationEffect(.degrees(-90))
                Text("\(Int(min(Double(viewModel.todayCalories) / 2000.0 * 100, 100)))%")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.orange)
            }
        }
        .padding(16)
        .background(Color(.systemBackground))
        .cornerRadius(16)
    }
    
    private var nutrientBars: some View {
        HStack(spacing: 10) {
            nutrientBadge(value: viewModel.todayProtein, label: "タンパク質", unit: "g", color: .red, icon: "flame.fill")
            nutrientBadge(value: viewModel.todayCarbs, label: "炭水化物", unit: "g", color: .blue, icon: "bolt.fill")
            nutrientBadge(value: viewModel.todayFat, label: "脂質", unit: "g", color: .yellow, icon: "drop.fill")
        }
    }
    
    private func nutrientBadge(value: Int, label: String, unit: String, color: Color, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundColor(color)
            Text("\(value)\(unit)")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .cornerRadius(12)
    }
    
    private func mealSection(type: MealType, meals: [MealRecord]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: type.icon).foregroundColor(.orange)
                Text(type.displayName).font(.system(size: 15, weight: .bold))
                Text("\(meals.count)").font(.caption).foregroundColor(.secondary)
                Spacer()
            }
            .padding(.top, 8)
            
            ForEach(meals) { meal in
                MealCard(meal: meal, onEdit: { viewModel.startEdit(meal) }, onDelete: { viewModel.deleteMeal(meal) })
            }
        }
    }
    
    private func dayLabel(_ date: Date) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: "ja_JP"); f.dateFormat = "E"; return f.string(from: date)
    }
}

// MARK: - Meal Card
struct MealCard: View {
    let meal: MealRecord
    let onEdit: () -> Void
    let onDelete: () -> Void
    @State private var showMenu = false
    @State private var showFullPhoto = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Photo header
            #if canImport(UIKit)
            if let img = meal.photoImage as UIImage? {
                Image(uiImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 140)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .cornerRadius(14, corners: [.topLeft, .topRight])
                    .onTapGesture { showFullPhoto = true }
            }
            #elseif canImport(AppKit)
            if let img = meal.photoImage as NSImage? {
                Image(nsImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 140)
                    .frame(maxWidth: .infinity)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .onTapGesture { showFullPhoto = true }
            }
            #endif
            
            HStack(spacing: 12) {
                if meal.photoImage == nil {
                    Image(systemName: meal.type.icon)
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                        .background(
                            LinearGradient(colors: [.orange, Color(red: 0.95, green: 0.6, blue: 0.2)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .cornerRadius(10)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    if !meal.foods.isEmpty {
                        Text(meal.foods.joined(separator: ", "))
                            .font(.system(size: 15, weight: .semibold))
                            .lineLimit(2)
                    } else {
                        Text(meal.type.displayName)
                            .font(.system(size: 15, weight: .semibold))
                    }
                    
                    HStack(spacing: 8) {
                        if let cal = meal.calories {
                            HStack(spacing: 2) {
                                Image(systemName: "flame.fill").font(.system(size: 9)).foregroundColor(.orange)
                                Text("\(cal) kcal").font(.caption).foregroundColor(.orange).fontWeight(.medium)
                            }
                        }
                        if let p = meal.protein {
                            Text("P:\(p)g").font(.caption2).foregroundColor(.secondary)
                        }
                        if let c = meal.carbs {
                            Text("C:\(c)g").font(.caption2).foregroundColor(.secondary)
                        }
                        if let f = meal.fat {
                            Text("F:\(f)g").font(.caption2).foregroundColor(.secondary)
                        }
                    }
                }
                
                Spacer()
                
                Button { showMenu = true } label: {
                    Image(systemName: "ellipsis").font(.system(size: 16)).foregroundColor(.secondary)
                }
                .confirmationDialog("メニュー", isPresented: $showMenu) {
                    Button("編集") { onEdit() }
                    Button("削除", role: .destructive) { onDelete() }
                }
            }
            .padding(14)
        }
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(.systemBackground)))
        .fullScreenCover(isPresented: $showFullPhoto) {
            #if canImport(UIKit)
            if let img = meal.photoImage as UIImage? {
                MealPhotoViewer(image: Image(uiImage: img))
            }
            #elseif canImport(AppKit)
            if let img = meal.photoImage as NSImage? {
                MealPhotoViewer(image: Image(nsImage: img))
            }
            #endif
        }
    }
}

// MARK: - Corner Radius Helper
struct RectCorner: OptionSet {
    let rawValue: Int
    static let topLeft = RectCorner(rawValue: 1 << 0)
    static let topRight = RectCorner(rawValue: 1 << 1)
    static let bottomLeft = RectCorner(rawValue: 1 << 2)
    static let bottomRight = RectCorner(rawValue: 1 << 3)
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: RectCorner) -> some View {
        clipShape(RoundedCornerShape(radius: radius, corners: corners))
    }
}

struct RoundedCornerShape: Shape {
    var radius: CGFloat
    var corners: RectCorner

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let r = min(radius, rect.width / 2, rect.height / 2)

        if corners.contains(.topLeft) {
            path.move(to: CGPoint(x: rect.minX, y: rect.minY + r))
            path.addArc(center: CGPoint(x: rect.minX + r, y: rect.minY + r), radius: r, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        } else {
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        }

        path.addLine(to: CGPoint(x: rect.maxX - (corners.contains(.topRight) ? r : 0), y: rect.minY))
        if corners.contains(.topRight) {
            path.addArc(center: CGPoint(x: rect.maxX - r, y: rect.minY + r), radius: r, startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false)
        }

        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - (corners.contains(.bottomRight) ? r : 0)))
        if corners.contains(.bottomRight) {
            path.addArc(center: CGPoint(x: rect.maxX - r, y: rect.maxY - r), radius: r, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        }

        path.addLine(to: CGPoint(x: rect.minX + (corners.contains(.bottomLeft) ? r : 0), y: rect.maxY))
        if corners.contains(.bottomLeft) {
            path.addArc(center: CGPoint(x: rect.minX + r, y: rect.maxY - r), radius: r, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        }

        path.closeSubpath()
        return path
    }
}

// MARK: - Photo Viewer
struct MealPhotoViewer: View {
    let image: Image
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            image
                .resizable()
                .aspectRatio(contentMode: .fit)
        }
        .overlay(alignment: .topTrailing) {
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.8))
                    .padding()
            }
        }
    }
}

// MARK: - Meal Photo Picker
struct MealPhotoPicker: View {
    @Binding var photoData: Data?
    #if canImport(PhotosUI)
    @State private var selectedItem: PhotosPickerItem?
    #endif

    var body: some View {
        VStack(spacing: 10) {
            #if canImport(UIKit)
            if let data = photoData, let img = UIImage(data: data) {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 120)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .cornerRadius(12)
                    
                    Button {
                        photoData = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                    }
                    .padding(6)
                }
            }
            #elseif canImport(AppKit)
            if let data = photoData, let img = NSImage(data: data) {
                ZStack(alignment: .topTrailing) {
                    Image(nsImage: img)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(height: 120)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .cornerRadius(12)

                    Button {
                        photoData = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(.white)
                            .shadow(radius: 2)
                    }
                    .padding(6)
                }
            }
            #endif

            #if canImport(PhotosUI)
            PhotosPicker(selection: $selectedItem, matching: .images) {
                HStack {
                    Image(systemName: photoData == nil ? "camera.fill" : "arrow.triangle.2.circlepath.camera.fill")
                        .font(.system(size: 14))
                    Text(photoData == nil ? "写真を追加" : "写真を変更")
                        .font(.system(size: 14, weight: .medium))
                }
                .foregroundColor(.orange)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(10)
            }
            .onChange(of: selectedItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self) {
                        #if canImport(UIKit)
                        if let uiImage = UIImage(data: data) {
                            let compressed = uiImage.jpegData(compressionQuality: 0.5)
                            await MainActor.run { photoData = compressed }
                        }
                        #elseif canImport(AppKit)
                        if let nsImage = NSImage(data: data), let tiff = nsImage.tiffRepresentation, let rep = NSBitmapImageRep(data: tiff), let compressed = rep.representation(using: .jpeg, properties: [:]) {
                            await MainActor.run { photoData = compressed }
                        }
                        #endif
                    }
                }
            }
            #endif
        }
    }
}

// MARK: - Add Meal Sheet
struct MealAddSheet: View {
    @ObservedObject var viewModel: MealViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section("種類") {
                    Picker("食事タイプ", selection: $viewModel.newMealType) {
                        ForEach(MealType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.icon).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("写真") {
                    MealPhotoPicker(photoData: $viewModel.newPhotoData)
                }
                Section("食べたもの") {
                    TextField("例: ご飯, 味噌汁, 焼き魚", text: $viewModel.newFoods)
                }
                Section("カロリー & 栄養素") {
                    HStack {
                        Text("カロリー"); Spacer()
                        TextField("kcal", text: $viewModel.newCalories).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 80)
                    }
                    HStack {
                        Text("タンパク質"); Spacer()
                        TextField("g", text: $viewModel.newProtein).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 80)
                    }
                    HStack {
                        Text("炭水化物"); Spacer()
                        TextField("g", text: $viewModel.newCarbs).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 80)
                    }
                    HStack {
                        Text("脂質"); Spacer()
                        TextField("g", text: $viewModel.newFat).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 80)
                    }
                }
                Section("メモ") {
                    TextField("メモ（任意）", text: $viewModel.newNotes)
                }
            }
            .navigationTitle("食事を記録")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { viewModel.resetAddForm(); viewModel.showAddSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("追加") { viewModel.addMeal() }
                        .fontWeight(.bold)
                        .disabled(viewModel.newFoods.isEmpty)
                }
            }
        }
    }
}

// MARK: - Edit Meal Sheet
struct MealEditSheet: View {
    @ObservedObject var viewModel: MealViewModel
    
    var body: some View {
        NavigationStack {
            Form {
                Section("種類") {
                    Picker("食事タイプ", selection: $viewModel.editMealType) {
                        ForEach(MealType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.icon).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                Section("写真") {
                    MealPhotoPicker(photoData: $viewModel.editPhotoData)
                }
                Section("食べたもの") {
                    TextField("例: ご飯, 味噌汁, 焼き魚", text: $viewModel.editFoods)
                }
                Section("カロリー & 栄養素") {
                    HStack {
                        Text("カロリー"); Spacer()
                        TextField("kcal", text: $viewModel.editCalories).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 80)
                    }
                    HStack {
                        Text("タンパク質"); Spacer()
                        TextField("g", text: $viewModel.editProtein).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 80)
                    }
                    HStack {
                        Text("炭水化物"); Spacer()
                        TextField("g", text: $viewModel.editCarbs).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 80)
                    }
                    HStack {
                        Text("脂質"); Spacer()
                        TextField("g", text: $viewModel.editFat).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 80)
                    }
                }
                Section("メモ") {
                    TextField("メモ（任意）", text: $viewModel.editNotes)
                }
            }
            .navigationTitle("食事を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") { viewModel.editingMeal = nil; viewModel.showEditSheet = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") { viewModel.saveEdit() }
                        .fontWeight(.bold)
                        .disabled(viewModel.editFoods.isEmpty)
                }
            }
        }
    }
}
