//
//  Untitled.swift
//  Networking
//
//  Created by Pujitha Kadiyala on 3/7/26.
//

struct PostResponseModel: Decodable, Identifiable {
    let userId: Int
    let id: Int
    let title: String
    let body: String
}
