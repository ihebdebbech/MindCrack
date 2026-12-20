//
//  AnswerTextField.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 8/8/2026.
//

import SwiftUI


struct AnswerTextField : View {
    @Binding var text: String
    @Binding  var isError: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("answerfield.title")
                .font(.caption)
                .foregroundStyle(Color("grey"))
            
            TextField("answerfield.title", text: $text, prompt: Text("answerfield.hint").foregroundColor(.gray))
                .padding()
                .background(Color("DarkGrey"))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .foregroundStyle(.white)
                .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(isError ? Color.red : Color.clear, lineWidth: 1)
                            )
                .shadow(color: isError ? Color.red.opacity(0.4) : Color.clear, radius: 4)
                            .animation(.easeInOut(duration: 0.2), value: isError)
        }.onChange(of: text){
            if isError {
               isError = false
            }
        }
        .padding(.horizontal)
    }
}
