package com.example.myapp

import com.example.myapp.di.initKoin
import com.example.myapp.feature.login.presentation.viewmodel.LoginViewModel
import org.koin.core.component.KoinComponent
import org.koin.core.component.inject

fun doInitKoin() {
    initKoin()
}

class LoginViewModelHelper : KoinComponent {
    private val viewModel: LoginViewModel by inject()
    fun getLoginViewModel(): LoginViewModel = viewModel
}
