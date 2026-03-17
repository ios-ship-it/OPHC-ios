//
//  RegistrationAPIService.swift
//  OPHC
//
//  Created by ADMIN on 17/03/26.
//


//
//  RegistrationAPIService.swift
//  OPHC
//
//  Created by ADMIN on 17/03/26.
//

import Foundation

class RegistrationAPIService {
    private let baseURL = "https://2272qh7f-5000.inc1.devtunnels.ms"
    
    func sendOTP(request: RegisterRequest) async throws -> OTPResponseData {
        guard let url = URL(string: "\(baseURL)/api/auth/send-registration-otp") else {
            throw APIError.invalidURL
        }
        
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Create request body
        let body: [String: Any] = [
            "email": request.email,
            "phoneNumber": request.phoneNumber,
            "fullName": request.fullName,
            "whatsAppNumber": request.whatsAppNumber,
            "acceptTerms": request.agreedToTerms
        ]
        
        do {
            urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            throw APIError.encodingError
        }
        
        // Perform network request
        let (data, response) = try await URLSession.shared.data(for: urlRequest)
        
        // Check HTTP response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        // Parse response
        do {
            let apiResponse = try JSONDecoder().decode(RegistrationAPIResponse.self, from: data)
            
            if apiResponse.success {
                guard let responseData = apiResponse.data else {
                    throw APIError.invalidResponse
                }
                return responseData
            } else {
                // Handle error cases including OTP cooldown
                if let responseData = apiResponse.data {
                    throw APIError.otpCooldown(seconds: responseData.expiresIn, message: apiResponse.message)
                } else {
                    throw APIError.apiError(message: apiResponse.message)
                }
            }
        } catch let error as APIError {
            throw error
        } catch {
            throw APIError.decodingError
        }
    }
}

// MARK: - Response Models
// Update in RegistrationAPIService.swift
struct RegistrationAPIResponse: Codable {
    let success: Bool
    let message: String
    let data: OTPResponseData?
    let msg91: MSG91Response?
}

struct OTPResponseData: Codable {
    let tempToken: String?
    let expiresIn: Int
    let otpId: String?
    let otp: String?
}

struct MSG91Response: Codable {
    let success: Bool
    let requestId: String
    let message: String
}

// MARK: - API Errors
enum APIError: LocalizedError {
    case invalidURL
    case encodingError
    case invalidResponse
    case serverError(statusCode: Int)
    case decodingError
    case apiError(message: String)
    case otpCooldown(seconds: Int, message: String)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .encodingError:
            return "Failed to encode request"
        case .invalidResponse:
            return "Invalid response from server"
        case .serverError(let statusCode):
            return "Server error: \(statusCode)"
        case .decodingError:
            return "Failed to decode response"
        case .apiError(let message):
            return message
        case .otpCooldown(let seconds, let message):
            return "\(message). Please wait \(seconds) seconds."
        }
    }
}
