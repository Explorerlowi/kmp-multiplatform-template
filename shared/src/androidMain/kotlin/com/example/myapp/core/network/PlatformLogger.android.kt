package com.example.myapp.core.network

import android.util.Log

actual fun platformLog(tag: String, message: String) {
    Log.d(tag, message)
}
