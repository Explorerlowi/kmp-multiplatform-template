package com.example.myapp.feature.login.data.remote

/**
 * Remote login API placeholder.
 *
 * Wire this to [com.example.myapp.core.network.ApiClient] when a real backend exists.
 */
interface LoginRemoteDataSource {
    suspend fun login(username: String): Boolean
}
