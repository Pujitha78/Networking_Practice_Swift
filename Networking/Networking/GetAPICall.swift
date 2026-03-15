import SwiftUI
import Combine

// MARK: - Model

struct Post: Codable {
    let userId: Int
    let id: Int?
    let title: String
    let body: String
}

// MARK: - Endpoint

struct Endpoint {
    let baseURL = "https://jsonplaceholder.typicode.com/posts"
}

// MARK: - HTTPUtility (Generic Networking)

class Networking {
    static let shared = Networking()
    private init() {}
    
    func getAPIData<T: Decodable>(url: URL, resultType: T.Type) async throws -> T {
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200...299 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    
    func postAPIData<T: Decodable, U: Encodable>(
        url: URL,
        requestBody: U,
        resultType: T.Type
    ) async throws -> T {
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              200...299 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode(T.self, from: data)
    }
}

// MARK: - Service Layer

class PostServices {
    let endpoint = Endpoint()
    
    func getPost(id: Int) async throws -> Post {
        let urlString = "\(endpoint.baseURL)/\(id)"
        guard let url = URL(string: urlString) else {
            throw URLError(.badURL)
        }
        return try await Networking.shared.getAPIData(
            url: url,
            resultType: Post.self
        )
    }
    
    func createPost(userId: Int, title: String, body: String) async throws -> Post {
        
        guard let url = URL(string: endpoint.baseURL) else {
            throw URLError(.badURL)
        }
        
        let newPost = Post(userId: userId, id: nil, title: title, body: body)
        
        return try await Networking.shared.postAPIData(
            url: url,
            requestBody: newPost,
            resultType: Post.self
        )
    }
}

// MARK: - ViewModel

@MainActor
class PostsViewModel: ObservableObject {
    
    @Published var postTitle: String = ""
    
    private let service = PostServices()
    
    
    func fetchPost() {
        
        Task {
            do {
                
                let post = try await service.getPost(id: 1)
                postTitle = post.title
                
            } catch {
                print(error)
            }
        }
    }
    
    
    func createPost() {
        
        Task {
            do {
                
                let response = try await service.createPost(
                    userId: 1,
                    title: "iOS Networking",
                    body: "Learning Async Await"
                )
                
                postTitle = "Created: \(response.title)"
                
            } catch {
                print(error)
            }
        }
    }
}

// MARK: - UI

struct GetAPICall: View {
    
    @StateObject var vm = PostsViewModel()
    
    var body: some View {
        
        VStack(spacing: 20) {
            
            Text(vm.postTitle)
                .font(.title)
                .padding()
            
            
            Button("GET Post") {
                vm.fetchPost()
            }
            
            
            Button("POST Create Post") {
                vm.createPost()
            }
            
        }
        .padding()
    }
}

// MARK: - Preview
#Preview {
    GetAPICall()
}
