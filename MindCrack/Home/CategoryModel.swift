//
//  CategoryModel.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 1/8/2026.
//

struct CategoryResponse: Codable {
    let categories: [Category]
}

// Category model matching JSON keys
struct Category: Codable, Identifiable,Hashable {
    let id: Int
    let categoryName: String
    let categoryIcon: String
    let categoryColor1: String
    let categoryColor2: String
}
