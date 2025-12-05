import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif


struct SourceDTO: Decodable {
    let name: String?
}

struct ArticleDTO: Decodable {
    let title: String?
    let description: String?
    let author: String?
    let source: SourceDTO?
}

struct NewsResponse: Decodable {
    let status: String
    let totalResults: Int
    let articles: [ArticleDTO]
}

struct Article {
    let title: String
    let description: String?
    let author: String?
    let sourceName: String?
}

extension ArticleDTO {
    func toDomain() -> Article {
        Article(
            title: title ?? "",
            description: description,
            author: author,
            sourceName: source?.name
        )
    }
}


let sampleArticles: [Article] = [
    Article(
        title: "Sample Article: ",
        description: "Sample Data,Sample Data,Sample Data,Sample Data,Sample Data,Sample Data,Sample Data,",
        author: "Artur",
        sourceName: "Local Sample"
    ),
    Article(
        title: "Sample Article:",
        description: "Sample Data2,Sample Data2,Sample Data2,Sample Data2,Sample Data2,Sample Data2,Sample Data2",
        author: "Anna",
        sourceName: "Local Sample"
    )
]



final class NewsApiService {
    static let shared = NewsApiService()
    
    private let baseUrl = URL(string: "https://newsapi.org/v2")!
    private let apiKey = "d4eb5df5578644c9a09e7de8fdf26a71"  
    
    private init() {}
    
    func fetchTopHeadlines(completion: @escaping (Result<[Article], Error>) -> Void) {
        var components = URLComponents(
            url: baseUrl.appendingPathComponent("top-headlines"),
            resolvingAgainstBaseURL: false
        )!
        
        components.queryItems = [URLQueryItem(name: "country", value: "us")]
        
        guard let url = components.url else {
            completion(.failure(
                NSError(domain: "NewsApiService", code: -1,
                        userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
            ))
            return
        }
        
        var request = URLRequest(url: url)
        request.addValue(apiKey, forHTTPHeaderField: "X-Api-Key")
        request.timeoutInterval = 8
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
        
            if let error = error {
                print("Network error: \(error.localizedDescription)")
                print("Showing sample data instead.\n")
                completion(.success(sampleArticles))
                return
            }
            
            guard let http = response as? HTTPURLResponse,
                  let data = data else {
                print("Invalid HTTP response — using sample data instead.\n")
                completion(.success(sampleArticles))
                return
            }
            
            guard http.statusCode == 200 else {
                print("HTTP \(http.statusCode). Using sample data instead.\n")
                completion(.success(sampleArticles))
                return
            }
            
            do {
                let decoded = try JSONDecoder().decode(NewsResponse.self, from: data)
                let articles = decoded.articles.map { $0.toDomain() }
                completion(.success(articles))
            } catch {
                print("Decoding error. Showing sample data.\n")
                completion(.success(sampleArticles))
            }
        }
        
        task.resume()
    }
}


func printArticles(_ articles: [Article]) {
    
    for (index, article) in articles.enumerated() {
        print("\n\(index + 1). \(article.title)")
        if let source = article.sourceName { print("   Source: \(source)") }
        if let author = article.author { print("   Author: \(author)") }
        if let desc = article.description {
            let shortDesc = desc.count > 120 ? String(desc.prefix(120)) + "…" : desc
            print("   \(shortDesc)")
        }
    }
 
}

let api = NewsApiService.shared
let semaphore = DispatchSemaphore(value: 0)

print("Code Started...\n")

api.fetchTopHeadlines { result in
    switch result {
    case .success(let articles):
        printArticles(articles.prefix(10).map { $0 })
    case .failure(let error):
        print("Error: \(error.localizedDescription)")
        printArticles(sampleArticles)
    }
    semaphore.signal()
}

semaphore.wait()
print("Done.")
