import Foundation
import AuthenticationServices

// MARK: - Gmail Auth Service
/// Gmail API OAuth認証を管理
class GmailAuthService: NSObject, ObservableObject {
    static let shared = GmailAuthService()

    @Published var isAuthenticated = false
    @Published var userEmail: String?
    @Published var isLoading = false
    @Published var lastError: String?

    private let clientID = "YOUR_CLIENT_ID" // Google Cloud Consoleで取得
    private let redirectURI = "com.yourapp.habittracker:/oauth2redirect"
    private let scopes = "https://www.googleapis.com/auth/gmail.readonly"

    private var authSession: ASWebAuthenticationSession?
    private var accessToken: String?
    private var refreshToken: String?
    private var tokenExpiration: Date?

    // MARK: - Authentication
    func authenticate() {
        isLoading = true
        lastError = nil

        // OAuth2 authorization URL
        var components = URLComponents(string: "https://accounts.google.com/o/oauth2/v2/auth")!
        components.queryItems = [
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "response_type", value: "code"),
            URLQueryItem(name: "scope", value: scopes),
            URLQueryItem(name: "access_type", value: "offline"),
            URLQueryItem(name: "prompt", value: "consent")
        ]

        guard let authURL = components.url else {
            lastError = "認証URLの生成に失敗"
            isLoading = false
            return
        }

        authSession = ASWebAuthenticationSession(
            url: authURL,
            callbackURLScheme: "com.yourapp.habittracker"
        ) { [weak self] callbackURL, error in
            self?.handleAuthCallback(callbackURL: callbackURL, error: error)
        }

        authSession?.presentationContextProvider = self
        authSession?.prefersEphemeralWebBrowserSession = false
        authSession?.start()
    }

    private func handleAuthCallback(callbackURL: URL?, error: Error?) {
        authSession = nil

        if let error = error {
            DispatchQueue.main.async {
                self.lastError = "認証キャンセル: \(error.localizedDescription)"
                self.isLoading = false
            }
            return
        }

        guard let callbackURL = callbackURL,
              let components = URLComponents(url: callbackURL, resolvingAgainstBaseURL: true),
              let code = components.queryItems?.first(where: { $0.name == "code" })?.value else {
            DispatchQueue.main.async {
                self.lastError = "認証コードの取得に失敗"
                self.isLoading = false
            }
            return
        }

        exchangeCodeForToken(code: code)
    }

    private func exchangeCodeForToken(code: String) {
        // Token exchange request
        var components = URLComponents(string: "https://oauth2.googleapis.com/token")!
        components.queryItems = [
            URLQueryItem(name: "code", value: code),
            URLQueryItem(name: "client_id", value: clientID),
            URLQueryItem(name: "client_secret", value: "YOUR_CLIENT_SECRET"),
            URLQueryItem(name: "redirect_uri", value: redirectURI),
            URLQueryItem(name: "grant_type", value: "authorization_code")
        ]

        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = components.query?.data(using: .utf8)

        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.isLoading = false

                if let error = error {
                    self?.lastError = "トークン取得エラー: \(error.localizedDescription)"
                    return
                }

                guard let data = data,
                      let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let accessToken = json["access_token"] as? String else {
                    self?.lastError = "トークンの解析に失敗"
                    return
                }

                self?.accessToken = accessToken
                self?.refreshToken = json["refresh_token"] as? String
                if let expiresIn = json["expires_in"] as? TimeInterval {
                    self?.tokenExpiration = Date().addingTimeInterval(expiresIn)
                }
                self?.isAuthenticated = true
                self?.fetchUserEmail()
            }
        }.resume()
    }

    // MARK: - API Requests
    func fetchRecentEmails(days: Int = 7, completion: @escaping (Result<[GmailMessage], Error>) -> Void) {
        guard let token = accessToken else {
            completion(.failure(NSError(domain: "GmailAuth", code: 401, userInfo: [NSLocalizedDescriptionKey: "Not authenticated"])))
            return
        }

        // Calculate date for query
        let sinceDate = Calendar.current.date(byAdding: .day, value: -days, to: Date())!
        let sinceString = ISO8601DateFormatter().string(from: sinceDate)

        // Search query for university-related emails
        let query = "after:\(sinceString) (課題 OR 提出 OR 期限 OR テスト OR 試験 OR レポート OR assignment OR deadline OR due)"
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)!

        let url = URL(string: "https://www.googleapis.com/gmail/v1/users/me/messages?q=\(encodedQuery)&maxResults=50")!

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "GmailAPI", code: 500, userInfo: [NSLocalizedDescriptionKey: "No data"])))
                return
            }

            do {
                let response = try JSONDecoder().decode(GmailListResponse.self, from: data)
                completion(.success(response.messages ?? []))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    func fetchEmailDetail(messageId: String, completion: @escaping (Result<GmailMessageDetail, Error>) -> Void) {
        guard let token = accessToken else {
            completion(.failure(NSError(domain: "GmailAuth", code: 401, userInfo: [NSLocalizedDescriptionKey: "Not authenticated"])))
            return
        }

        let url = URL(string: "https://www.googleapis.com/gmail/v1/users/me/messages/\(messageId)?format=full")!

        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }

            guard let data = data else {
                completion(.failure(NSError(domain: "GmailAPI", code: 500, userInfo: [NSLocalizedDescriptionKey: "No data"])))
                return
            }

            do {
                let detail = try JSONDecoder().decode(GmailMessageDetail.self, from: data)
                completion(.success(detail))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    private func fetchUserEmail() {
        guard let token = accessToken else { return }

        let url = URL(string: "https://www.googleapis.com/gmail/v1/users/me/profile")!
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")

        URLSession.shared.dataTask(with: request) { [weak self] data, _, _ in
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let email = json["emailAddress"] as? String else { return }

            DispatchQueue.main.async {
                self?.userEmail = email
            }
        }.resume()
    }

    // MARK: - Logout
    func logout() {
        accessToken = nil
        refreshToken = nil
        tokenExpiration = nil
        isAuthenticated = false
        userEmail = nil
    }
}

// MARK: - ASWebAuthenticationPresentationContextProviding
extension GmailAuthService: ASWebAuthenticationPresentationContextProviding {
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        // Return the key window
        #if canImport(UIKit)
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?
            .windows
            .first { $0.isKeyWindow } ?? UIWindow()
        #elseif canImport(AppKit)
        return NSApp.keyWindow ?? NSWindow()
        #endif
    }
}

