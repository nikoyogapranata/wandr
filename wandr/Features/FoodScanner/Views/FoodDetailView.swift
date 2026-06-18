import SwiftUI

struct FoodDetailView: View {
    let foodInfo: FoodScannerViewModel.FoodInfo
    let aiAnalysis: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let name = foodInfo.productName {
                        Text(name).font(.title2.bold())
                    }
                    if let brands = foodInfo.brands {
                        Text(brands).font(.subheadline).foregroundColor(.secondary)
                    }

                    if let n = foodInfo.nutriments {
                        Text("Nutrition (per 100g)").font(.headline)
                        Grid(alignment: .leading, horizontalSpacing: 20, verticalSpacing: 8) {
                            NutritionRow(label: "Calories", value: n.energyKcal, unit: "kcal")
                            NutritionRow(label: "Protein", value: n.proteins, unit: "g")
                            NutritionRow(label: "Carbs", value: n.carbohydrates, unit: "g")
                            NutritionRow(label: "Fat", value: n.fat, unit: "g")
                        }
                        .padding()
                        .background(Color.wandrSurface)
                        .cornerRadius(12)
                    }

                    if let analysis = aiAnalysis {
                        Text("AI Analysis").font(.headline)
                        Text(analysis).font(.body)
                    }

                    if let ingredients = foodInfo.ingredients {
                        Text("Ingredients").font(.headline)
                        Text(ingredients).font(.caption).foregroundColor(.secondary)
                    }
                }
                .padding()
            }
            .navigationTitle("Food Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct NutritionRow: View {
    let label: String
    let value: Double?
    let unit: String

    var body: some View {
        GridRow {
            Text(label).foregroundColor(.secondary)
            Text(value.map { String(format: "%.1f \(unit)", $0) } ?? "—")
                .fontWeight(.medium)
        }
    }
}
