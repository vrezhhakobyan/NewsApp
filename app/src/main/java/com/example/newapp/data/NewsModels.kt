package com.example.newsapp.data

// Raw API response from NewsAPI
data class NewsResponse(
    val status: String,
    val totalResults: Int,
    val articles: List<ArticleDto>
)

data class ArticleDto(
    val title: String?,
    val description: String?,
    val author: String?,
    val urlToImage: String?,
    val source: SourceDto?
)

data class SourceDto(
    val name: String?
)

// Domain model used in UI
data class Article(
    val title: String,
    val description: String?,
    val author: String?,
    val sourceName: String?,
    val imageUrl: String?
)

fun ArticleDto.toDomain(): Article = Article(
    title = title ?: "",
    description = description,
    author = author,
    sourceName = source?.name,
    imageUrl = urlToImage
)
