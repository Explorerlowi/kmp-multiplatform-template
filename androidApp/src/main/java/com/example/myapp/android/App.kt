package com.example.myapp.android

import android.app.Application
import com.example.myapp.di.initKoin
import org.koin.android.ext.koin.androidContext

class App : Application() {
    override fun onCreate() {
        super.onCreate()
        
        initKoin {
            androidContext(this@App)
        }
    }
}
