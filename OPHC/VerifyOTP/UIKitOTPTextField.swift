//
//  UIKitOTPTextField.swift
//  Xaltrust
//
//  Created by Jayant Dhakad on 18/02/26.
//


import SwiftUI
import UIKit

struct UIKitOTPTextField: UIViewRepresentable {
    @Binding var text: String
    var onBackspace: () -> Void
    
    func makeUIView(context: Context) -> BackspaceTextField {
        let textField = BackspaceTextField()
        textField.delegate = context.coordinator
        textField.keyboardType = .numberPad
        textField.textAlignment = .center
        textField.onBackspace = onBackspace
        // This allows the field to be "hidden" but still focusable
        textField.tintColor = .clear 
        textField.textColor = .clear
        return textField
    }
    
    func updateUIView(_ uiView: BackspaceTextField, context: Context) {
        uiView.text = text
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        var parent: UIKitOTPTextField
        init(_ parent: UIKitOTPTextField) { self.parent = parent }
        
        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            // Update the binding manually
            parent.text = string
            return false 
        }
    }
}

// The "Secret Sauce": A UITextField that detects backspace on empty strings
class BackspaceTextField: UITextField {
    var onBackspace: (() -> Void)?
    
    override func deleteBackward() {
        onBackspace?()
        super.deleteBackward()
    }
}