/// MokeTube Service Engine
///
/// An architectural demonstration of a decentralized YouTube client for tvOS.
/// This engine leverages the Invidious API to provide a privacy-centric,
/// ad-free experience while maintaining high-performance networking standards.
///
/// Note: Due to the nature of decentralized instances and Google's signature
/// changes, stream availability may vary.

import Foundation

// MARK: - Video Model
/// Represents a polymorphic video object from the Invidious API.
/// Designed to handle inconsistent JSON payloads from various instances.
struct YouTubeVideo: Identifiable, Codable {
    let type: String
    let title: String?
    let videoId: String? // Optional to prevent parsing crashes on non-video items
    let author: String?
    
    /// Unique identifier for SwiftUI List/Grid reconciliation.
    var id: String { videoId ?? UUID().uuidString }
    
    enum CodingKeys: String, CodingKey {
        case type, title, videoId, author
    }
    
    /// Computed high-quality thumbnail URL using YouTube's direct image CDN.
    var thumbnailUrl: String {
        guard let id = videoId else { return "" }
        return "https://img.youtube.com/vi/\(id)/hqdefault.jpg"
    }
}

// MARK: - Service Engine
/// The core business logic handler for fetching and searching media content.
final class YouTubeService: ObservableObject {
    
    // MARK: - Published Properties
    @Published var recommendedVideos: [YouTubeVideo] = []
    @Published var currentStreamUrl: URL?
    @Published var isLoading: Bool = false
    
    // MARK: - Configuration
    /// The primary instance used for API requests.
    /// Replace with a robust instance for production-like demos.
    private let apiBaseUrl = "https://iv.melmac.space/api/v1"

    // MARK: - API Methods
    
    /// Fetches trending videos to populate the main dashboard.
    func fetchRecommendations() {
        guard let url = URL(string: "\(apiBaseUrl)/trending") else { return }
        executeRequest(url: url) { (decodedVideos: [YouTubeVideo]) in
            // Filter to ensure only video objects are displayed in the UI
            self.recommendedVideos = Array(decodedVideos.filter { $0.type == "video" }.prefix(12))
        }
    }
    
    /// Searches for videos based on user input.
    /// - Parameter query: The raw search string from the user.
    func searchVideos(query: String) {
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "\(apiBaseUrl)/search?q=\(encodedQuery)") else { return }
        
        executeRequest(url: url) { (decodedItems: [YouTubeVideo]) in
            self.recommendedVideos = decodedItems.filter { $0.type == "video" && $0.videoId != nil }
        }
    }
    
    /// Resolves the raw media stream URL for a specific video ID.
    /// This method extracts the direct .mp4 or .m3u8 link from the format streams.
    /// - Parameter videoId: The YouTube video identifier.
    func fetchStream(videoId: String) {
        guard let url = URL(string: "\(apiBaseUrl)/videos/\(videoId)") else { return }
        
        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data, error == nil else { return }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let streams = json["formatStreams"] as? [[String: Any]],
                   let bestStream = streams.first,
                   let urlString = bestStream["url"] as? String,
                   let streamUrl = URL(string: urlString) {
                    
                    DispatchQueue.main.async {
                        self.currentStreamUrl = streamUrl
                        print("MokeTube Engine: Stream resolved for \(videoId)")
                    }
                }
            } catch {
                print("MokeTube Engine: Stream resolution failed: \(error)")
            }
        }.resume()
    }

    // MARK: - Private Helpers
    
    /// Generic network request wrapper to handle boilerplate URLSession tasks.
    private func executeRequest<T: Decodable>(url: URL, completion: @escaping (T) -> Void) {
        DispatchQueue.main.async { self.isLoading = true }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        URLSession.shared.dataTask(with: request) { data, _, error in
            DispatchQueue.main.async { self.isLoading = false }
            
            guard let data = data, error == nil else {
                print("MokeTube Engine: Connection failed: \(error?.localizedDescription ?? "Unknown error")")
                return
            }
            
            do {
                let decodedData = try JSONDecoder().decode(T.self, from: data)
                DispatchQueue.main.async {
                    completion(decodedData)
                }
            } catch {
                print("MokeTube Engine: Decoding error: \(error)")
            }
        }.resume()
    }
}
