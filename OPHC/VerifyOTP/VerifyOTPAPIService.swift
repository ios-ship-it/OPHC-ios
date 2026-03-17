//
//  VerifyOTPAPIService.swift
//  OPHC
//
//  Created by ADMIN on 17/03/26.
//

// VerifyOTPAPIService.swift
import Foundation
import Combine

class VerifyOTPAPIService {
    static let shared = VerifyOTPAPIService()
    private let baseURL = "https://2272qh7f-5000.inc1.devtunnels.ms/api"
    
    private init() {}
    
    func verifyOTP(userOtp: String, tempToken: String) -> AnyPublisher<VerifyOTPResponse, Error> {
        guard let url = URL(string: "\(baseURL)/auth/verify-otp") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "userOtp": userOtp,
            "tempToken": tempToken
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            return Fail(error: error).eraseToAnyPublisher()
        }
        
        return URLSession.shared.dataTaskPublisher(for: request)
            .map(\.data)
            .decode(type: VerifyOTPResponse.self, decoder: JSONDecoder())
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
