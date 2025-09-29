//
//  NotesAIApp.swift
//  NotesAI
//
//  Created by MACM72 on 22/09/25.
//

import SwiftUI

@main
struct NotesAIApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}


//
//import SwiftUI
//
//struct ContentViews: View {
//    @StateObject private var chatManager = ChatManager()
//    @State private var messageText = ""
//    
//    var body: some View {
//        NavigationView {
//            VStack {
//                // Chat messages
//                ScrollViewReader { proxy in
//                    ScrollView {
//                        LazyVStack(alignment: .leading, spacing: 12) {
//                            ForEach(chatManager.messages) { message in
//                                MessageView(message: message)
//                                    .id(message.id)
//                            }
//                        }
//                        .padding(.horizontal)
//                    }
//                    .onChange(of: chatManager.messages.count) { _ in
//                        if let lastMessage = chatManager.messages.last {
//                            withAnimation(.easeOut(duration: 0.3)) {
//                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
//                            }
//                        }
//                    }
//                }
//                
//                // Input field
//                HStack {
//                    TextField("Ask me anything...", text: $messageText, axis: .vertical)
//                        .textFieldStyle(RoundedBorderTextFieldStyle())
//                        .lineLimit(1...4)
//                        .onSubmit {
//                            sendMessage()
//                        }
//                    
//                    Button(action: sendMessage) {
//                        Image(systemName: "paperplane.fill")
//                            .foregroundColor(messageText.isEmpty ? .gray : .blue)
//                    }
//                    .disabled(messageText.isEmpty || chatManager.isLoading)
//                }
//                .padding()
//            }
//            .navigationTitle("Gemini Chat")
//            .navigationBarTitleDisplayMode(.inline)
//            .toolbar {
//                ToolbarItem(placement: .navigationBarTrailing) {
//                    Button("Clear") {
//                        chatManager.clearMessages()
//                    }
//                }
//            }
//        }
//    }
//    
//    private func sendMessage() {
//        let trimmedMessage = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
//        guard !trimmedMessage.isEmpty else { return }
//        
//        chatManager.sendMessage(trimmedMessage)
//        messageText = ""
//    }
//}
//
//struct MessageView: View {
//    let message: ChatMessage
//    
//    var body: some View {
//        HStack {
//            if message.isUser {
//                Spacer()
//                VStack(alignment: .trailing) {
//                    Text(message.content)
//                        .padding(.horizontal, 16)
//                        .padding(.vertical, 10)
//                        .background(Color.blue)
//                        .foregroundColor(.white)
//                        .clipShape(RoundedRectangle(cornerRadius: 18))
//                    
//                    Text("You")
//                        .font(.caption)
//                        .foregroundColor(.gray)
//                }
//            } else {
//                VStack(alignment: .leading) {
//                    Text(message.content)
//                        .padding(.horizontal, 16)
//                        .padding(.vertical, 10)
//                        .background(Color.gray.opacity(0.2))
//                        .clipShape(RoundedRectangle(cornerRadius: 18))
//                    
//                    Text("Gemini AI")
//                        .font(.caption)
//                        .foregroundColor(.gray)
//                }
//                Spacer()
//            }
//        }
//    }
//}
//
//// MARK: - Data Models
//
//struct ChatMessage: Identifiable, Equatable {
//    let id = UUID()
//    let content: String
//    let isUser: Bool
//    let timestamp: Date
//    
//    init(content: String, isUser: Bool) {
//        self.content = content
//        self.isUser = isUser
//        self.timestamp = Date()
//    }
//}
//
//// CORRECTED: Gemini API Response Structure
//struct GeminiResponse: Codable {
//    let candidates: [Candidate]
//    
//    struct Candidate: Codable {
//        let content: Content
//        
//        struct Content: Codable {
//            let parts: [Part]
//            
//            struct Part: Codable {
//                let text: String
//            }
//        }
//    }
//}
//
//// CORRECTED: Gemini API Request Structure
//struct GeminiRequest: Codable {
//    let contents: [Content]
//    
//    struct Content: Codable {
//        let parts: [Part]
//        
//        struct Part: Codable {
//            let text: String
//        }
//    }
//}
//
//// MARK: - Chat Manager
//
//@MainActor
//class ChatManager: ObservableObject {
//    @Published var messages: [ChatMessage] = []
//    @Published var isLoading = false
//    
//    // Your Gemini API Key (this looks correct)
//    private let apiKey = "AIzaSyDUtLIFvmOTLadfmpGzwX0cg-Hfbmp9geY"
//    
//    func sendMessage(_ text: String) {
//        // Add user message
//        let userMessage = ChatMessage(content: text, isUser: true)
//        messages.append(userMessage)
//        
//        // Send to Gemini
//        Task {
//            await getAIResponse(for: text)
//        }
//    }
//    
//    func clearMessages() {
//        messages.removeAll()
//    }
//    
//    private func getAIResponse(for message: String) async {
//        isLoading = true
//        
//        do {
//            // CORRECTED: Proper Gemini API URL with key parameter
//            let urlString = "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=\(apiKey)"
//            guard let url = URL(string: urlString) else {
//                throw APIErrors.invalidURL
//            }
//            
//            var request = URLRequest(url: url)
//            request.httpMethod = "POST"
//            // CORRECTED: Gemini uses Content-Type only, no Authorization header
//            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//            request.timeoutInterval = 30.0
//            
//            // CORRECTED: Use Gemini request format
//            let requestBody = GeminiRequest(
//                contents: [
//                    GeminiRequest.Content(
//                        parts: [
//                            GeminiRequest.Content.Part(text: message) // <- use Content.Part
//                        ]
//                    )
//                ]
//            )
//            
//            request.httpBody = try JSONEncoder().encode(requestBody)
//            
//            print("Making request to Gemini API...")
//            let (data, response) = try await URLSession.shared.data(for: request)
//            
//            guard let httpResponse = response as? HTTPURLResponse else {
//                throw APIErrors.noResponse
//            }
//            
//            print("HTTP Status Code: \(httpResponse.statusCode)")
//            
//            // Print response for debugging
//            if let responseString = String(data: data, encoding: .utf8) {
//                print("Response: \(responseString)")
//            }
//            
//            if httpResponse.statusCode != 200 {
//                // Try to parse error response
//                if let errorResponse = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
//                   let error = errorResponse["error"] as? [String: Any],
//                   let message = error["message"] as? String {
//                    throw APIErrors.serverErrorWithMessage(httpResponse.statusCode, message)
//                } else {
//                    throw APIErrors.serverError(httpResponse.statusCode)
//                }
//            }
//            
//            // CORRECTED: Parse Gemini response format
//            let geminiResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)
//            
//            if let firstCandidate = geminiResponse.candidates.first,
//               let firstPart = firstCandidate.content.parts.first {
//                let aiMessage = ChatMessage(
//                    content: firstPart.text.trimmingCharacters(in: .whitespacesAndNewlines),
//                    isUser: false
//                )
//                messages.append(aiMessage)
//            } else {
//                throw APIErrors.noValidResponse
//            }
//            
//        } catch {
//            print("Error occurred: \(error)")
//            let errorMessage = ChatMessage(
//                content: "Error: \(error.localizedDescription)",
//                isUser: false
//            )
//            messages.append(errorMessage)
//        }
//        
//        isLoading = false
//    }
//}
//
//enum APIErrors: Error {
//    case invalidURL
//    case noResponse
//    case noValidResponse
//    case serverError(Int)
//    case serverErrorWithMessage(Int, String)
//    
//    var localizedDescription: String {
//        switch self {
//        case .invalidURL:
//            return "Invalid URL"
//        case .noResponse:
//            return "No response from server"
//        case .noValidResponse:
//            return "No valid response received"
//        case .serverError(let code):
//            return "Server error with code: \(code)"
//        case .serverErrorWithMessage(let code, let message):
//            return "Error \(code): \(message)"
//        }
//    }
//}
//
//// MARK: - App Entry Point
//
//@main
//struct NotesAIApp: App {
//    var body: some Scene {
//        WindowGroup {
//            ContentViews()  // CORRECTED: Use ContentView not ContentViews
//        }
//    }
//}
//
//#Preview {
//    ContentViews()  // CORRECTED: Use ContentView not ContentViews
//}
