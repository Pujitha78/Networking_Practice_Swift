import SwiftUI
import Combine



class PostViewModel: ObservableObject {
    @Published var postModel: [PostResponseModel] = []
    
    //Async/await api call
//    func apiCall() async{
//        guard let url = URL(string: EndPointURL.postURL) else { return }
//        do {
//            let (data,_) = try await URLSession.shared.data(from: url)
//            let posts = try JSONDecoder().decode([PostResponseModel].self, from: data)
//            Task { @MainActor in
//                self.postModel = posts
//            }
//        } catch {
//            print("error")
//        }
//    }

    //Using closure async/await and using result<>:
    func apiCall() {
        guard let url = URL(string: EndPointURL.postURL) else { return }
        let urlRequest = URLRequest(url: url)
        callEscapingClosure(url: urlRequest) { result in
            switch result {
              case .success(let posts):
                Task { @MainActor in
                    self.postModel = posts
                }
                print("success")
            case .failure(let error):
                print(error)
            }
        }
    }

    func callEscapingClosure(url: URLRequest, completion: @escaping (Result<[PostResponseModel], Error>) -> Void) {
        URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            guard let data = data else {
                return
            }
            do {
                let posts = try JSONDecoder().decode([PostResponseModel].self, from: data)
                completion(.success(posts))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    //using: withCheckedThrowingContinuation:
//    func callAsyncFunction(url: URLRequest) async throws -> [PostResponseModel] {
//        return try await withCheckedThrowingContinuation { continuation in
//            callEscapingClosure(url: url) { result in
//                switch result {
//                case .success(let posts):
//                    continuation.resume(returning: posts)
//                    
//                case .failure(let error):
//                    continuation.resume(throwing: error)
//                }
//            }
//        }
//    }
    
//    func apiCall() async {
//        guard let url = URL(string: EndPointURL.postURL) else { return }
//        let urlRequest = URLRequest(url: url)
//        do {
//            let posts = try await callAsyncFunction(url: urlRequest)
//            postModel = posts
//        } catch {
//            print(error)
//        }
//    }
}

struct AsyncAwaitAPICall:  View {
    @StateObject private var viewModel = PostViewModel()
    var body: some View {
            List(viewModel.postModel, id: \.id) { post in
                VStack(alignment: .leading) {
                    Text(post.title)
                        .font(.headline)
                    Text(post.body)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .task {
                await viewModel.apiCall()
            }
    }
}

#Preview {
    AsyncAwaitAPICall()
}
