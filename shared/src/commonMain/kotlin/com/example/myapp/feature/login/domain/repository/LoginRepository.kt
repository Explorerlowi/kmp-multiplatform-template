package com.example.myapp.feature.login.domain.repository

import com.example.myapp.core.error.AppResult

/**
 * Login repository contract.
 */
interface LoginRepository {
    /**
     * Attempts to sign in with [username].
     *
     * @return [AppResult.Success] when credentials are accepted.
     */
    suspend fun login(username: String): AppResult<Boolean>
}
