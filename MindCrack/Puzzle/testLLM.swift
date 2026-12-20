////
////  testLLM.swift
////  MindCrack
////
////  Created by IHEB DEBBECH on 21/8/2026.
////
//
//import SwiftUI
//
//struct LLMTestView: View {
//    @State private var manager = LLMManager()
//
//    var body: some View {
//        VStack(spacing: 20) {
//            Text("MindCrack LLM Test")
//                .font(.title2.bold())
//
////            if manager.isLoading {
////                ProgressView()
////                    .controlSize(.large)
////            }
//
//            ScrollView {
//             
//                    Text(manager.generatedText.isEmpty ? "Tap 'Run Test' to start" : manager.generatedText)
//                        .font(.body)
//                        .padding()
//                
//            }
//            .frame(maxWidth: .infinity, maxHeight: 300)
//            .background(Color(.secondarySystemBackground))
//            .cornerRadius(12)
//
//            Button(action: {
//                Task {
//                    await manager.generateStory()
//                }
//            }) {
//                Text("Run Test")
//                    .bold()
//                    .frame(maxWidth: .infinity)
//                    .padding()
////                    .background(manager.isLoading ? Color.gray : Color.blue)
//                    .foregroundStyle(.white)
//                    .cornerRadius(10)
//            }
////            .disabled(manager.isLoading)
//        }
//        .padding()
//    }
//}
//
//#Preview {
//    LLMTestView()
//}