// MARK: - Gmail API Models
struct GmailListResponse: Codable {
    let messages: [GmailMessage]?
    let nextPageToken: String?
    let resultSizeEstimate: Int?
}

struct GmailMessage: Codable, Identifiable {
    let id: String
    let threadId: String
}

struct GmailMessageDetail: Codable {
    let id: String
    let threadId: String
    let labelIds: [String]?
    let snippet: String?
    let payload: GmailPayload?
    let internalDate: String?

    var subject: String {
        payload?.headers?.first { $0.name == "Subject" }?.value ?? "(No Subject)"
    }

    var from: String {
        payload?.headers?.first { $0.name == "From" }?.value ?? "Unknown"
    }

    var date: Date {
        guard let internalDate = internalDate,
              let timestamp = TimeInterval(internalDate) else { return Date() }
        return Date(timeIntervalSince1970: timestamp / 1000)
    }

    var bodyText: String {
        // Extract text from payload parts
        if let parts = payload?.parts {
            for part in parts where part.mimeType == "text/plain" {
                if let data = part.body?.data,
                   let decoded = Data(base64Encoded: data),
                   let text = String(data: decoded, encoding: .utf8) {
                    return text
                }
            }
        }
        return snippet ?? ""
    }
}

struct GmailPayload: Codable {
    let partId: String?
    let mimeType: String?
    let filename: String?
    let headers: [GmailHeader]?
    let body: GmailBody?
    let parts: [GmailPayload]?
}

struct GmailHeader: Codable {
    let name: String
    let value: String
}

struct GmailBody: Codable {
    let attachmentId: String?
    let size: Int?
    let data: String?
}
