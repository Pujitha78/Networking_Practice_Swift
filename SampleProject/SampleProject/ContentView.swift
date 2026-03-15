//
//  ContentView.swift
//  SampleProject
//
//  Created by Pujitha Kadiyala on 3/5/26.
//

import SwiftUI
import Foundation
import Combine

struct QAResponse: Codable {
    let q: String
    let a: String
    let h: String
}

class APIViewModel: ObservableObject {
    @Published var qaData: QAResponse = QAResponse(q: "", a: "", h: "")
    static var shared: APIViewModel = APIViewModel()
    init() {
        
    }
    func apiCall() {
        guard let url = URL(string: "https://zenquotes.io/api/random") else { return }
        let task = URLSession.shared.dataTask(with: url) { (data, response, error) in
            guard let data = data else { return }
            do {
                let modelData = try JSONDecoder().decode([QAResponse].self, from: data)
                if let data = modelData.first {
                    Task {
                        @MainActor in
                        self.qaData = data
                        while true {
                               await APIViewModel.shared.apiCall()
                               
                               try await Task.sleep(nanoseconds: 3_000_000_000)
                           }
                    }
                    print(data)
                }
            } catch {
                print("error")
            }
        }
        task.resume()
    }
}

struct ContentView: View {
    @StateObject private var viewModel = APIViewModel()
    var body: some View {
        VStack {
            Button {
//                viewModel.apiCall()
            } label: {
                Text("Click me")
            }
            .onAppear(perform: {
                viewModel.apiCall()
            })
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
