//
//  LoginAPIService.swift
//  OPHC
//
//  Created by ADMIN on 17/03/26.
//

// Services/LoginAPIService.swift
import Foundation
import Combine

class LoginAPIService {
    private let baseURL = "https://2272qh7f-5000.inc1.devtunnels.ms/api"
    
    func sendLoginOTP(userName: String) -> AnyPublisher<LoginOTPResponse, Error> {
        guard let url = URL(string: "\(baseURL)/auth/send-login-otp") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = ["userName": userName, "reference": "phoneNumber"]
        request.httpBody = try? JSONEncoder().encode(body)
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: LoginOTPResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
