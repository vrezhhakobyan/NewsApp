package com.example.newsapp.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.newsapp.data.Article
import com.example.newsapp.data.NewsRepository
import kotlinx.coroutines.launch

data class NewsUiState(
    val isLoading: Boolean = false,
    val articles: List<Article> = emptyList(),
    val error: String? = null
)

class NewsViewModel(
    private val repository: NewsRepository = NewsRepository()
) : ViewModel() {

    var uiState: NewsUiState = NewsUiState(isLoading = true)
        private set

    fun loadTopHeadlines() {
        // If already loading and we have data, you could skip; but simple is fine.
        uiState = uiState.copy(isLoading = true, error = null)
        viewModelScope.launch {
            try {
                val articles = repository.fetchTopHeadlines()
                uiState = NewsUiState(
                    isLoading = false,
                    articles = articles,
                    error = null
                )
            } catch (e: Exception) {
                uiState = uiState.copy(
                    isLoading = false,
                    error = e.message ?: "Unknown error"
                )
            }
        }
    }
}
