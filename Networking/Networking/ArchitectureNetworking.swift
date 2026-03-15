import Foundation
import SwiftUI
import Combine
//In production I would separate these into folders like Models, Networking, Services, ViewModels, and Views. For simplicity here I’m keeping them in one file but logically separating them using MARK comments.
/*
Project
│
├── Models
│   └── PostResponseModel.swift
│
├── Networking
│   └── HTTPUtility.swift
│
├── Services
│   └── PostService.swift
│
├── ViewModels
│   └── PostListViewModel.swift
│
└── Views
    └── PostListView.swift
 */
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
class PostListViewModel: ObservableObject {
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
struct ArchitectureNetworking: View {
    @StateObject private var viewModel = PostListViewModel()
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
    ArchitectureNetworking()
}

/**
 //using result type
 import SwiftUI

 // MARK: - Model
 struct PostResponseModel: Codable, Identifiable {
     let id: Int
     let title: String
     let body: String
 }


 // MARK: - API Error
 enum APIError: Error {
     case invalidURL
     case requestFailed
     case decodingFailed
 }


 // MARK: - Networking Layer (Generic HTTP Utility)
 class HTTPUtility {
     
     static let shared = HTTPUtility()
     
     private init() {}
     
     func request<T: Decodable>(
         urlRequest: URLRequest,
         completion: @escaping (Result<T, Error>) -> Void
     ) {
         
         URLSession.shared.dataTask(with: urlRequest) { data, response, error in
             
             // Network error
             if let error = error {
                 completion(.failure(error))
                 return
             }
             
             guard let data = data else {
                 completion(.failure(APIError.requestFailed))
                 return
             }
             
             do {
                 let decodedData = try JSONDecoder().decode(T.self, from: data)
                 completion(.success(decodedData))
             } catch {
                 completion(.failure(APIError.decodingFailed))
             }
             
         }.resume()
     }
 }


 // MARK: - Service Layer
 class PostService {
     
     func fetchPosts(completion: @escaping (Result<[PostResponseModel], Error>) -> Void) {
         
         guard let url = URL(string: "https://jsonplaceholder.typicode.com/posts") else {
             completion(.failure(APIError.invalidURL))
             return
         }
         
         let request = URLRequest(url: url)
         
         HTTPUtility.shared.request(urlRequest: request, completion: completion)
     }
 }


 // MARK: - ViewModel
 class PostViewModel: ObservableObject {
     
     @Published var posts: [PostResponseModel] = []
     
     private let service = PostService()
     
     func loadPosts() {
         
         service.fetchPosts { result in
             
             DispatchQueue.main.async {
                 
                 switch result {
                     
                 case .success(let posts):
                     self.posts = posts
                     
                 case .failure(let error):
                     print("Error:", error)
                     
                 }
             }
         }
     }
 }


 // MARK: - View
 struct PostListView: View {
     
     @StateObject private var viewModel = PostViewModel()
     
     var body: some View {
         
         NavigationView {
             
             List(viewModel.posts) { post in
                 Text(post.title)
             }
             .navigationTitle("Posts")
         }
         .onAppear {
             viewModel.loadPosts()
         }
     }
 }
 */
