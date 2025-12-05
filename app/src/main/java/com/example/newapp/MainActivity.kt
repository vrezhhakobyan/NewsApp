package com.example.newsapp

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.viewModels
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.FilterList
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import coil.compose.AsyncImage
import com.example.newsapp.data.Article
import com.example.newsapp.ui.NewsUiState
import com.example.newsapp.ui.NewsViewModel
import com.example.newsapp.ui.theme.AndroidNewsAppTheme
import com.google.accompanist.swiperefresh.SwipeRefresh
import com.google.accompanist.swiperefresh.rememberSwipeRefreshState

class MainActivity : ComponentActivity() {

    private val viewModel: NewsViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        // Initial load once
        viewModel.loadTopHeadlines()

        setContent {
            AndroidNewsAppTheme {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = MaterialTheme.colorScheme.background
                ) {
                    NewsRoot(viewModel)
                }
            }
        }
    }
}

@Composable
fun NewsRoot(viewModel: NewsViewModel) {
    var selectedArticle by remember { mutableStateOf<Article?>(null) }
    val uiState = viewModel.uiState

    if (selectedArticle == null) {
        NewsListScreen(
            uiState = uiState,
            onRetry = { viewModel.loadTopHeadlines() },
            onRefresh = { viewModel.refresh() },
            onSearch = { query -> viewModel.search(query) },
            onClearSearch = { viewModel.clearSearch() },
            onSelectCategory = { category -> viewModel.setCategory(category) },
            onArticleClick = { article -> selectedArticle = article }
        )
    } else {
        NewsDetailsScreen(
            article = selectedArticle!!,
            onBack = { selectedArticle = null }
        )
    }
}

@Composable
fun NewsListScreen(
    uiState: NewsUiState,
    onRetry: () -> Unit,
    onRefresh: () -> Unit,
    onSearch: (String) -> Unit,
    onClearSearch: () -> Unit,
    onSelectCategory: (String) -> Unit,
    onArticleClick: (Article) -> Unit
) {
    var showCategoryDialog by remember { mutableStateOf(false) }

    if (showCategoryDialog) {
        CategoryDialog(
            selectedCategory = uiState.selectedCategory,
            onSelect = { category ->
                showCategoryDialog = false
                onSelectCategory(category)
            },
            onDismiss = { showCategoryDialog = false }
        )
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    val categoryLabel = if (uiState.selectedCategory.isBlank()) {
                        ""
                    } else {
                        " (${uiState.selectedCategory.replaceFirstChar { it.uppercase() }})"
                    }
                    Text("News (Android)$categoryLabel")
                },
                actions = {
                    IconButton(onClick = { showCategoryDialog = true }) {
                        Icon(
                            imageVector = Icons.Default.FilterList,
                            contentDescription = "Filter"
                        )
                    }
                }
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier
                .padding(padding)
                .fillMaxSize()
        ) {
            SearchBar(
                onSearch = onSearch,
                onClearSearch = onClearSearch
            )

            val isRefreshing = uiState.isLoading && uiState.articles.isNotEmpty()
            val swipeRefreshState = rememberSwipeRefreshState(isRefreshing = isRefreshing)

            Box(modifier = Modifier.fillMaxSize()) {
                when {
                    uiState.isLoading && uiState.articles.isEmpty() -> {
                        // First load, no data yet
                        CircularProgressIndicator(
                            modifier = Modifier.align(Alignment.Center)
                        )
                    }

                    uiState.error != null && uiState.articles.isEmpty() -> {
                        // Error and nothing to show
                        Column(
                            modifier = Modifier.align(Alignment.Center),
                            horizontalAlignment = Alignment.CenterHorizontally
                        ) {
                            Text("Error: ${uiState.error}")
                            Spacer(modifier = Modifier.height(8.dp))
                            Button(onClick = onRetry) {
                                Text("Retry")
                            }
                        }
                    }

                    uiState.articles.isEmpty() -> {
                        // No articles = No Results Found (e.g. search filter)
                        Text(
                            text = "No Results Found",
                            modifier = Modifier.align(Alignment.Center)
                        )
                    }

                    else -> {
                        // Normal case: list with pull-to-refresh
                        SwipeRefresh(
                            state = swipeRefreshState,
                            onRefresh = onRefresh
                        ) {
                            LazyColumn(
                                modifier = Modifier.fillMaxSize()
                            ) {
                                items(uiState.articles) { article ->
                                    ArticleRow(
                                        article = article,
                                        onClick = { onArticleClick(article) }
                                    )
                                }
                            }
                        }

                        // If there is an error but we still have data,
                        // we can show a small snackbar-like hint later if you want.
                    }
                }
            }
        }
    }
}

