package com.example.newsapp.data

class NewsRepository(
    private val api: NewsApiService = NewsApi.service
) {
    /**
     * Fetch top headlines with optional [category] and [query].
     * - category: "business", "entertainment", "general", "health", or null for all.
     * - query: search text or null for no search.
     */
    suspend fun fetchTopHeadlines(
        category: String? = null,
        query: String? = null
    ): List<Article> {
        val response = api.getTopHeadlines(
            country = "us",
            category = category,
            query = query
        )
        return response.articles.map { it.toDomain() }
    }
}
