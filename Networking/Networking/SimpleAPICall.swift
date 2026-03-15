import Combine
import SwiftUI

class SimpleAPIViewModel: ObservableObject {
    @Published var postModel: [PostResponseModel] = []
    
//    func apiCall() {
//        guard let url = URL(string: EndPointURL.postURL) else { return }
//        let urlRequest = URLRequest(url: url)
//        URLSession.shared.dataTask(with: urlRequest) { data, response, error in
//            if let data = data {
//                let decoder = JSONDecoder()
//                do {
//                    let posts = try decoder.decode([PostResponseModel].self, from: data)
//                    Task { @MainActor in
//                        self.postModel = posts
//                        print("success")
//                    }
//                } catch {
//                    print(error)
//                }
//            }
//        }.resume()
//    }
    
    //Using escaping closures:
    func apiCall() {
        guard let url = URL(string: EndPointURL.postURL) else { return }
        let urlRequest = URLRequest(url: url)
        callEscapingClosure(url: urlRequest) { data in
            if !data.isEmpty {
                Task { @MainActor in
                    self.postModel = data
                    print("success")
                }
            } else {
                print("error")
            }
            
        }
    }
    
    func callEscapingClosure(url: URLRequest, completion: @escaping ([PostResponseModel]) -> Void) {
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data else {
                completion([])
                return
            }
            do {
                let posts = try JSONDecoder().decode([PostResponseModel].self, from: data)
                completion(posts)
            } catch {
                completion([])
            }
        }.resume()
    }
}

    struct SimpleAPICall:  View {
        @StateObject private var viewModel = SimpleAPIViewModel()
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
                    viewModel.apiCall()
                }
        }
    }


#Preview {
    SimpleAPICall()
}