@Composable
fun SearchBar(
    onSearch: (String) -> Unit,
    onClearSearch: () -> Unit
) {
    var text by remember { mutableStateOf("") }

    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(8.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        OutlinedTextField(
            value = text,
            onValueChange = { newValue ->
                text = newValue
                if (newValue.isBlank()) {
                    // User cleared text -> restore full list
                    onClearSearch()
                }
            },
            modifier = Modifier.weight(1f),
            singleLine = true,
            label = { Text("Search") },
            trailingIcon = {
                if (text.isNotBlank()) {
                    IconButton(
                        onClick = {
                            text = ""
                            onClearSearch()
                        }
                    ) {
                        Icon(
                            imageVector = Icons.Default.ArrowBack,
                            contentDescription = "Clear"
                        )
                    }
                }
            }
        )
        Spacer(modifier = Modifier.width(8.dp))
        Button(onClick = { onSearch(text) }) {
            Text("Search")
        }
    }
}

@Composable
fun CategoryDialog(
    selectedCategory: String,
    onSelect: (String) -> Unit,
    onDismiss: () -> Unit
) {
    val categories = listOf("business", "entertainment", "general", "health")
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Select category") },
        text = {
            Column {
                categories.forEach { category ->
                    val label = category.replaceFirstChar { it.uppercase() }
                    val isSelected = category == selectedCategory
                    TextButton(
                        onClick = { onSelect(category) }
                    ) {
                        Text(
                            text = if (isSelected) "✓ $label" else label
                        )
                    }
                }
            }
        },
        confirmButton = {
            TextButton(onClick = onDismiss) {
                Text("Close")
            }
        }
    )
}

@Composable
fun ArticleRow(
    article: Article,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .clickable { onClick() }
            .fillMaxWidth()
            .padding(8.dp)
    ) {
        if (article.imageUrl != null) {
            AsyncImage(
                model = article.imageUrl,
                contentDescription = null,
                modifier = Modifier
                    .size(80.dp)
                    .padding(end = 8.dp)
            )
        } else {
            Box(
                modifier = Modifier
                    .size(80.dp)
                    .padding(end = 8.dp),
                contentAlignment = Alignment.Center
            ) {
                Text("No image", style = MaterialTheme.typography.bodySmall)
            }
        }

        Column(
            modifier = Modifier.weight(1f)
        ) {
            Text(
                text = article.title,
                style = MaterialTheme.typography.titleMedium,
                maxLines = 2,
                overflow = TextOverflow.Ellipsis
            )
            Spacer(modifier = Modifier.height(4.dp))
            Text(
                text = article.sourceName ?: "",
                style = MaterialTheme.typography.bodyMedium
            )
        }
    }
}

@Composable
fun NewsDetailsScreen(
    article: Article,
    onBack: () -> Unit
) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Details") },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(
                            imageVector = Icons.Default.ArrowBack,
                            contentDescription = "Back"
                        )
                    }
                }
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier
                .padding(padding)
                .padding(16.dp)
                .fillMaxSize()
        ) {
            if (article.imageUrl != null) {
                AsyncImage(
                    model = article.imageUrl,
                    contentDescription = null,
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(200.dp)
                )
                Spacer(modifier = Modifier.height(16.dp))
            }

            Text(
                text = article.title,
                style = MaterialTheme.typography.headlineSmall
            )
            Spacer(modifier = Modifier.height(8.dp))

            Text(
                text = "Source: ${article.sourceName ?: "Unknown"}",
                style = MaterialTheme.typography.bodyMedium
            )
            Spacer(modifier = Modifier.height(4.dp))
            Text(
                text = "Author: ${article.author ?: "Unknown"}",
                style = MaterialTheme.typography.bodyMedium
            )
            Spacer(modifier = Modifier.height(16.dp))

            Text(
                text = article.description ?: "No description",
                style = MaterialTheme.typography.bodyLarge
            )
        }
    }
}
