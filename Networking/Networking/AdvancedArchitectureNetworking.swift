import SwiftUI
import Combine
import Foundation

// MARK: - API Endpoints
struct APIEndpoints {
    
    static let baseURL = "https://jsonplaceholder.typicode.com"
    
    static var posts: String {
        return "\(baseURL)/posts"
    }
}


// MARK: - API Error
//enum APIError: Error {
//    case invalidURL
//    case invalidResponse
//    case decodingError
//}


// MARK: - Model
//struct PostResponseModel: Codable, Identifiable {
//    let id: Int
//    let title: String
//    let body: String
//}


// MARK: - Network Layer
protocol NetworkServiceProtocol {
    func request<T: Decodable>(urlRequest: URLRequest) async throws -> T
}


class NetworkManager: NetworkServiceProtocol {
    func request<T: Decodable>(urlRequest: URLRequest) async throws -> T {
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200...299 ~= httpResponse.statusCode else {
            throw APIError.invalidResponse
        }
        
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingError
        }
    }
}


// MARK: - Repository Protocol
protocol PostRepositoryProtocol {
    func fetchPosts() async throws -> [PostResponseModel]
}


// MARK: - Repository Implementation
class PostRepository: PostRepositoryProtocol {
    private let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol = NetworkManager()) {
        self.networkService = networkService
    }
    
    func fetchPosts() async throws -> [PostResponseModel] {
        guard let url = URL(string: APIEndpoints.posts) else {
            throw APIError.invalidURL
        }
        let request = URLRequest(url: url)
        let posts: [PostResponseModel] = try await networkService.request(urlRequest: request)
        return posts
    }
}


// MARK: - ViewModel
@MainActor
class ViewModel: ObservableObject {
    
    @Published var posts: [PostResponseModel] = []
    
    private let repository: PostRepositoryProtocol
    
    init(repository: PostRepositoryProtocol = PostRepository()) {
        self.repository = repository
    }
    
    func loadPosts() async {
        do {
            posts = try await repository.fetchPosts()
        } catch {
            print("Error:", error)
        }
    }
}


// MARK: - View
struct AdvancedArchitectureNetworking: View {
    
    @StateObject private var viewModel = ViewModel()
    
    var body: some View {
        
        NavigationView {
            List(viewModel.posts) { post in
                Text(post.title)
            }
            .navigationTitle("Posts")
        }
        .task {
            await viewModel.loadPosts()
        }
    }
}

#Preview {
    AdvancedArchitectureNetworking()
}
