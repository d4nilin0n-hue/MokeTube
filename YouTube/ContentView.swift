import SwiftUI
import AVKit

// MARK: - App Architecture
struct ContentView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)
            
            SearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }
                .tag(1)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(2)
        }
        .accentColor(.white)
    }
}

// MARK: - Home View
struct HomeView: View {
    @StateObject private var ytService = YouTubeService()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 60) {
                // Featured Section
                VStack(alignment: .leading, spacing: 25) {
                    Text("Recommended")
                        .font(.headline)
                        .padding(.leading, 90)
                    
                    if ytService.isLoading && ytService.recommendedVideos.isEmpty {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                            .padding(100)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 50) {
                                ForEach(ytService.recommendedVideos) { video in
                                    VideoThumbnail(video: video)
                                }
                            }
                            .padding(.horizontal, 90)
                        }
                    }
                }
            }
            .padding(.vertical, 60)
        }
        .onAppear {
            ytService.fetchRecommendations()
        }
    }
}

// MARK: - VideoRow
struct VideoRow: View {
    let title: String
    let videos: [YouTubeVideo]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 25) {
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
                .padding(.leading, 90)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 50) {
                    ForEach(videos) { video in
                        VideoThumbnail(video: video)
                    }
                }
                .padding(.horizontal, 90)
            }
        }
    }
}

// MARK: - VideoThumbnail
struct VideoThumbnail: View {
    let video: YouTubeVideo
    @State private var showPlayer = false
    
    var body: some View {
        Button(action: { showPlayer = true }) {
            VStack(alignment: .leading, spacing: 15) {
                AsyncImage(url: URL(string: video.thumbnailUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12).fill(Color(white: 0.15))
                        ProgressView()
                    }
                }
                .frame(width: 440, height: 248)
                .clipped()
                .cornerRadius(12)
                
                VStack(alignment: .leading, spacing: 8) {
                    // Safe Unwrapping for Title
                    Text(video.title ?? "Unknown Video")
                        .font(.headline)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(height: 70, alignment: .top)
                    
                    if let author = video.author {
                        Text(author)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .frame(width: 440)
            }
        }
        .buttonStyle(.card)
        .fullScreenCover(isPresented: $showPlayer) {
            if let id = video.videoId {
                PlayerView(videoId: id)
            }
        }
    }
}

// MARK: - Player View
struct PlayerView: View {
    let videoId: String
    @StateObject private var ytService = YouTubeService()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if let url = ytService.currentStreamUrl {
                VideoPlayer(player: AVPlayer(url: url))
                    .onAppear {
                        let player = AVPlayer(url: url)
                        player.play()
                    }
                    .ignoresSafeArea()
            } else {
                VStack(spacing: 30) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(2)
                    Text("Establishing Secure Connection...")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            // Exit Hint for tvOS Users
            VStack {
                HStack {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark")
                            .foregroundColor(.white.opacity(0.3))
                    }
                    .buttonStyle(.plain)
                    .padding(40)
                    Spacer()
                }
                Spacer()
            }
        }
        .onAppear {
            ytService.fetchStream(videoId: videoId)
        }
        .onDisappear {
            ytService.currentStreamUrl = nil
        }
    }
}

// MARK: - Search View
struct SearchView: View {
    @StateObject private var ytService = YouTubeService()
    @State private var query = ""
    
    var body: some View {
        VStack {
            TextField("Search MokeTube", text: $query, onCommit: {
                if !query.isEmpty {
                    ytService.searchVideos(query: query)
                }
            })
            .textFieldStyle(.plain)
            .font(.title2)
            .padding(40)
            .background(Color.white.opacity(0.1))
            .cornerRadius(20)
            .padding(.horizontal, 90)
            .padding(.top, 60)

            if ytService.isLoading {
                Spacer()
                ProgressView()
                Spacer()
            } else if ytService.recommendedVideos.isEmpty {
                Spacer()
                VStack(spacing: 30) {
                    Text("Discover your next favourite video")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                Spacer()
            } else {
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.adaptive(minimum: 450), spacing: 50)
                    ], spacing: 60) {
                        ForEach(ytService.recommendedVideos) { video in
                            VideoThumbnail(video: video)
                        }
                    }
                    .padding(90)
                }
            }
        }
    }
}

// MARK: - Settings View
struct SettingsView: View {
    var body: some View {
        Form {
            Section(header: Text("Development Information")) {
                HStack {
                    Text("Build Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                HStack {
                    Text("Architecture")
                    Spacer()
                    Text("Apple TV Silicon")
                        .foregroundColor(.secondary)
                }
            }
            
            Section(header: Text("Credits")) {
                Text("Lead Developer: Daniel Limón")
                Text("GitHub: d4nilin0n-hue")
            }
        }
    }
}
