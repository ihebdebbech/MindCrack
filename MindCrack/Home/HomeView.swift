//
//  HomeView.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 1/8/2026.
//

import SwiftUI

// MARK: - Main Screen View
struct HomeView: View {
    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    @State  var puzzleManager = PuzzleManager.shared

    var body: some View {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // MARK: Top Navigation Bar
                    HStack {
                        HStack(spacing: 8) {
                            Image( "Logo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 48, height: 48)
                                .foregroundColor(.white)
                                .padding(4)
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(8)
                        }
                        
                        Spacer()
                        
                        // Streak Badge
                        StreakBadge()
                    }
                    .padding(.horizontal)
                    
                    
                 LevelHeaderView()
                        .padding(.horizontal)
                    
                    // MARK: Current Story Section
                    NextQuestionSection()
                    
                    // MARK: Daily Challenge Card
                    DailyChallengeCard()
                    // MARK: Categories Section
                    VStack(alignment: .leading, spacing: 16) {
                        Text("categories.section.title")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                        
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(puzzleManager.categories) { category in
                                NavigationLink(value: category) {
                                    CategoryCard(
                                        title: category.categoryName,
                                        subtitle: "\(puzzleManager.categorySolvedQuestionsCount(for: category)) solved", // formatted string
                                        level: "LVL 0",       // Hardcoded or bound to dynamic user stats
                                        iconName: "magnifyingglass",
                                        bgIconName: category.categoryIcon,
                                        gradient: category.gradient
                                    )
                                   
                                }
                            }
                        }
                        
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical,60)
                
            }.background {
               Color("DarkBg")
                DotsView()
            }
            .navigationDestination(for: Category.self) { category in
                CategoryQuestionsListView(category: category)
                    }
          
            
        .ignoresSafeArea()
    }
  
  
}


extension Category {
    var gradient: Gradient {
        Gradient(colors: [
            Color( categoryColor1),
            Color(categoryColor2)
        ])
    }
}
#Preview {
    NavigationStack {
        HomeView()
    }
}
