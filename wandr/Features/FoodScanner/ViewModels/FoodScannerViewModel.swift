import Foundation

@MainActor
final class FoodScannerViewModel: ObservableObject {
    @Published var scannedBarcode: String?
    @Published var foodInfo: FoodInfo?
    @Published var aiAnalysis: String?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let groq = GroqService.shared
    private let network = NetworkManager.shared

    struct FoodInfo: Codable {
        let productName: String?
        let brands: String?
        let ingredients: String?
        let nutriments: Nutriments?

        enum CodingKeys: String, CodingKey {
            case productName = "product_name"
            case brands
            case ingredients = "ingredients_text"
            case nutriments
        }

        struct Nutriments: Codable {
            let energyKcal: Double?
            let proteins: Double?
            let carbohydrates: Double?
            let fat: Double?

            enum CodingKeys: String, CodingKey {
                case energyKcal = "energy-kcal_100g"
                case proteins = "proteins_100g"
                case carbohydrates = "carbohydrates_100g"
                case fat = "fat_100g"
            }
        }
    }

    struct OpenFoodResponse: Codable {
        let product: FoodInfo
        let status: Int
    }

    func lookupBarcode(_ barcode: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let url = URL(string: "\(Config.openFoodFactsBaseURL)/product/\(barcode).json")!
            let response: OpenFoodResponse = try await network.get(url: url)
            guard response.status == 1 else { throw NetworkError.invalidResponse }
            foodInfo = response.product

            if let info = foodInfo {
                let prompt = "Analyze this food: \(info.productName ?? "Unknown"). Ingredients: \(info.ingredients ?? "Unknown"). Give a brief health assessment for a traveler."
                aiAnalysis = try await groq.complete(prompt: prompt)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func analyzeImage(base64Image: String) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            aiAnalysis = try await groq.analyzeImage(base64Image: base64Image, prompt: "Identify this food item. Provide: name, estimated calories, main ingredients, and whether it's suitable for common dietary restrictions (vegetarian, gluten-free, etc.).")
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
