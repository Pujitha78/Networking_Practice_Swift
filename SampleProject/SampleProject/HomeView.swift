import Foundation
import SwiftUI
import Combine
//MARK: API end points
struct APIEndPoint {
    static let postsAPI = "https://jsonplaceholder.typicode.com/posts"
}

//MARK: API errors
enum APIError: Error {
    case invalidURL
    case invalidResponse
    case decodingError
}

//MARK: Model
struct PostModel: Decodable, Identifiable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
}

//MARK: Networking layer
class HTTPUtility {
    static let shared = HTTPUtility()
    private init() { }
    
    func request<T: Decodable>(urlRequest: URLRequest) async throws -> T {
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        guard let httpResponse = response as? HTTPURLResponse,
              200...300 ~= httpResponse.statusCode else {
            throw APIError.invalidResponse
        }
        do {
            let decodedData = try JSONDecoder().decode(T.self, from: data)
            return decodedData
        } catch {
            throw APIError.decodingError
        }
    }
}

//MARK: API service
class PostService {
    func fetchPosts() async throws -> [PostModel] {
        guard let url = URL(string: APIEndPoint.postsAPI) else { throw APIError.invalidURL }
        let urlRequest = URLRequest(url: url)
        return try await HTTPUtility.shared.request(urlRequest: urlRequest)
    }
}

//MARK: ViewModel
class HomeViewModel: ObservableObject {
   @Published var posts: [PostModel] = []
    private let service = PostService()
    
    func callPostAPI() async{
        do {
            posts = try await service.fetchPosts()
            
        } catch {
            print("Error: ", error)
        }
    }
}

//MARK: View
struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    var body: some View {
        NavigationView {
            List(viewModel.posts) { post in
                VStack {
                    Text(post.title)
                    Text(post.body)
                }
            }
            .navigationTitle("Posts")
        }
        .task {
            await viewModel.callPostAPI()
        }
        
    }
}

#Preview {
    HomeView()
}
