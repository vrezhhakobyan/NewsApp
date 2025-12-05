package com.example.newsapp.ui

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.newsapp.data.Article
import com.example.newsapp.data.NewsRepository
import kotlinx.coroutines.launch

data class NewsUiState(
    val isLoading: Boolean = false,
    val articles: List<Article> = emptyList(),
    val error: String? = null,
    val selectedCategory: String = "" // "" = all categories
)

class NewsViewModel(
    private val repository: NewsRepository = NewsRepository()
) : ViewModel() {

    /**
     * Articles for the current category WITHOUT any search applied.
     * We never overwrite this on search, so we can always restore it.
     */
    private var baseArticles: List<Article> = emptyList()

    var uiState by mutableStateOf(NewsUiState())
        private set

    // --- Public API for UI ---

    /** Initial load or "load current category without search" */
    fun loadTopHeadlines() {
        loadWithParams(query = null)
    }

    /** Pull-to-refresh: reload current category (no search) */
    fun refresh() {
        loadTopHeadlines()
    }

    /** Change category and reload without search */
    fun setCategory(category: String) {
        uiState = uiState.copy(selectedCategory = category)
        loadWithParams(query = null)
    }

    /**
     * Search with q param.
     * - If online succeeds: show server result (but keep baseArticles unchanged).
     * - If online fails and we have baseArticles: filter baseArticles locally.
     */
    fun search(queryRaw: String) {
        val query = queryRaw.trim()

        // Empty query -> restore full list for current category
        if (query.isEmpty()) {
            clearSearch()
            return
        }

        setLoading(true)

        viewModelScope.launch {
            try {
                // Try online search first
                val remote = repository.fetchTopHeadlines(
                    category = currentCategoryOrNull(),
                    query = query
                )
                // IMPORTANT: do NOT overwrite baseArticles here
                uiState = uiState.copy(
                    isLoading = false,
                    articles = remote,
                    error = null
                )
            } catch (e: Exception) {
                // If we have base data, treat this as "offline" and search locally
                if (baseArticles.isNotEmpty()) {
                    val filtered = filterLocally(baseArticles, query.lowercase())
                    uiState = uiState.copy(
                        isLoading = false,
                        articles = filtered,
                        error = null // "No Results Found" is handled by UI via articles.isEmpty
                    )
                } else {
                    // No base data to search on
                    uiState = uiState.copy(
                        isLoading = false,
                        error = e.message ?: "Unknown error"
                    )
                }
            }
        }
    }

    /** Clear search and restore full unfiltered list for current category */
    fun clearSearch() {
        uiState = uiState.copy(
            error = null,
            articles = baseArticles
        )
    }

    // --- Internal helpers ---

    private fun loadWithParams(query: String?) {
        setLoading(true)
        viewModelScope.launch {
            try {
                val remote = repository.fetchTopHeadlines(
                    category = currentCategoryOrNull(),
                    query = query
                )

                if (query.isNullOrEmpty()) {
                    // This is a "normal" load (no search) -> update baseArticles
                    baseArticles = remote
                }

                uiState = uiState.copy(
                    isLoading = false,
                    articles = remote,
                    error = null
                )
            } catch (e: Exception) {
                uiState = uiState.copy(
                    isLoading = false,
                    error = e.message ?: "Unknown error"
                )
                // NOTE: we do NOT clear articles on error so list never "disappears"
            }
        }
    }

    private fun currentCategoryOrNull(): String? =
        uiState.selectedCategory.ifEmpty { null }

    private fun filterLocally(source: List<Article>, lowerQuery: String): List<Article> {
        return source.filter { article ->
            val title = article.title.lowercase()
            val desc = (article.description ?: "").lowercase()
            title.contains(lowerQuery) || desc.contains(lowerQuery)
        }
    }

    private fun setLoading(loading: Boolean) {
        uiState = uiState.copy(isLoading = loading)
    }
}
