package com.example.newsapp.data

class NewsRepository(
    private val api: NewsApiService = NewsApi.service
) {
    suspend fun fetchTopHeadlines(): List<Article> {
        val response = api.getTopHeadlines()
        return response.articles.map { it.toDomain() }
    }
}
