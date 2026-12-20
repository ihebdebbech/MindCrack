//
//  AppButton.swift
//  MindCrack
//
//  Created by IHEB DEBBECH on 8/8/2026.
//
import SwiftUI

struct AppButton : View{
    let title: LocalizedStringKey
    var icon: String? = nil      // Default is nil
    var isLoading: Bool = false
    var isDisabled : Bool = false
    var isFullWidth: Bool = true
    let  action: () -> Void
    var body: some View {
        Button(action: {
            action()
        }) {
            if isLoading {
                ProgressView()
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .frame(maxWidth: isFullWidth ? .infinity : nil)
                    .background(Color("AppPrimary"))
                    .clipShape(Capsule())
            }
            else{
                HStack(spacing: 6) {
                    Text(title)
                    if icon != nil{
                        Image(systemName: "arrow.right")
                    }
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .frame(maxWidth: isFullWidth ? .infinity : nil)
                .background(Color("AppPrimary"))
                .clipShape(Capsule())
            }
            
           
        }.disabled(isDisabled || isLoading)
    }
}
